{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix

    ../../modules/system/nix.nix
    ../../modules/system/locale.nix
    ../../modules/system/packages.nix
    ../../modules/networking/networkmanager.nix
    ../../modules/networking/tailscale.nix
    ../../modules/networking/cloudflared.nix
    ../../modules/hardware/graphics.nix
    ../../modules/hardware/audio.nix
    ../../modules/hardware/bluetooth.nix
    ../../modules/security/base.nix
    ../../modules/security/ssh.nix
    ../../modules/security/sops.nix
    ../../modules/services/portals.nix
    ../../modules/services/docker.nix
    ../../modules/desktop/hyprland.nix
    ../../modules/desktop/sddm.nix
    ../../modules/desktop/fonts.nix
    ../../modules/desktop/input.nix
    ../../modules/desktop/apps.nix
  ];

  # Bootloader: unchanged from the installer output.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "ms01";

  # Keep this host always available (server-style): disable sleep targets.
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };

  users.users.khiemnd = {
    isNormalUser = true;
    description = "Khiem Nguyen Dinh";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "video"
      "render"
    ];
    shell = pkgs.fish;

    # Public key only. Private keys never enter the repo.
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIISF02bs+j7qDYh5A/H4v6sByR0sqsw/5mF59qYhtjU4 khiem.nd@namitech.io"
    ];
  };

  # Installed as 26.11. NEVER bump without a migration plan.
  system.stateVersion = "26.11";
}
