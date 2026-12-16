{ config, pkgs, inputs, lib, ... }:

{
  # Official Caelestia Home Manager module (flake: github:caelestia-dots/shell).
  # The shell owns: bar, launcher, notifications, OSD, lock screen, wallpaper,
  # clipboard UI, screenshot/recording UI. No second bar/dunst/hyprlock/etc.
  imports = [ inputs.caelestia.homeManagerModules.default ];

  programs.caelestia = {
    enable = true;
    # Started as a systemd user service bound to hyprland-session.target
    # (Home Manager starts that target from the Hyprland startup hook), so it
    # restarts on failure and is never launched twice.
    systemd.enable = true;
  };

  # Caelestia's own CLI + cursor theme are provided by the module; the wallpaper
  # based dynamic scheme is applied with:
  #   caelestia scheme set -n dynamic
  #   caelestia wallpaper -f ~/Pictures/Wallpapers/<file>
  home.packages = with pkgs; [
    caelestia-cli
    bibata-caelestia
    matugen

    # screenshot / recording / clipboard stack used by the shell + keybinds
    grim
    slurp
    satty
    wl-clipboard
    cliphist
    gpu-screen-recorder
    swappy
  ];
}
