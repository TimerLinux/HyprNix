{ config, ... }:

let
  dotfiles = "/etc/nixos/dotfiles";
  username = import ./username.nix;
in
{
  imports = [ <home-manager/nixos> ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;

    users.${username} = { config, osConfig, ... }:
      let
        link = name: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${name}";
      in
      {
        home.stateVersion = osConfig.system.stateVersion;

        xdg.configFile = {
          "autostart".source = link "autostart";
          "btop".source      = link "btop";
          "dconf".source     = link "dconf";
          "fastfetch".source = link "fastfetch";
          "fish".source      = link "fish";
          "gtk-3.0".source   = link "gtk-3.0";
          "gtk-4.0".source   = link "gtk-4.0";
          "hypr".source      = link "hypr";
          "kitty".source     = link "kitty";
          "MangoHud".source  = link "MangoHud";
          "noctalia".source  = link "noctalia";
          "nwg-look".source  = link "nwg-look";
          "uwsm".source      = link "uwsm";
        };

        xdg.desktopEntries = {
          uuctl = {
            name = "uuctl";
            noDisplay = true;
          };
          "dev.noctalia.Noctalia" = {
            name = "Noctalia";
            noDisplay = true;
          };
        };
      };
  };
}