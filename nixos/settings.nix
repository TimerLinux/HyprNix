{ config, pkgs, ... }:

{
  users.defaultUserShell = pkgs.fish;
  documentation.nixos.enable = false;
  nix.settings.experimental-features = [ "nix-command" ];
  programs.fish.shellAbbrs = {
    update = "sudo nix-channel --update && nh os switch -f '<nixpkgs/nixos>'";
    rebuild = "nh os switch -f '<nixpkgs/nixos>'";
  };
}
