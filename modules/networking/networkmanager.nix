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
}
