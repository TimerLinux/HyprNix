{ config, pkgs, ... }:

let
  flatpakOverride = pkgs.writeText "flatpak-global-override" ''
    [Context]
    filesystems=xdg-config/gtk-3.0:ro;xdg-config/gtk-4.0:ro;
  '';
in

{
  documentation.nixos.enable = false;
  nix.settings.auto-optimise-store = true;
  nix.settings.experimental-features = [ "nix-command" ];
  users.users.nixos.shell = pkgs.fish;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  zramSwap.enable = true;
  fileSystems."/".options = [ "noatime" ];
  systemd.tmpfiles.rules = [
    "d /var/lib/flatpak/overrides 0755 root root -"
    "L+ /var/lib/flatpak/overrides/global - - - - ${flatpakOverride}"
  ];
}
