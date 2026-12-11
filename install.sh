#!/usr/bin/env bash
# HyprNix: instaluje konfigurację NixOS i dotfiles na świeżej instalacji.
# Użycie: curl -sL timerlinux.github.io/HyprNix | bash
set -euo pipefail

REPO="https://github.com/TimerLinux/HyprNix.git"
NIXOS_DIR="/etc/nixos"
CHANNEL="https://nixos.org/channels/nixos-unstable"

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

# 2. Skopiuj moduły NixOS do /etc/nixos
MODULES=()
for f in "$SRC"/nixos/*.nix; do
  name="$(basename "$f")"
  MODULES+=("$name")
  sudo cp "$f" "$NIXOS_DIR/$name"
done
info "Skopiowano moduły: ${MODULES[*]}"

# 3. /etc/nixos na własność użytkownika (edycja configu bez sudo)
sudo chown -R "$(id -un):$(id -gn)" "$NIXOS_DIR"

# 4. Dopisz brakujące moduły do imports w wygenerowanym configuration.nix
TO_ADD=()
for m in "${MODULES[@]}"; do
  if ! grep -q "\./$m" "$NIXOS_DIR/configuration.nix"; then
    TO_ADD+=("$m")
  fi
done
if [ ${#TO_ADD[@]} -gt 0 ]; then
  awk -v mods="${TO_ADD[*]}" '
    { print }
    /\.\/hardware-configuration\.nix/ && !done {
      n = split(mods, m, " ")
      for (i = 1; i <= n; i++) print "      ./" m[i]
      done = 1
    }
  ' "$NIXOS_DIR/configuration.nix" > "$NIXOS_DIR/configuration.nix.new"
  mv "$NIXOS_DIR/configuration.nix.new" "$NIXOS_DIR/configuration.nix"
  info "Dodano do imports: ${TO_ADD[*]}"
else
  info "Wszystkie moduły są już w imports."
fi

# 5. Kanał: nixos-unstable
info "Ustawianie kanału nixos-unstable..."
sudo nix-channel --add "$CHANNEL" nixos
sudo nix-channel --update

# 6. Dotfiles do ~/.config (istniejące foldery są zastępowane)
info "Kopiowanie dotfiles do ~/.config..."
mkdir -p "$HOME/.config"
for item in "$SRC"/config/* "$SRC"/config/.[!.]*; do
  [ -e "$item" ] || continue
  rm -rf "$HOME/.config/$(basename "$item")"
  cp -r "$item" "$HOME/.config/"
done

# Skrypty muszą być wykonywalne (wgrywanie przez stronę GitHuba gubi bit +x)
find "$HOME/.config" -path '*/scripts/*' -type f -exec chmod +x {} +

# Ukryj skróty uuctl i Noctalii w launcherze
mkdir -p "$HOME/.local/share/applications"
printf '[Desktop Entry]\nType=Application\nName=uuctl\nNoDisplay=true\n' > "$HOME/.local/share/applications/uuctl.desktop"
printf '[Desktop Entry]\nType=Application\nName=Noctalia\nNoDisplay=true\n' > "$HOME/.local/share/applications/dev.noctalia.Noctalia.desktop"

# 7. Rebuild
info "Przebudowa systemu (to potrwa)..."
sudo nixos-rebuild switch

# 8. Nautilus jako domyślny menedżer plików
if command -v xdg-mime >/dev/null; then
  xdg-mime default org.gnome.Nautilus.desktop inode/directory
else
  nix-shell -p xdg-utils --run "xdg-mime default org.gnome.Nautilus.desktop inode/directory"
fi

info "Gotowe! Uruchom komputer ponownie."
