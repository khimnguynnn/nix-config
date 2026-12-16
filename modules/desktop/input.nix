{ config, pkgs, lib, ... }:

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
