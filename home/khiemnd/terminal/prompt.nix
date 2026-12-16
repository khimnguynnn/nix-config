{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs.starship = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      format = lib.concatStrings [
        "$username"
        "$hostname"
        "$directory"
        "$git_branch"
        "$git_status"
        "$nix_shell"
        "$kubernetes"
        "$terraform"
        "$aws"
        "$golang"
        "$nodejs"
        "$python"
        "$rust"
        "$fill"
        "$cmd_duration"
        "$time"
        "$line_break"
        "$character"
      ];

      right_format = "";

      palette = "caelestia";

      palettes.caelestia = {
        lavender = "#c4a7f7";
        lavender_dim = "#9b87c4";
        surface = "#1e1d24";
        text = "#e6e1ea";
        subtext = "#b4aebb";
        green = "#a6da95";
        yellow = "#eed49f";
        red = "#ed8796";
        blue = "#8aadf4";
      };

      username = {
        style_user = "bold lavender";
        style_root = "bold red";
        format = "[$user]($style) ";
        show_always = false;
      };

      hostname = {
        ssh_only = true;
        format = "[@$hostname]($style) ";
        style = "lavender_dim";
      };

      directory = {
        style = "bold text";
        truncation_length = 4;
        truncate_to_repo = true;
        substitutions = {
          "Documents" = "󰈙 ";
          "Downloads" = "󰉍 ";
          "Pictures" = "󰉏 ";
          "Videos" = "󰎁 ";
          "nix-config" = " ";
        };
      };

      git_branch = {
        style = "lavender";
        format = "[$branch]($style) ";
      };

      git_status = {
        style = "yellow";
        format = "([$all_status$ahead_behind]($style) )";
      };

      nix_shell = {
        style = "blue";
        format = "[$state]($style) ";
        heuristic = true;
      };

      kubernetes = {
        disabled = false;
        style = "blue";
        format = "[$context(/$namespace)]($style) ";
      };

      terraform = {
        style = "lavender";
        format = "[$workspace]($style) ";
      };

      cmd_duration = {
        min_time = 2000;
        style = "subtext";
        format = "[$duration]($style) ";
      };

      time = {
        disabled = false;
        time_format = "%H:%M";
        style = "subtext";
        format = "[$time]($style) ";
      };

      character = {
        success_symbol = "[❯](bold lavender)";
        error_symbol = "[❯](bold red)";
        vimcmd_symbol = "[❮](bold green)";
      };
    };
  };
}
