# Caddy on the tailnet, with `import tailscale_auth` to restrict a route to
# people in this tailnet.
{ config, ... }:
let
  caddyUser = config.services.caddy.user;
in
{
  services.tailscaleAuth.enable = true;
  # The tailscale-nginx-auth socket is mode 0660, owned by its group.
  users.users.${caddyUser}.extraGroups = [ config.services.tailscaleAuth.group ];

  # Let Caddy fetch the *.ts.net certificate from tailscaled.
  services.tailscale.permitCertUid = caddyUser;

  services.caddy = {
    enable = true;
    # tailscale-nginx-auth looks the client up with tailscaled. It answers
    # 403 for tagged nodes, and leaves Tailscale-Tailnet empty for nodes
    # shared in from another tailnet, which the matcher below turns away.
    extraConfig = ''
      (tailscale_auth) {
        forward_auth unix/${config.services.tailscaleAuth.socketPath} {
          uri /auth
          header_up Remote-Addr {remote_host}
          header_up Remote-Port {remote_port}
          copy_headers Tailscale-User Tailscale-Login Tailscale-Name Tailscale-Tailnet
        }
        @outside_tailnet not header_regexp Tailscale-Tailnet ^capybara-ide\.ts\.net\.?$
        respond @outside_tailnet 403
      }
    '';
  };
}
