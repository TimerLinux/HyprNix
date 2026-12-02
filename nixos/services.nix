{ pkgs, ... }:

{
 documentation.nixos.enable = false;
 services.gvfs.enable = true;
 services.lact.enable = true;
 services.power-profiles-daemon.enable = true;
 services.udisks2.enable = true;
}