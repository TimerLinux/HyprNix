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
    sound-theme-freedesktop
    nwg-look
    mangohud
    icoextract
    ffmpegthumbnailer
    glib
    gsettings-desktop-schemas
    papirus-icon-theme
    nixfmt
    vscodium
    bazaar
  ];

  programs = {
    
    steam.enable = true;
    dconf.enable = true;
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

  };
}
