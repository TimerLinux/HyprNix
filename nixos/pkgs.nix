{ config, pkgs, ... }:

let
  username = import ./username.nix;
in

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
    adwaita-icon-theme
    adw-gtk3
    nwg-look
    mangohud
    mangojuice
    icoextract
    ffmpegthumbnailer
    glib
    gsettings-desktop-schemas
    papirus-icon-theme
    #Addons
    vscodium
    faugus-launcher
    qbittorrent
    discord
    protonplus
    kdePackages.ark
    motrix
  ];

  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  users.users.${username}.shell = pkgs.fish;

  programs = {
    steam.enable = true;
    dconf.enable = true;
    nh.enable = true;
    fish.enable = true;
    appimage = {
      enable = true;
      binfmt = true;
      package = pkgs.appimage-run.override {
        extraPkgs = pkgs: [ pkgs.icu ];
      };
    };
    fish.shellAbbrs = {
      switch = "nh os switch -f '<nixpkgs/nixos>'";
      update = "sudo nix-channel --update && nh os switch -f '<nixpkgs/nixos>'";
      clean = "nh clean all --keep 3";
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
