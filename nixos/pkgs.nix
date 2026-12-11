{ config, pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    #Core
    noctalia
    kitty
    nautilus
    xdg-user-dirs
    bibata-cursors
    fastfetch
    btop
    adw-gtk3
    libcanberra-gtk3
    sound-theme-freedesktop
    nwg-look
    mangohud
    mangojuice
    icoextract
    ffmpegthumbnailer
    glib
    gsettings-desktop-schemas
    papirus-icon-theme
    vscodium
    nixfmt
    #Addons
    discord
    faugus-launcher
    protonplus
    kdePackages.ark
    gimp
  ];

  programs = {

    dconf.enable = true;
    steam.enable = true;
    nh.enable = true;

    fish = {
      enable = true;
      shellAbbrs = {
        switch = "nh os switch -f '<nixpkgs/nixos>' && nh clean all --keep 2";
        update = "sudo nix-channel --update && nh os switch -f '<nixpkgs/nixos>' && nh clean all --keep 2";
        clean = "nh clean all --keep 2";
      };
    };

    appimage = {
      enable = true;
      binfmt = true;
      package = pkgs.appimage-run.override {
        extraPkgs = pkgs: [ pkgs.icu ];
      };
    };

    hyprland = {
      enable = true;
      withUWSM = true;
      xwayland.enable = true;
    };

    firefox = {
      enable = true;
      package = pkgs.firefox-bin;
      languagePacks = [ "pl" ];
      preferences = {
        "media.ffmpeg.vaapi.enabled" = true;
        "widget.dmabuf.force-enabled" = true;
        "media.hardware-video-decoding.force-enabled" = true;
        "media.rdd-ffmpeg.enabled" = true;
        "browser.tabs.hoverPreview.enabled" = false;
      };
    };
  };
}
