#!/usr/bin/env bash
# HyprNix - instalacja na świeżym NixOS
# Uruchom jako zwykły użytkownik (nie root):
#   curl -fsSL https://raw.githubusercontent.com/TimerLinux/HyprNix/main/install.sh | bash

set -euo pipefail

REPO="TimerLinux/HyprNix"
DIR="$HOME/HyprNix"
CONF="/etc/nixos/configuration.nix"

if [ "$(id -u)" -eq 0 ]; then
  echo "Uruchom jako zwykły użytkownik, nie jako root." >&2
  exit 1
fi

# ---------------------------------------------------------------
# 1. Kanał unstable
# ---------------------------------------------------------------
echo ">> Ustawiam kanał nixos-unstable"
sudo nix-channel --add https://nixos.org/channels/nixos-unstable nixos
sudo nix-channel --update

# ---------------------------------------------------------------
# 2. Pobranie repo (archiwum z GitHuba - git nie jest potrzebny)
# ---------------------------------------------------------------
echo ">> Pobieram $REPO"
rm -rf "$DIR"
mkdir -p "$DIR"
curl -fsSL "https://github.com/$REPO/archive/refs/heads/main.tar.gz" \
  | tar -xz -C "$DIR" --strip-components=1

# ---------------------------------------------------------------
# 3. Moduły .nix -> /etc/nixos + dopisanie ich do "imports"
# ---------------------------------------------------------------
echo ">> Kopiuję moduły NixOS"

# kopia zapasowa oryginału z instalatora (tylko za pierwszym razem)
[ -f "$CONF.bak" ] || sudo cp "$CONF" "$CONF.bak"

if ! grep -q '\./hardware-configuration\.nix' "$CONF"; then
  echo "Nie znalazłem ./hardware-configuration.nix w $CONF - nie wiem gdzie dopisać imports." >&2
  exit 1
fi

# odwrotna kolejność, bo każdy wpis ląduje zaraz pod hardware-configuration.nix
# - dzięki temu w imports będą alfabetycznie
for f in $(ls -r "$DIR"/nixos/*.nix); do
  name="$(basename "$f")"
  [ "$name" = "hardware-configuration.nix" ] && continue
  [ "$name" = "configuration.nix" ] && continue

  sudo install -m 644 "$f" "/etc/nixos/$name"

  # dopisz ./plik.nix pod ./hardware-configuration.nix, jeśli jeszcze go nie ma
  if ! grep -q "\./$name" "$CONF"; then
    sudo sed -i "/\.\/hardware-configuration\.nix/a\      ./$name" "$CONF"
    echo "   + ./$name"
  fi
done

echo ">> Przebudowuję system (zadziała po restarcie)"
# "boot" zamiast "switch": nowy kernel i sterownik NVIDII i tak wymagają restartu,
# a "switch" uruchomiłby greetera w trakcie skryptu i zabrał ekran.
sudo nixos-rebuild boot

# ---------------------------------------------------------------
# 4. Dotfiles -> ~/.config
# ---------------------------------------------------------------
echo ">> Kopiuję dotfiles"
mkdir -p "$HOME/.config"
cp -r "$DIR/config/." "$HOME/.config/"

# pliki wrzucone przez stronę GitHuba tracą bit wykonywalności - przywracamy go
chmod +x "$HOME/.config/hypr/scripts/"*

# ---------------------------------------------------------------
# 5. Nautilus jako domyślny menedżer plików
# ---------------------------------------------------------------
echo ">> Ustawiam Nautilusa jako domyślny menedżer plików"
nix-shell -p xdg-utils --run \
  "xdg-mime default org.gnome.Nautilus.desktop inode/directory"

# ---------------------------------------------------------------
# 6. Ukrycie wpisów z launchera
# ---------------------------------------------------------------
echo ">> Ukrywam uuctl i Noctalię w launcherze"
APPS="$HOME/.local/share/applications"
mkdir -p "$APPS"

cat > "$APPS/uuctl.desktop" << 'EOF'
[Desktop Entry]
Type=Application
Name=uuctl
NoDisplay=true
EOF

cat > "$APPS/dev.noctalia.Noctalia.desktop" << 'EOF'
[Desktop Entry]
Type=Application
Name=Noctalia
NoDisplay=true
EOF

echo
echo "Gotowe. Zrestartuj komputer: sudo reboot"
