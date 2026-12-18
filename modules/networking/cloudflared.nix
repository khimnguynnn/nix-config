{
  config,
  lib,
  pkgs,
  ...
}:

# Cloudflare Tunnel (cloudflared), dashboard-managed, publishing sshd so ms01
# can be reached over SSH from networks that block VPNs, without opening any
# inbound port on this host.
#
# Setup (one-off):
#   1. Cloudflare Zero Trust -> Networks -> Tunnels -> Create tunnel (Cloudflared).
#   2. Add public hostname, e.g. ssh.khiemnd.dev -> service ssh://localhost:22.
#   3. Copy the tunnel token into `sops secrets/cloudflared.yaml`
#      (key: tunnel_token), then `sudo nixos-rebuild switch --flake .#ms01`.
#   4. Recommended: add a Cloudflare Access policy (e.g. email allow-list) on
#      the hostname so the tunnel is not reachable anonymously.
#
# From a client machine (no Tailscale needed):
#   ssh -o ProxyCommand="cloudflared access ssh --hostname %h" khiemnd@ssh.khiemnd.dev
{
  # Runtime token from sops; never enters the Nix store in plaintext.
  sops.secrets.cloudflared_tunnel_token = {
    sopsFile = ../../secrets/cloudflared.yaml;
    key = "tunnel_token";
  };

  # Render the token into an EnvironmentFile consumed by systemd (avoids
  # putting the token on the command line where `ps` would show it).
  sops.templates."cloudflared.env" = {
    # Trailing newline is required: systemd's EnvironmentFile ignores a last
    # line that lacks one.
    content = "TUNNEL_TOKEN=${config.sops.placeholder.cloudflared_tunnel_token}\n";
    mode = "0400";
  };

  systemd.services.cloudflared = {
    description = "Cloudflare Tunnel publishing sshd for remote access";
    wantedBy = [ "multi-user.target" ];
    after = [
      "network-online.target"
      "sops-nix.service"
    ];
    wants = [ "network-online.target" ];
    serviceConfig = {
      ExecStart = "${lib.getExe pkgs.cloudflared} --no-autoupdate tunnel run";
      EnvironmentFile = config.sops.templates."cloudflared.env".path;
      Restart = "on-failure";
      RestartSec = 5;
      DynamicUser = true;
      NoNewPrivileges = true;
    };
  };

  environment.systemPackages = [ pkgs.cloudflared ];
}
