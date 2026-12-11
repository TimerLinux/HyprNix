{ config, pkgs, ... }:

{
  documentation.nixos.enable = false;
  nix.settings.auto-optimise-store = true;
  nix.settings.experimental-features = [ "nix-command" ];
  users.users.nixos.shell = pkgs.fish;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  zramSwap.enable = true;
  fileSystems."/".options = [ "noatime" ];
}
