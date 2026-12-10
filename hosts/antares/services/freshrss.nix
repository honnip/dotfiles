{ config, ... }:
let
  base = "${config.networking.hostName}.capybara-ide.ts.net";
in
{
  services.freshrss = {
    enable = true;
    webserver = "caddy";
    # The module would serve FreshRSS at the root of this site. caddy.nix
    # replaces that config to serve it under /feed/ instead.
    virtualHost = base;
    baseUrl = "https://${base}/feed/";
    # Caddy lets only this tailnet through (see caddy.nix).
    authType = "none";
    language = "ko";
  };
}
