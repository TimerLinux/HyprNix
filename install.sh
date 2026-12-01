#!/usr/bin/env bash
# HyprNix - instalacja na świeżym NixOS
# Uruchom jako zwykły użytkownik:
#   curl -fsSL https://raw.githubusercontent.com/TimerLinux/HyprNix/main/install.sh | bash

set -e

DIR="$HOME/HyprNix"

# 1. Kanał unstable
sudo nix-channel --add https://nixos.org/channels/nixos-unstable nixos
sudo nix-channel --update

# 2. Pobranie repo
rm -rf "$DIR"
nix-shell -p git --run "git clone https://github.com/TimerLinux/HyprNix.git $DIR"

# 3. Config NixOS + rebuild
sudo cp "$DIR/nixos/configuration.nix" /etc/nixos/configuration.nix
sudo nixos-rebuild switch --upgrade

# 4. Dotfiles
mkdir -p "$HOME/.config"
cp -r "$DIR/config/." "$HOME/.config/"
chmod +x "$HOME/.config/hypr/scripts/"*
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

# 5. Foldery domowe i Nautilus jako domyślny menedżer plików
xdg-user-dirs-update
xdg-mime default org.gnome.Nautilus.desktop inode/directory

echo "Gotowe. Zrestartuj komputer: sudo reboot"
