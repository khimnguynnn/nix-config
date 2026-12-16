{ config, pkgs, lib, ... }:

{
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    # theme/settings/extraPackages are owned by the SilentSDDM module below.
  };

  # SilentSDDM (flake: github:uiriansan/SilentSDDM).
  #   package  - the theme package (SDDM theme id "silent")
  #   theme    - builtin variant shipped by the project (enum of configs/*)
  #   backgrounds/settings - theme overrides
  programs.silentSDDM = {
    enable = true;
    backgrounds = {
      lavender = ../../wallpapers/lavender-dusk.png;
    };
    settings = {
      "LoginScreen" = {
        background = "lavender-dusk.png";
      };
    };
  };
}
