{
  config,
  pkgs,
  lib,
  ...
}:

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
      # Same wallpaper on the greeter and on the lock screen so the transition
      # from SDDM into the session has no colour jump.
      "General".background-fill-mode = "fill";
      "LoginScreen" = {
        background = "lavender-dusk.png";
        background-color = "#121016";
      };
      "LockScreen" = {
        background = "lavender-dusk.png";
        background-color = "#121016";
      };
    };
  };
}
