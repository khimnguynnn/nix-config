{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs.yazi = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      # yazi renamed the `manager` section to `mgr`; settings under the old
      # name are silently dropped.
      mgr = {
        ratio = [
          1
          3
          4
        ];
        show_hidden = false;
        sort_by = "natural";
        sort_dir_first = true;
      };
      preview = {
        wrap = "yes";
      };
    };
    keymap = {
      mgr.prepend_keymap = [
        {
          on = [
            "g"
            "h"
          ];
          run = "cd ~";
          desc = "Go home";
        }
        {
          on = [
            "g"
            "c"
          ];
          run = "cd ~/nix-config";
          desc = "Go to nix-config";
        }
      ];
    };
  };

  programs.bat = {
    enable = true;
    config = {
      theme = "Catppuccin Mocha";
      style = "numbers,changes,header";
      italic-text = "always";
    };
  };

  programs.eza = {
    enable = true;
    enableFishIntegration = true;
    icons = "auto";
    git = true;
  };
}
