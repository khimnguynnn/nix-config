{ config, pkgs, lib, ... }:

{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    # UWSM is intentionally not enabled: the session is started directly by
    # SDDM and Caelestia's shell is launched from Hyprland's exec-once.
  };

  # Portals for Hyprland come from modules/services/portals.nix.
  services.displayManager.defaultSession = "hyprland";

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1"; # Qt/Electron Wayland hints
    ELECTRON_OZONE_PLATFORM_HINT = "auto";
    XDG_SESSION_TYPE = "wayland";
    XDG_CURRENT_DESKTOP = "Hyprland";
    XDG_SESSION_DESKTOP = "Hyprland";
  };

  # Wayland clients need a runtime dir; games/apps that use SDL can pick wayland.
  environment.variables.SDL_VIDEODRIVER = lib.mkDefault "wayland,x11";
}
