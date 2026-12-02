{ ... }:
{
  imports = [
    ./nvidia.nix
    ./boot.nix
    ./pkgs.nix
    ./services.nix
    ./settings.nix
  ];
}
