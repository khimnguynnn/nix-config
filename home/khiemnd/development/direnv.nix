{ config, pkgs, ... }:

{
  programs.direnv = {
    enable = true;
    enableFishIntegration = true;
    nix-direnv.enable = true;
    config.global.hide_env_diff = true;
  };
}
