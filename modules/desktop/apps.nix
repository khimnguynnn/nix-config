{ config, pkgs, lib, ... }:

{
  # Graphical applications are system packages: they must work for any session
  # and are pinned by the same flake.
  environment.systemPackages = with pkgs; [
    google-chrome
    slack
    vscode
    kdePackages.dolphin
    kdePackages.ark
    kdePackages.kio-extras
    gnome-keyring
    libnotify
    xdg-utils
  ];
}
