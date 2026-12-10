{ config, ... }:
let
  base = "${config.networking.hostName}.capybara-ide.ts.net";
in
{
  services.adguardhome = {
    enable = true;
    mutableSettings = false;
    settings = {
      # The web UI has no login; Caddy serves it to the tailnet only.
      http.address = "127.0.0.1:3000";
      dns = {
        bind_hosts = [ "0.0.0.0" ];
        upstream_dns = [
          "https://dns.cloudflare.com/dns-query"
          "https://dns.google/dns-query"
        ];
        # Plain DNS only when every encrypted upstream fails. As an upstream
        # it got its share of queries in load-balancing mode.
        fallback_dns = [ "1.1.1.1" ];
        bootstrap_dns = [
          "1.1.1.1"
          "8.8.8.8"
          "9.9.9.9"
        ];
        use_http3_upstreams = true;
        edns_client_subnet = {
          enabled = true;
          use_custom = true;
          custom_ip = "43.224.104.0"; # random ip from seoul
        };
        enable_dnssec = true;
        cache_size = 33554432; # 32 MiB, up from 4 MiB
        # Answer from cache past the TTL and refresh in the background.
        cache_optimistic = true;
      };
      filters = [
        {
          enabled = true;
          name = "ListKR";
          url = "https://raw.githubusercontent.com/List-KR/List-KR/master/filters-share/3rd_domains.txt";
          id = 1;
        }
        {
          enabled = true;
          name = "YousList";
          url = "https://raw.githubusercontent.com/yous/YousList/master/hosts.txt";
          id = 2;
        }
        {
          enabled = true;
          name = "SmartTV";
          url = "https://raw.githubusercontent.com/Perflyst/PiHoleBlocklist/master/SmartTV-AGH.txt";
          id = 3;
        }
        {
          enabled = true;
          name = "Windows Spy Blocker";
          url = "https://raw.githubusercontent.com/crazy-max/WindowsSpyBlocker/master/data/hosts/spy.txt";
          id = 4;
        }
        {
          enabled = true;
          name = "Badware";
          url = "https://raw.githubusercontent.com/uBlockOrigin/uAssets/master/filters/badware.txt";
          id = 5;
        }
        {
          enabled = true;
          name = "Stalkerware";
          url = "https://raw.githubusercontent.com/AssoEchap/stalkerware-indicators/master/generated/hosts";
          id = 6;
        }
        {
          enabled = true;
          name = "StevenBlack's ad+malware list";
          url = "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts";
          id = 7;
        }
        {
          enabled = true;
          name = "DandeliionSprout's malware list";
          url = "https://raw.githubusercontent.com/DandelionSprout/adfilt/master/Alternate%20versions%20Anti-Malware%20List/AntiMalwareAdGuardHome.txt";
          id = 8;
        }
        {
          enabled = true;
          name = "malware filter";
          url = "https://malware-filter.gitlab.io/malware-filter/phishing-filter-agh.txt";
          id = 9;
        }
        {
          enabled = true;
          name = "oisd small";
          url = "https://small.oisd.nl";
          id = 10;
        }
        {
          enabled = true;
          name = "AdGuard DNS list composed of several filters";
          url = "https://adguardteam.github.io/HostlistsRegistry/assets/filter_1.txt";
          id = 11;
        }
      ];
      user_rules = [ "@@cdn.discordapp.com" ];
    };
  };

  services.caddy.virtualHosts.${base}.extraConfig = ''
    import tailscale_auth
    reverse_proxy ${config.services.adguardhome.settings.http.address}
  '';

  services.tailscale.extraUpFlags = [ "--accept-dns=false" ];
}
