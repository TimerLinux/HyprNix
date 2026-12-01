#!/usr/bin/env bash
set -euo pipefail
REPO="https://github.com/TimerLinux/HyprNix.git"
DIR="$HOME/HyprNix"
if [[ $EUID -eq 0 ]]; then
  exit 1
fi
sudo nix-channel --add https://nixos.org/channels/nixos-unstable nixos
sudo nix-channel --update
if [[ -d "$DIR/.git" ]]; then
  nix-shell -p git --run "git -C '$DIR' pull --ff-only"
else
  nix-shell -p git --run "git clone '$REPO' '$DIR'"
fi
if [[ -f /etc/nixos/configuration.nix ]]; then
  sudo cp /etc/nixos/configuration.nix /etc/nixos/configuration.nix.bak
fi
sudo cp "$DIR/nixos/configuration.nix" /etc/nixos/configuration.nix
sudo nixos-rebuild switch --upgrade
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
xdg-user-dirs-update
xdg-mime default org.gnome.Nautilus.desktop inode/directory
