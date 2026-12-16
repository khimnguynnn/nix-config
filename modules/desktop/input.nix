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

  # Keyboard layout (also used by SDDM/Hyprland before the session env is up).
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  console.useXkbConfig = true;
}
