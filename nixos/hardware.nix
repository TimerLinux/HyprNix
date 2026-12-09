{ config, pkgs, ... }:

{
  hardware = {
    bluetooth.enable = true;
    graphics.extraPackages = [ pkgs.nvidia-vaapi-driver ];
  };
}
