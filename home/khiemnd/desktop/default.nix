{ ... }:

{
  imports = [
    ./caelestia.nix
    ./hyprland.nix
  ];

  # Single clipboard-history owner: cliphist stores, Caelestia renders the UI.
  services.cliphist = {
    enable = true;
    allowImages = true;
  };

  home.packages = [ ];
}
