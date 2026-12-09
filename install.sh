#!/usr/bin/env bash
# HyprNix: instaluje konfigurację NixOS i dotfiles na świeżej instalacji.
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
SRC="$TMP/HyprNix/nixos"

# 2. Skopiuj moduły
MODULES=()
for f in "$SRC"/*.nix; do
  name="$(basename "$f")"
  MODULES+=("$name")
  sudo cp "$f" "$NIXOS_DIR/$name"
done
info "Skopiowano moduły: ${MODULES[*]}"

# 3. Skopiuj dotfiles do /etc/nixos/dotfiles
info "Kopiowanie dotfiles do $NIXOS_DIR/dotfiles..."
sudo rm -rf "$NIXOS_DIR/dotfiles"
sudo cp -r "$SRC/dotfiles" "$NIXOS_DIR/dotfiles"

# Skrypty muszą być wykonywalne (GitHub przez stronę WWW gubi bit +x)
sudo find "$NIXOS_DIR/dotfiles" -path '*/scripts/*' -type f -exec chmod +x {} +

# 4. /etc/nixos na własność użytkownika (edycja bez sudo, zapis ustawień przez programy)
sudo chown -R "$(id -un):$(id -gn)" "$NIXOS_DIR"

# 5. Dopisz brakujące moduły do imports w wygenerowanym configuration.nix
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

# 6. Kanały: nixos-unstable + Home Manager
info "Ustawianie kanałów (nixos-unstable, home-manager)..."
sudo nix-channel --add https://nixos.org/channels/nixos-unstable nixos
sudo nix-channel --add https://github.com/nix-community/home-manager/archive/master.tar.gz home-manager
sudo nix-channel --update

# 7. Usuń z ~/.config foldery, które Home Manager zastąpi symlinkami do dotfiles
for item in "$NIXOS_DIR"/dotfiles/*; do
  [ -e "$item" ] || continue
  target="$HOME/.config/$(basename "$item")"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    rm -rf "$target"
  fi
done

# 8. Rebuild (Home Manager utworzy symlinki ~/.config -> /etc/nixos/dotfiles)
info "Przebudowa systemu (to potrwa)..."
sudo nixos-rebuild switch

# 9. Nautilus jako domyślny menedżer plików
if command -v xdg-mime >/dev/null; then
  xdg-mime default org.gnome.Nautilus.desktop inode/directory
else
  nix-shell -p xdg-utils --run "xdg-mime default org.gnome.Nautilus.desktop inode/directory"
fi

info "Gotowe! Uruchom komputer ponownie."#!/usr/bin/env bash
# HyprNix: instaluje konfigurację NixOS i dotfiles na świeżej instalacji.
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
SRC="$TMP/HyprNix/nixos"

# 2. Skopiuj moduły
MODULES=()
for f in "$SRC"/*.nix; do
  name="$(basename "$f")"
  MODULES+=("$name")
  sudo cp "$f" "$NIXOS_DIR/$name"
done
info "Skopiowano moduły: ${MODULES[*]}"

# Nazwa użytkownika dla modułów (home.nix, pkgs.nix, services.nix)
echo "\"$(id -un)\"" | sudo tee "$NIXOS_DIR/username.nix" >/dev/null
info "Użytkownik: $(id -un)"

# 3. Skopiuj dotfiles do /etc/nixos/dotfiles
info "Kopiowanie dotfiles do $NIXOS_DIR/dotfiles..."
sudo rm -rf "$NIXOS_DIR/dotfiles"
sudo cp -r "$SRC/dotfiles" "$NIXOS_DIR/dotfiles"

# Skrypty muszą być wykonywalne (GitHub przez stronę WWW gubi bit +x)
sudo find "$NIXOS_DIR/dotfiles" -path '*/scripts/*' -type f -exec chmod +x {} +

# 4. /etc/nixos na własność użytkownika (edycja bez sudo, zapis ustawień przez programy)
sudo chown -R "$(id -un):$(id -gn)" "$NIXOS_DIR"

# 5. Dopisz brakujące moduły do imports w wygenerowanym configuration.nix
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

# 6. Kanały: nixos-unstable + Home Manager
info "Ustawianie kanałów (nixos-unstable, home-manager)..."
sudo nix-channel --add https://nixos.org/channels/nixos-unstable nixos
sudo nix-channel --add https://github.com/nix-community/home-manager/archive/master.tar.gz home-manager
sudo nix-channel --update

# 7. Usuń z ~/.config foldery, które Home Manager zastąpi symlinkami do dotfiles
for item in "$NIXOS_DIR"/dotfiles/*; do
  [ -e "$item" ] || continue
  target="$HOME/.config/$(basename "$item")"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    rm -rf "$target"
  fi
done

# 8. Rebuild (Home Manager utworzy symlinki ~/.config -> /etc/nixos/dotfiles)
info "Przebudowa systemu (to potrwa)..."
sudo nixos-rebuild switch

# 9. Nautilus jako domyślny menedżer plików
if command -v xdg-mime >/dev/null; then
  xdg-mime default org.gnome.Nautilus.desktop inode/directory
else
  nix-shell -p xdg-utils --run "xdg-mime default org.gnome.Nautilus.desktop inode/directory"
fi

info "Gotowe! Uruchom komputer ponownie."
