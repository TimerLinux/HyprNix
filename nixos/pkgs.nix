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
  ];

  programs = {

    dconf.enable = true;
    steam.enable = true;
    nh.enable = true;
    firefox.enable = true;

    fish = {
      enable = true;
      shellAbbrs = {
        switch = "nh os switch -f '<nixpkgs/nixos>' && nh clean all --keep 2 && flatpak uninstall --unused -y";
        update = "sudo nix-channel --update && nh os switch -f '<nixpkgs/nixos>' && nh clean all --keep 2 && flatpak uninstall --unused -y";
        clean = "nh clean all --keep 2 && flatpak uninstall --unused -y";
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
