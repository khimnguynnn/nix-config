{ ... }:

{
  imports = [
    ./break-reminder.nix
    ./caelestia.nix
    ./hyprland.nix
    ./input.nix
  ];

  # Single clipboard-history owner: cliphist stores, Caelestia renders the UI.
  services.cliphist = {
    enable = true;
    allowImages = true;
  };

  home.packages = [ ];
}
