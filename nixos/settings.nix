{ config, pkgs, ... }:

{
  documentation.nixos.enable = false;
  nix.settings.experimental-features = [ "nix-command" ];
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    MOZ_DISABLE_RDD_SANDBOX = "1";
  };
}
