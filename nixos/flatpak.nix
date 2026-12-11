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
    overrides.global.Context.filesystems = [
      "xdg-config/gtk-3.0:ro"
      "xdg-config/gtk-4.0:ro"
    ];

    packages = [
      "runtime/org.freedesktop.Platform.VulkanLayer.MangoHud/x86_64/26.08"
      "org.gtk.Gtk3theme.adw-gtk3-dark"
      "io.github.Faugus.faugus-launcher"
      "org.qbittorrent.qBittorrent"
      "app.zen_browser.zen"
      "io.github.radiolamp.mangojuice"
      "com.vysp3r.ProtonPlus"
      "io.github.giantpinkrobots.varia"
      "com.discordapp.Discord"
    ];
  };
}
