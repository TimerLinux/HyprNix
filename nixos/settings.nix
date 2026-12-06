{ config, pkgs, ... }:

{
  users.defaultUserShell = pkgs.fish;
  documentation.nixos.enable = false;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
}
