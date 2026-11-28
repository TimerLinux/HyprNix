{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # ─── Boot ────────────────────────────────────────────────────────────
  boot = {
    kernelPackages = pkgs.linuxPackages_latest;
    kernelParams = [
      "quiet"
      "fbcon=vc:2-6"
    ];

    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 2;
      };
      efi.canTouchEfiVariables = true;
      timeout = 0;
    };
  };

  # ─── Nix ─────────────────────────────────────────────────────────────
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
  };

  nixpkgs.config.allowUnfree = true;

  programs.nh = {
    enable = true;
    clean = {
      enable = true;
      extraArgs = "--keep 2";
    };
  };

  documentation.nixos.enable = false;

  # ─── Sieć ────────────────────────────────────────────────────────────
  networking = {
    hostName = "linux";
    networkmanager.enable = true;
  };

  # ─── Lokalizacja ─────────────────────────────────────────────────────
  time.timeZone = "Europe/Warsaw";

  i18n = {
    defaultLocale = "pl_PL.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "pl_PL.UTF-8";
      LC_IDENTIFICATION = "pl_PL.UTF-8";
      LC_MEASUREMENT = "pl_PL.UTF-8";
      LC_MONETARY = "pl_PL.UTF-8";
      LC_NAME = "pl_PL.UTF-8";
      LC_NUMERIC = "pl_PL.UTF-8";
      LC_PAPER = "pl_PL.UTF-8";
      LC_TELEPHONE = "pl_PL.UTF-8";
      LC_TIME = "pl_PL.UTF-8";
    };
  };

  console.keyMap = "pl2";

  services.xserver.xkb = {
    layout = "pl";
    variant = "";
  };

  # ─── Sprzęt / NVIDIA ─────────────────────────────────────────────────
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware = {
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    nvidia = {
      open = true;
      modesetting.enable = true;
      nvidiaSettings = true;
      powerManagement.enable = true;
      package = config.boot.kernelPackages.nvidiaPackages.latest;
    };

    bluetooth.enable = true;
  };

  # ─── Pulpit ──────────────────────────────────────────────────────────
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  services.displayManager.noctalia-greeter = {
    enable = true;
    passwordlessSyncUsers = [ "nixos" ];
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Modern-Ice";
    };
    settings = {
      keyboard.layout = "pl";
      cursor.size = 24;
    };
  };

  programs.dconf.enable = true;

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    liberation_ttf
  ];

  # ─── Usługi ──────────────────────────────────────────────────────────
  services = {
    upower.enable = true;
    power-profiles-daemon.enable = true;
    gvfs.enable = true;
    udisks2.enable = true;
  };

  # ─── Shell ───────────────────────────────────────────────────────────
  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      function rebuild
        sudo nixos-rebuild switch $argv
        and nh clean all --keep 2
      end
    '';
  };

  # ─── Użytkownik ──────────────────────────────────────────────────────
  users.users.nixos = {
    isNormalUser = true;
    description = "NixOS";
    extraGroups = [ "networkmanager" "wheel" ];
  };

  # ─── Pakiety ─────────────────────────────────────────────────────────
  environment.systemPackages = with pkgs; [
    # Pulpit
    noctalia
    kitty
    firefox
    nautilus
    gnome-text-editor

    # Wygląd
    adw-gtk3
    adwaita-icon-theme
    bibata-cursors
    nwg-look

    # Narzędzia
    btop
    fastfetch
    faugus-launcher
    mangohud
    mangojuice
    xdg-user-dirs
    git
    qbittorrent
    protonplus
  ];
  
  programs.steam = {
    enable = true;
  };
  
  services.lact.enable = true;

  # Nie zmieniaj. Patrz: man configuration.nix
  system.stateVersion = "26.05";
}
