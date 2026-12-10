{ config, pkgs, ... }:

{
  users.users.nixos.shell = pkgs.fish;
  documentation.nixos.enable = false;
  nix.settings.auto-optimise-store = true;
  nix.settings.experimental-features = [ "nix-command" ];
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    MOZ_DISABLE_RDD_SANDBOX = "1";
    MANGOHUD = "1";
  };
}
