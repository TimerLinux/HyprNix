{ ... }:

{
  imports = [ <home-manager/nixos> ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;

    users.nixos = {
      home.stateVersion = "26.11";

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