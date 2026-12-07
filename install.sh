#!/usr/bin/env bash
# HyprNix: instaluje dotfiles i konfigurację NixOS na świeżej instalacji.
# Użycie: curl -sL timerlinux.github.io/HyprNix | bash
set -euo pipefail

REPO="https://github.com/TimerLinux/HyprNix.git"
NIXOS_DIR="/etc/nixos"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }

if [ "$(id -u)" -eq 0 ]; then
  echo "Uruchom skrypt jako zwykły użytkownik, nie root (sudo zostanie użyte tam, gdzie trzeba)." >&2
  exit 1
fi

# 1. Pobierz repo (git przez nix-shell, bo na świeżym NixOS go nie ma)
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
info "Pobieranie HyprNix..."
if command -v git >/dev/null; then
  git clone -q --depth 1 "$REPO" "$TMP/HyprNix"
else
  nix-shell -p git --run "git clone -q --depth 1 '$REPO' '$TMP/HyprNix'"
fi
SRC="$TMP/HyprNix"

# 2. Skopiuj moduły (bez configuration.nix i hardware-configuration.nix)
MODULES=()
for f in "$SRC"/nixos/*.nix; do
  name="$(basename "$f")"
  case "$name" in
    configuration.nix|hardware-configuration.nix) continue ;;
  esac
  MODULES+=("$name")
  sudo cp "$f" "$NIXOS_DIR/$name"
done
info "Skopiowano moduły: ${MODULES[*]}"

# 3. Dopisz brakujące moduły do imports w wygenerowanym configuration.nix
TO_ADD=()
for m in "${MODULES[@]}"; do
  if ! sudo grep -q "\./$m" "$NIXOS_DIR/configuration.nix"; then
    TO_ADD+=("$m")
  fi
done
if [ ${#TO_ADD[@]} -gt 0 ]; then
  sudo awk -v mods="${TO_ADD[*]}" '
    { print }
    /\.\/hardware-configuration\.nix/ && !done {
      n = split(mods, m, " ")
      for (i = 1; i <= n; i++) print "      ./" m[i]
      done = 1
    }
  ' "$NIXOS_DIR/configuration.nix" | sudo tee "$NIXOS_DIR/configuration.nix.new" >/dev/null
  sudo mv "$NIXOS_DIR/configuration.nix.new" "$NIXOS_DIR/configuration.nix"
  info "Dodano do imports: ${TO_ADD[*]}"
else
  info "Wszystkie moduły są już w imports."
fi

# 4. Kanały: nixos-unstable + Home Manager
info "Ustawianie kanałów (nixos-unstable, home-manager)..."
sudo nix-channel --add https://nixos.org/channels/nixos-unstable nixos
sudo nix-channel --add https://github.com/nix-community/home-manager/archive/master.tar.gz home-manager
sudo nix-channel --update

# 5. Dotfiles do ~/.config (istniejące są zastępowane)
info "Kopiowanie dotfiles do ~/.config..."
mkdir -p "$HOME/.config"
for item in "$SRC"/config/* "$SRC"/config/.[!.]*; do
  [ -e "$item" ] || continue
  rm -rf "$HOME/.config/$(basename "$item")"
  cp -r "$item" "$HOME/.config/"
done

# 6. Rebuild
info "Przebudowa systemu (to potrwa)..."
sudo nixos-rebuild switch

info "Gotowe! Uruchom komputer ponownie."
