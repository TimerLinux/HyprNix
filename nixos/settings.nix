{ config, pkgs, ... }:

{
  documentation.nixos.enable = false;
  nix.settings.auto-optimise-store = true;
  nix.settings.experimental-features = [ "nix-command" ];
}
