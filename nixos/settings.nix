{ config, pkgs, ... }:

{
  documentation.nixos.enable = false;
  nix.settings.auto-optimise-store = true;
  nix.settings.experimental-features = [ "nix-command" ];
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    MOZ_DISABLE_RDD_SANDBOX = "1";
    MANGOHUD = "1";
    XDG_DATA_DIRS = [
      "${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}"
      "${pkgs.gsettings-desktop-schemas}/share/gsettings-schemas/${pkgs.gsettings-desktop-schemas.name}"
    ];
  };
}
