{
  config,
  inputs,
  ...
}:
let
  makeMachine =
    hostname:
    let
      config = inputs.self.outputs.nixosConfigurations.${hostname}.config;
    in
    {
      hostName = hostname;
      sshUser = "honnip";
      protocol = "ssh-ng";
      systems = [ config.nixpkgs.hostPlatform.system ];
      maxJobs = config.nix.settings.max-jobs;
      supportedFeatures = config.nix.settings.system-features;
    };

  hostname = config.networking.hostName;
  machineNames = builtins.filter (n: n != hostname && n != "canopus") (
    builtins.attrNames inputs.self.outputs.nixosConfigurations
  );
in
{
  nix = {
    distributedBuilds = true;
    # Builders fetch dependencies from the binary caches instead of having
    # this machine upload them over SSH.
    settings.builders-use-substitutes = true;
    buildMachines = builtins.map (n: makeMachine n) machineNames;
  };
}
