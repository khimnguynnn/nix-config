{
  config,
  pkgs,
  lib,
  ...
}:

{
  # fcitx5 is the single input-method owner; Lotus provides direct-commit
  # Vietnamese (Uinput "Smooth" mode: no underline, types like UniKey).
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      addons = [ pkgs.fcitx5-lotus ];
    };
  };

  # Declare the input-method group so Lotus is active on first login instead of
  # requiring a manual trip through fcitx5-configtool. Only two entries, so the
  # trigger key toggles straight between US keyboard and Lotus.
  i18n.inputMethod.fcitx5.settings = {
    inputMethod = {
      "Groups/0" = {
        "Name" = "Default";
        "Default Layout" = "us";
        "DefaultIM" = "lotus";
      };
      "Groups/0/Items/0" = {
        "Name" = "keyboard-us";
        "Layout" = "";
      };
      "Groups/0/Items/1" = {
        "Name" = "lotus";
        "Layout" = "";
      };
      "GroupOrder" = {
        "0" = "Default";
      };
    };
    globalOptions = {
      # Toggle input method with Alt+Shift (both press orders), replacing the
      # default Control+Space.
      "Hotkey/TriggerKeys" = {
        "0" = "Alt+Shift_L";
        "1" = "Shift+Alt_L";
      };
    };
    # Lotus defaults to "Preedit" (underlined, commit-on-space). Force the
    # direct-commit "Uinput (Smooth)" mode so Vietnamese is typed inline with no
    # underline, in terminals/vim/browsers alike. Written to
    # /etc/xdg/fcitx5/conf/lotus.conf.
    addons.lotus.globalSection.Mode = "Uinput (Smooth)";
  };

  # Lotus' direct-commit (Uinput) mode sends keys through /dev/uinput via a small
  # system server. This mirrors the upstream NixOS module:
  environment.systemPackages = with pkgs; [
    qt6Packages.fcitx5-configtool
    fcitx5-lotus
  ];

  boot.kernelModules = [ "uinput" ];
  users.users.uinput_proxy = {
    isSystemUser = true;
    group = "input";
  };
  services.udev.packages = [ pkgs.fcitx5-lotus ];
  systemd.packages = [ pkgs.fcitx5-lotus ];
  # Enable the per-user server instance (a drop-in over the packaged template,
  # so wantedBy emits the multi-user.target.wants symlink).
  systemd.services."fcitx5-lotus-server@khiemnd" = {
    overrideStrategy = "asDropin";
    wantedBy = [ "multi-user.target" ];
  };

  # Keyboard layout (also used by SDDM/Hyprland before the session env is up).
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  console.useXkbConfig = true;
}
