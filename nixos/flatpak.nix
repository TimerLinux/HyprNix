{ config, pkgs, ... }:

let
  nix-flatpak = builtins.fetchTarball "https://github.com/gmodena/nix-flatpak/archive/main.tar.gz";
in
{
  imports = [ "${nix-flatpak}/modules/nixos.nix" ];

  services.flatpak = {
    enable = true;
    uninstallUnmanaged = true;
    update.auto = {
      enable = true;
      onCalendar = "daily";
    }; 
    overrides = {
      global = {
        Context.filesystems = [
          "xdg-config/gtk-3.0:ro"
          "xdg-config/gtk-4.0:ro"
        ];
      };
    };    

    packages = [
      "org.freedesktop.Platform.VulkanLayer.MangoHud//26.08"
      "com.discordapp.Discord"
      "com.github.tchx84.Flatseal"
      "com.vscodium.codium"
      "com.vysp3r.ProtonPlus"
      "io.github.Faugus.faugus-launcher"
      "io.github.radiolamp.mangojuice"
      "org.kde.ark"
      "org.qbittorrent.qBittorrent"
    ];
  };
}