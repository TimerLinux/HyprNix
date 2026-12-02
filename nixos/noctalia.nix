{ pkgs, ... }:

{
    environment.systemPackages = [ pkgs.noctalia ];
    services.displayManager.noctalia-greeter.enable = true;
    services.displayManager.noctalia-greeter.passwordlessSyncUsers = [ "nixos" ];
}
