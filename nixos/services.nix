{ config, pkgs, ... }:

let
  username = import ./username.nix;
in

{
  services = {
    lact.enable = true;
    upower.enable = true;
    power-profiles-daemon.enable = true;
    btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
      fileSystems = [ "/" ];
    };
    displayManager.noctalia-greeter = {
      enable = true;
      passwordlessSyncUsers = [ username ];
    };
    gvfs.enable = true;
    udisks2.enable = true;
  };
}
