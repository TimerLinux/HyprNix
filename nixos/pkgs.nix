{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    kitty
    noctalia
    nautilus
    bibata-cursors
    btop
    adw-gtk3
    nwg-look
    adwaita-icon-theme
    fastfetch
    xdg-user-dirs
    mangohud
    mangojuice
    faugus-launcher
    lact
    icoextract
    ffmpegthumbnailer
    protonplus
    glib
    gsettings-desktop-schemas
    kdePackages.ark
    unrar
    qbittorrent
    nixd
    nixfmt
    vscodium
  ];

  fonts = {
    packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      liberation_ttf
      nerd-fonts.jetbrains-mono
    ];
  };

  programs.fish.enable = true;
  programs.steam.enable = true;
  programs.dconf.enable = true;

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };

  programs.firefox = {
    enable = true;
    preferences = {
      "browser.tabs.hoverPreview.enabled" = false;
    };
  };

  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      extraArgs = "--keep 3";
    };
  };

  programs.appimage = {
    enable = true;
    binfmt = true;
    package = pkgs.appimage-run.override {
      extraPkgs = pkgs: [ pkgs.icu ];
    };
  };

}
