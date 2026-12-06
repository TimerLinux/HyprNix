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
    papirus-icon-theme
    gimp
    loupe
    polychromatic
    varia
  ];

  programs.fish.enable = true;
  programs.steam.enable = true;
  programs.dconf.enable = true;

  programs.fish.shellAbbrs = {
    update = "sudo nix-channel --update && nh os switch -f '<nixpkgs/nixos>'";
    switch = "nh os switch -f '<nixpkgs/nixos>'";
    clean = "nh clean all --keep 3";
  };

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
