{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    kitty
    nautilus
    gnome-text-editor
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
    git
    kdePackages.ark
    unrar
    qbittorrent
  ];

  programs.firefox.enable = true;
  programs.fish.enable = true;
  users.defaultUserShell = pkgs.fish;
  programs.steam.enable = true;
  programs.dconf.enable = true;
  programs.vscode.enable = true;

  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      extraArgs = "--keep 3";
    };
  };

  nix.settings.experimental-features = [ "nix-command" ];

  programs.fish.shellAbbrs = {
    update = "sudo nix-channel --update && nh os switch -f '<nixpkgs/nixos>'";
    rebuild = "nh os switch -f '<nixpkgs/nixos>'";
  };
}