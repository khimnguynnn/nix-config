{ config, pkgs, lib, ... }:

{
  # Key-based access is already working (this repository was deployed over it).
  # Password authentication is switched off in Phase 5 after an independent
  # key-only login has been verified - see docs/OPERATIONS.md.
  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = false;
      UseDns = false;
      X11Forwarding = false;
      MaxAuthTries = 3;
    };
  };

  # No extra listeners are opened: only sshd (22) is exposed by this config.
}
