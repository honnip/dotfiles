{
  inputs,
  outputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    inputs.home-manager.nixosModules.home-manager
    ./locale.nix
    ./nix.nix
    ./openssh.nix
    ./sops.nix
    ./tailscale.nix
  ]
  ++ (builtins.attrValues outputs.nixosModules);

  home-manager.extraSpecialArgs = {
    inherit inputs outputs;
  };

  nixpkgs = {
    overlays = builtins.attrValues outputs.overlays;
    config = {
      allowUnfree = true;
    };
  };

  virtualisation.libvirtd.enable = true;

  hardware.enableRedistributableFirmware = true;

  boot.tmp.cleanOnBoot = lib.mkDefault true;

  # Every host has a 500 MiB ESP. Each generation with a new kernel or
  # initrd adds its own copy there, so an unbounded list fills it up.
  boot.loader.systemd-boot.configurationLimit = lib.mkDefault 5;

  services.dbus.implementation = "broker";

  programs.git.package = lib.mkDefault pkgs.gitMinimal;

  system.stateVersion = "26.05";
}
