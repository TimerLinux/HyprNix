{ config, pkgs, ... }:

{
  services = {
    lact.enable = true;
    upower.enable = true;
    power-profiles-daemon.enable = true;
    displayManager.noctalia-greeter = {
      enable = true;
      passwordlessSyncUsers = [ "nixos" ];
    };
    gvfs.enable = true;
    udisks2.enable = true;
  };
}
