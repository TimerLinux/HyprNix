#!/usr/bin/env bash
# HyprNix — instalacja na świeżym NixOS
# Uruchom jako zwykły użytkownik (nie root):
#   curl -fsSL https://raw.githubusercontent.com/TimerLinux/HyprNix/main/install.sh | bash

set -euo pipefail

REPO="https://github.com/TimerLinux/HyprNix.git"
DIR="$HOME/HyprNix"

if [[ $EUID -eq 0 ]]; then
  echo "Uruchom jako zwykły użytkownik, nie root."
  exit 1
fi

# ─── 1. Kanał unstable ──────────────────────────────────────────────────
echo ":: Przełączam na nixos-unstable..."
sudo nix-channel --add https://nixos.org/channels/nixos-unstable nixos
sudo nix-channel --update

# ─── 2. Pobranie repo ───────────────────────────────────────────────────
echo ":: Pobieram HyprNix..."
if [[ -d "$DIR/.git" ]]; then
  nix-shell -p git --run "git -C '$DIR' pull --ff-only"
else
  nix-shell -p git --run "git clone '$REPO' '$DIR'"
fi

# ─── 3. Podmiana configuration.nix ──────────────────────────────────────
echo ":: Podmieniam /etc/nixos/configuration.nix..."
if [[ -f /etc/nixos/configuration.nix ]]; then
  sudo cp /etc/nixos/configuration.nix /etc/nixos/configuration.nix.bak
fi
sudo cp "$DIR/nixos/configuration.nix" /etc/nixos/configuration.nix

echo ":: Przebudowuję system..."
sudo nixos-rebuild switch --upgrade

# ─── 4. Dotfiles ────────────────────────────────────────────────────────
echo ":: Kopiuję dotfiles do ~/.config..."
mkdir -p "$HOME/.config"
cp -r "$DIR/config/." "$HOME/.config/"
chmod +x "$HOME/.config/hypr/scripts/"*

# Ukrycie uuctl z launchera
mkdir -p "$HOME/.local/share/applications"
cat > "$HOME/.local/share/applications/uuctl.desktop" << 'EOF'
[Desktop Entry]
Type=Application
Name=uuctl
NoDisplay=true
EOF
cat > "$HOME/.local/share/applications/dev.noctalia.Noctalia.desktop" << 'EOF'
[Desktop Entry]
Type=Application
Name=Noctalia
NoDisplay=true
EOF

# Katalogi domowe (Pobrane, Dokumenty, ...) według user-dirs.dirs
xdg-user-dirs-update --force
xdg-mime default org.gnome.Nautilus.desktop inode/directory

echo ":: Gotowe. Zrestartuj komputer: sudo reboot"
