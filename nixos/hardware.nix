{ config, pkgs, ... }:

{
  hardware.openrazer = {
    enable = true;
    users = [ "nixos" ];
  };

  hardware.bluetooth.enable = true;
}
