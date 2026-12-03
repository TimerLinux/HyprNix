{ config, pkgs, ... }:

{
  services.gvfs.enable = true;
  services.lact.enable = true;
  services.power-profiles-daemon.enable = true;
  services.udisks2.enable = true;
  services.displayManager.noctalia-greeter.enable = true;
  services.displayManager.noctalia-greeter.passwordlessSyncUsers = [ "nixos" ];
  hardware.bluetooth.enable = true;
}
