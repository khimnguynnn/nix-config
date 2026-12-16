{ config, pkgs, lib, ... }:

{
  # Ghostty: primary terminal.
  programs.ghostty = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      font-family = "JetBrainsMono Nerd Font";
      font-size = 12;
      font-feature = [ "calt" "liga" ];
      theme = "catppuccin-mocha";
      background-opacity = 0.92;
      background-blur = 20;
      window-padding-x = 12;
      window-padding-y = 10;
      window-decoration = false;
      gtk-titlebar = false;
      cursor-style = "bar";
      cursor-style-blink = true;
      mouse-hide-while-typing = true;
      copy-on-select = "clipboard";
      confirm-close-surface = false;
      shell-integration = "fish";
      keybind = [
        "ctrl+shift+t=new_tab"
        "ctrl+shift+w=close_surface"
        "ctrl+shift+enter=new_split:down"
      ];
    };
  };

  # Kitty: fallback terminal (kept minimal).
  programs.kitty = {
    enable = true;
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 12;
    };
    settings = {
      background_opacity = "0.94";
      confirm_os_window_close = 0;
      enable_audio_bell = false;
      window_padding_width = 10;
      cursor_shape = "beam";
      mouse_hide_wait = 2;
      shell_integration = "enabled";
    };
    keybindings = {
      "ctrl+shift+t" = "new_tab";
      "ctrl+shift+w" = "close_tab";
    };
  };
}
