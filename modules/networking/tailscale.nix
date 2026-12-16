{ ... }:

{
  # Tailscale mesh VPN. tailscaled runs on boot; authenticate once with
  # `sudo tailscale up` (it reconnects automatically afterwards). The module
  # opens the firewall for direct connections. useRoutingFeatures = "client"
  # turns on the sysctls needed to use an exit node and accept advertised
  # subnet routes (handy for reaching internal/k8s networks).
  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
  };
}
