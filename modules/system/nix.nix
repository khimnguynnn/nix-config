{
  config,
  pkgs,
  lib,
  ...
}:

{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    # trusted-users is left at its default (`root` only). A trusted user may
    # pass `--option post-build-hook ...`, which the daemon executes as root -
    # i.e. passwordless root, contradicting the sudo policy of this repo.
    # Flakes do not require it.
  };

  # Keep the store from growing without bound, but never delete the generation
  # we might need to roll back to.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
    randomizedDelaySec = "45m";
  };

  nix.optimise.automatic = true;

  nixpkgs.config.allowUnfree = true;

  # Flake-based rebuilds need the flake to be in the store or referenced by path;
  # keep the config repo comfortably reachable for `nixos-rebuild --flake`.
  environment.sessionVariables.NIX_CONFIG_DIR = "/home/khiemnd/nix-config";
}
