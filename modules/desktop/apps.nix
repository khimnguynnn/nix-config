{
  config,
  pkgs,
  lib,
  ...
}:

{
  # Graphical applications are system packages: they must work for any session
  # and are pinned by the same flake.
  # Screen recording: the NixOS module installs the setcap wrapper that
  # gpu-screen-recorder's KMS capture server requires. The bare package cannot
  # capture. It also lets Caelestia's `caelestia record` work without a password
  # prompt (the polkit agent covers the fallback path).
  programs.gpu-screen-recorder.enable = true;

  environment.systemPackages = with pkgs; [
    google-chrome
    slack
    spotify
    telegram-desktop
    teams-for-linux
    vscode
    kdePackages.dolphin
    kdePackages.ark
    kdePackages.kio-extras
    gnome-keyring
    libnotify
    xdg-utils
  ];
}
