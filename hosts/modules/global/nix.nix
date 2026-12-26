{
  lib,
  pkgs,
  config,
  ...
}:
{
  nixpkgs.overlays = [
    (_final: prev: {
      inherit (prev.lixPackageSets.stable)
        nixpkgs-review
        nix-eval-jobs
        nix-fast-build
        colmena
        ;
      nil = prev.nil.override { nix = prev.lixPackageSets.stable.lix; };
      nix-direnv = prev.nix-direnv.override { nix = prev.lixPackageSets.stable.lix; };
      comma = prev.comma.override { nix = prev.lixPackageSets.stable.lix; };
    })
  ];
  nix = {
    package = pkgs.lixPackageSets.stable.lix;
    channel.enable = false;
    # the store is host-managed
    optimise.automatic = lib.mkDefault (!config.boot.isContainer);
    settings = {
      trusted-users = [ "@wheel" ];
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      substituters = [
        "https://nix-community.cachix.org"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };
  };
}
