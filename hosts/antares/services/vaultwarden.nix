{ config, ... }:
let
  base = "${config.networking.hostName}.capybara-ide.ts.net";
in
{
  services = {
    vaultwarden = {
      enable = true;
      dbBackend = "postgresql";
      config = {
        DOMAIN = "https://" + base;
        SIGNUPS_ALLOWED = false;

        DATABASE_URL = "postgresql:///vaultwarden";
        # Setting `config` replaces the module default (::1), and Vaultwarden
        # itself defaults to 0.0.0.0. Only Caddy needs to reach it.
        ROCKET_ADDRESS = "127.0.0.1";
        ROCKET_PORT = 8000;
      };
    };
  };

  services.postgresql = {
    enable = true;
    ensureDatabases = [ "vaultwarden" ];
    ensureUsers = [
      {
        name = "vaultwarden";
        ensureDBOwnership = true;
      }
    ];
  };
}
