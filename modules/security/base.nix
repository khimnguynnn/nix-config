{
  config,
  pkgs,
  lib,
  ...
}:

{
  security.polkit.enable = true;

  # Secret service for Chrome/Slack/VS Code credentials (GNOME keyring, not
  # KWallet - one owner only).
  services.gnome.gnome-keyring.enable = true;

  # Unlock the keyring with the login password so Chrome/Slack/VS Code can read
  # stored credentials without a second prompt.
  security.pam.services.sddm.enableGnomeKeyring = true;
  security.pam.services.login.enableGnomeKeyring = true;

  # Graphical polkit agent. Hyprland ships none, and without one pkexec / udisks /
  # blueman / gpu-screen-recorder prompts fail silently. Soteria is the NixOS
  # module for exactly this case (standalone compositor); the Home Manager
  # `services.hyprpolkitagent` alternative is deliberately NOT enabled - one
  # authentication agent only.
  security.soteria.enable = true;

  services.gnome.at-spi2-core.enable = true;

  # GPG agent for commit/tag signing only. SSH agent duty belongs to
  # gcr-ssh-agent (turned on implicitly by gnome-keyring above); running both
  # leaves SSH clients and GUI applications with different SSH_AUTH_SOCK values.
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = false;
    # GUI passphrase prompt - pinentry-curses is unusable for applications
    # started from the bar/launcher.
    pinentryPackage = pkgs.pinentry-gnome3;
  };

  # Deliberate: `wheel` keeps password sudo. No passwordless sudo is enabled by
  # this configuration.
  security.sudo.extraConfig = ''
    Defaults env_reset,timestamp_timeout=5
  '';

  # Kernel hardening baseline that does not break desktop workloads.
  boot.kernel.sysctl = {
    "kernel.kptr_restrict" = 2;
    "kernel.dmesg_restrict" = 1;
    # rp_filter is left to NetworkManager (`checkReversePath = "loose"`);
    # strict filtering here would break asymmetric routing, e.g. wg-quick
    # full-tunnel VPNs.
    "net.ipv4.tcp_syncookies" = 1;
  };
}
