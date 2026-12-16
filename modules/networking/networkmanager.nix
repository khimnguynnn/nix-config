{
  config,
  pkgs,
  lib,
  ...
}:

{
  # Wi-Fi credentials stay in NetworkManager's own store (/etc/NetworkManager),
  # never in this repository.
  networking.networkmanager.enable = true;

  networking.firewall = {
    enable = true;
    allowPing = true;
    checkReversePath = "loose";
  };

  # existing wireless profile must survive rebuilds; do not manage it here.
  networking.networkmanager.wifi.powersave = false;

  # OpenVPN through NetworkManager: import .ovpn profiles (nmcli or the GUI) and
  # connect on demand. Profiles and credentials live in NetworkManager's store,
  # never in this repo. `openvpn` is also on PATH for ad-hoc `openvpn --config`.
  networking.networkmanager.plugins = [ pkgs.networkmanager-openvpn ];
  environment.systemPackages = [ pkgs.openvpn ];
}
