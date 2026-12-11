{
  config,
  lib,
  pkgs,
  ...
}:
let
  base = "${config.networking.hostName}.capybara-ide.ts.net";
  freshrss = config.services.freshrss;
  # FreshRSS expects to sit at the web root. Serving it from a `feed`
  # directory keeps the /feed/ prefix in the paths PHP sees.
  freshrssRoot = pkgs.linkFarm "freshrss-webroot" { feed = "${freshrss.package}/p"; };
in
{
  services.caddy = {
    enable = true;
    # mkForce drops the FreshRSS module's site config, which serves
    # FreshRSS at the root of this site.
    virtualHosts.${base}.extraConfig = lib.mkForce ''
      redir /feed /feed/ 308
      handle /feed/* {
        import tailscale_auth
        root * ${freshrssRoot}
        php_fastcgi unix/${config.services.phpfpm.pools.${freshrss.pool}.socket} {
          env FRESHRSS_DATA_PATH ${freshrss.dataDir}
        }
        file_server
      }
      handle_path /vault/* {
        reverse_proxy 127.0.0.1:${toString config.services.vaultwarden.config.ROCKET_PORT} {
          header_up X-Real-IP {remote_host}
        }
      }
      redir /syncthing /syncthing/ 308
      handle_path /syncthing/* {
        import tailscale_auth
        # Syncthing refuses requests whose Host is not its own address
        # while the GUI has no password.
        reverse_proxy ${config.services.syncthing.guiAddress} {
          header_up Host {upstream_hostport}
        }
      }
      handle /hister/* {
        reverse_proxy 127.0.0.1:${toString config.services.hister.port}
      }
    '';
  };
}
