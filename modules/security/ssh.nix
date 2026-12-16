{
  config,
  pkgs,
  lib,
  ...
}:

{
  # Key-only SSH. The user's public key is declared in hosts/ms01/default.nix
  # (public keys are not secrets) so /etc/ssh/authorized_keys.d stays managed by
  # NixOS and does not depend on the state of ~/.ssh.
  #
  # Rollback if key auth ever breaks: boot the previous generation from the
  # systemd-boot menu, or use the physical console.
  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitEmptyPasswords = false;
      PubkeyAuthentication = true;
      UsePAM = true;
      UseDns = false;
      X11Forwarding = false;
      MaxAuthTries = 3;
      LoginGraceTime = 30;
      ClientAliveInterval = 120;
      ClientAliveCountMax = 3;
    };
  };

  # Only sshd (22) is exposed; everything else stays on the loopback/unix sockets.
}
