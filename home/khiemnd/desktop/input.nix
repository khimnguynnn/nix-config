{
  config,
  pkgs,
  lib,
  ...
}:

let
  # Same derivation the NixOS module installs as i18n.inputMethod.package
  # (fcitx5 with the Bamboo Vietnamese addon).
  fcitx5 = pkgs.qt6Packages.fcitx5-with-addons.override {
    addons = [ pkgs.fcitx5-bamboo ];
  };
in
{
  # NixOS owns the IM environment variables (i18n.inputMethod, waylandFrontend
  # leaves the X11 IM module vars unset on purpose). Nothing starts the daemon
  # for a bare Hyprland session, so own it here as a user service.
  systemd.user.services.fcitx5-daemon = {
    Unit = {
      Description = "Fcitx5 input method daemon";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${fcitx5}/bin/fcitx5";
      Restart = "on-failure";
      RestartSec = "3s";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
