{
  imports = [
    ./hardware-configuration.nix

    ../modules/global
    ../modules/users/honnip

    ../modules/tailscale-exit-node.nix
    ../modules/syncthing.nix
    ../modules/remote-build.nix
    ../modules/server.nix
    ../modules/caddy-tailscale-auth.nix

    ./services
  ];

  nix.settings.max-jobs = 2;

  networking.hostName = "antares";
}
