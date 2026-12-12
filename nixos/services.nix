{ config, pkgs, ... }:

{
  services = {
    flatpak.enable = true;
    lact.enable = true;
    upower.enable = true;
    power-profiles-daemon.enable = true;
    gvfs.enable = true;
    udisks2.enable = true;
    fstrim.enable = true;
    displayManager.noctalia-greeter = {
      enable = true;
      passwordlessSyncUsers = [ "nixos" ];
      cursorTheme = {
        package = pkgs.bibata-cursors;
        name = "Bibata-Modern-Ice";
      };
      settings.cursor.size = 24;
    };
  };
}
