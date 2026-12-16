{
  config,
  pkgs,
  lib,
  ...
}:

{
  # Only tools that must exist for root/recovery belong here. Everything a user
  # uses day to day lives in home/khiemnd so it is reproducible per-user.
  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    curl
    pciutils
    usbutils
    lshw
    nvme-cli
    smartmontools
    lm_sensors
    file
    tree
  ];

  services.fstrim.enable = true;
  services.udisks2.enable = true;
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  programs.dconf.enable = true;

  # The user's login shell is fish; enabling it system-wide keeps the nix
  # profile directories on PATH for non-graphical logins (SSH included).
  programs.fish.enable = true;

  # extra platform compatibility for prebuilt (non-nix) dev binaries
  programs.nix-ld.enable = true;
}
