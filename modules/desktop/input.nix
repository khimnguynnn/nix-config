{
  config,
  pkgs,
  lib,
  ...
}:

{
  # fcitx5 is the single input-method owner; Bamboo provides Vietnamese Telex/VNI.
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      waylandFrontend = true;
      addons = [ pkgs.fcitx5-bamboo ];
    };
  };

  # Declare the input-method group so Bamboo is active on first login instead of
  # requiring a manual trip through fcitx5-configtool.
  i18n.inputMethod.fcitx5.settings = {
    inputMethod = {
      "Groups/0" = {
        "Name" = "Default";
        "Default Layout" = "us";
        "DefaultIM" = "bamboo";
      };
      "Groups/0/Items/0" = {
        "Name" = "keyboard-us";
        "Layout" = "";
      };
      "Groups/0/Items/1" = {
        "Name" = "bamboo";
        "Layout" = "";
      };
      "GroupOrder" = {
        "0" = "Default";
      };
    };
    globalOptions = {
      "Hotkey/TriggerKeys" = {
        "0" = "Control+space";
        "1" = "Zenkaku_Hankaku";
      };
    };
  };

  environment.systemPackages = with pkgs; [
    qt6Packages.fcitx5-configtool
  ];

  # macOS-style "Command key" via keyd: the left Alt key acts like ⌘, so
  # Alt+C/V/X/A/Z/S/F/… emit the Ctrl shortcut apps expect. keyd works at the
  # evdev level (below Wayland and fcitx5), so it is compositor-agnostic.
  #
  # This uses keyd's built-in [alt] modifier layer: keys NOT listed here keep
  # their normal Alt+<key> behaviour, which is why Alt+Tab (the snappy-switcher
  # bind) and Alt+Space (launcher) still work — only the keys below are
  # rewritten to Ctrl. Right Alt (AltGr) is the separate [altgr] layer and is
  # untouched, so special characters keep working.
  #
  # Caveat: this is global, so in a terminal Alt+C is Ctrl+C (SIGINT), not
  # copy — keyd cannot tell which app is focused. If that becomes annoying,
  # xremap can do per-application rules on Hyprland; say the word.
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings = {
        alt = {
          a = "C-a"; # select all
          c = "C-c"; # copy
          v = "C-v"; # paste
          x = "C-x"; # cut
          z = "C-z"; # undo
          s = "C-s"; # save
          f = "C-f"; # find
          g = "C-g"; # find next
          n = "C-n"; # new
          o = "C-o"; # open
          p = "C-p"; # print / command palette
          r = "C-r"; # reload
          t = "C-t"; # new tab
          w = "C-w"; # close tab
          l = "C-l"; # address/location bar
          q = "C-q"; # quit
        };
      };
    };
  };

  # Keyboard layout (also used by SDDM/Hyprland before the session env is up).
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  console.useXkbConfig = true;
}
