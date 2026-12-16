{
  config,
  pkgs,
  lib,
  ...
}:

let
  # Ghostty's command: attach to the herdr server; when herdr detaches (prefix+q)
  # drop to a plain fish shell instead of closing the window.
  ghosttyCommand = pkgs.writeShellApplication {
    name = "ghostty-herdr";
    runtimeInputs = [
      pkgs.herdr
      pkgs.fish
    ];
    text = ''
      herdr || true
      exec fish
    '';
  };
in
{
  # Ghostty: primary terminal. Colours are declared inline (no theme-name
  # dependency, so activation cannot fail on a missing theme file) and match the
  # desktop palette: near-black surfaces, lavender accent.
  programs.ghostty = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      # Open into herdr (TUI); herdr owns tabs/splits, so Ghostty's own tab
      # (ctrl+shift+t) and split (ctrl+shift+enter) bindings are not declared.
      command = "${ghosttyCommand}/bin/ghostty-herdr";
      font-family = "JetBrainsMono Nerd Font";
      font-size = 12;
      font-feature = [
        "calt"
        "liga"
      ];
      background = "#16151a";
      foreground = "#e6e1ea";
      cursor-color = "#c4a7f7";
      cursor-text = "#16151a";
      selection-background = "#3b3a44";
      selection-foreground = "#e6e1ea";
      palette = [
        "0=#16151a"
        "1=#ed8796"
        "2=#a6da95"
        "3=#eed49f"
        "4=#8aadf4"
        "5=#c4a7f7"
        "6=#91d7e3"
        "7=#b4aebb"
        "8=#4a4753"
        "9=#f0a0ab"
        "10=#b7e5a8"
        "11=#f5e0b0"
        "12=#a5c0f7"
        "13=#d6c2ff"
        "14=#a9e5ee"
        "15=#e6e1ea"
      ];
      background-opacity = 0.94;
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
      keybind = [ "ctrl+shift+w=close_surface" ];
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
      background = "#16151a";
      foreground = "#e6e1ea";
      background_opacity = "0.95";
      confirm_os_window_close = 0;
      enable_audio_bell = false;
      window_padding_width = 10;
      cursor = "#c4a7f7";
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
