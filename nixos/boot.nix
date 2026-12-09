{ config, pkgs, ... }:

{
  boot.kernelModules = [ "ntsync" ];
  boot.kernelParams = [
    "quiet"
    "fbcon=vc:2-6"
  ];
  boot.loader.timeout = 0;
  fileSystems."/".options = [ "compress=zstd" "noatime" ];
  fileSystems."/nix".options = [ "compress=zstd" "noatime" ];
  fileSystems."/home".options = [ "compress=zstd" "noatime" ];
}
