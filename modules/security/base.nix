{ config, pkgs, lib, ... }:

{
  security.polkit.enable = true;

  # Secret service for Chrome/Slack/VS Code credentials (GNOME keyring, not
  # KWallet - one owner only).
  services.gnome.gnome-keyring.enable = true;

  services.gnome.at-spi2-core.enable = true;

  # gnupg agent for git commit signing, if the user configures a key.
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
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
    "net.ipv4.conf.all.rp_filter" = 1;
    "net.ipv4.tcp_syncookies" = 1;
  };
}
