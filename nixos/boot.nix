{ config, pkgs, ... }:

{
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.loader.systemd-boot.configurationLimit = 3;
  boot.kernelModules = [ "ntsync" ];
  boot.kernelParams = [
    "quiet"
    "fbcon=vc:2-6"
  ];
  boot.loader.timeout = 0;
}
