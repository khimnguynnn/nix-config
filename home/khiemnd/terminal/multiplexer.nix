{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs.zellij = {
    enable = true;
    enableFishIntegration = false; # fish init handles it explicitly
    settings = {
      default_shell = "fish";
      copy_command = "wl-copy";
      copy_clipboard = "system";
      theme = "catppuccin-mocha";
      pane_frames = true;
      show_startup_tips = false;
      show_release_notes = false;
      simplified_ui = false;
      default_layout = "compact";
    };
  };
}
