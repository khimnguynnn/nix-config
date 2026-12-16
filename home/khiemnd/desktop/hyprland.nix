{ config, pkgs, lib, ... }:

let
  mod = "SUPER";
  launcher = "caelestia shell drawers toggle launcher";
in
{
  wayland.windowManager.hyprland = {
    enable = true;
    # Hyprland is also enabled system-wide (modules/desktop/hyprland.nix) so the
    # SDDM session exists; this side owns the user's declarative configuration.
    settings = {
      "$mod" = mod;
      "$terminal" = "ghostty";
      "$fileManager" = "dolphin";
      "$menu" = launcher;

      monitor = [ ",preferred,auto,1" ];

      general = {
        gaps_in = 5;
        gaps_out = 10;
        border_size = 2;
        "col.active_border" = "rgba(c4a7f7ff)";
        "col.inactive_border" = "rgba(3b3a44aa)";
        layout = "dwindle";
        resize_on_border = true;
        allow_tearing = false;
      };

      decoration = {
        rounding = 14;
        active_opacity = 1.0;
        inactive_opacity = 0.97;
        dim_inactive = false;

        blur = {
          enabled = true;
          size = 6;
          passes = 3;
          new_optimizations = true;
          ignore_opacity = true;
          xray = true;
          noise = 0.02;
          contrast = 0.9;
          brightness = 0.85;
          popups = true;
        };

        shadow = {
          enabled = true;
          range = 18;
          render_power = 3;
          color = "rgba(00000055)";
        };
      };

      animations = {
        enabled = true;
        bezier = [
          "easeOutQuint,0.23,1,0.32,1"
          "easeInOutCubic,0.65,0.05,0.36,1"
          "linear,0,0,1,1"
          "almostLinear,0.5,0.5,0.75,1"
          "quick,0.15,0,0.1,1"
        ];
        animation = [
          "global,1,10,default"
          "border,1,5.39,easeOutQuint"
          "windows,1,4.79,easeOutQuint"
          "windowsIn,1,4.1,easeOutQuint,popin 87%"
          "windowsOut,1,1.49,linear,popin 87%"
          "fadeIn,1,1.73,almostLinear"
          "fadeOut,1,1.46,almostLinear"
          "fade,1,3.03,quick"
          "layers,1,3.81,easeOutQuint"
          "layersIn,1,4,easeOutQuint,popin 87%"
          "layersOut,1,1.5,linear,popin 87%"
          "fadeLayersIn,1,1.79,almostLinear"
          "fadeLayersOut,1,1.39,almostLinear"
          "workspaces,1,1.94,easeOutQuint,slide"
          "specialWorkspace,1,3,easeOutQuint,slidevert"
        ];
      };

      input = {
        kb_layout = "us";
        follow_mouse = 1;
        sensitivity = 0;
        numlock_by_default = false;
        touchpad = {
          natural_scroll = true;
          disable_while_typing = true;
          clickfinger_behavior = true;
        };
      };

      dwindle = {
        pseudotile = true;
        preserve_split = true;
        smart_split = false;
      };

      master.new_status = "master";

      misc = {
        force_default_wallpaper = 0;
        disable_hyprland_logo = true;
        disable_splash_rendering = true;
        vfr = true;
        focus_on_activate = true;
      };

      # NOTE: configType is "lua" (Home Manager 26.11 default) - the key
      # `exec-once` cannot be expressed there, it renders invalid Lua. Session
      # autostart is owned by systemd user services instead:
      #   caelestia (programs.caelestia.systemd) + cliphist (services.cliphist),
      # both bound to hyprland-session.target.

      bind = [
        # launchers / core
        "${mod}, RETURN, exec, $terminal"
        "${mod}, D, exec, $menu"
        "${mod}, E, exec, $fileManager"
        "${mod}, Q, killactive"
        "${mod}, V, togglefloating"
        "${mod}, F, fullscreen, 1"
        "${mod}, SHIFT, F, fullscreen, 0"
        "${mod}, L, exec, caelestia shell lock lock"
        "${mod}, TAB, exec, caelestia toggle special"
        "${mod}, escape, exec, caelestia shell drawers toggle session"

        # workspaces
        "${mod}, 1, workspace, 1"
        "${mod}, 2, workspace, 2"
        "${mod}, 3, workspace, 3"
        "${mod}, 4, workspace, 4"
        "${mod}, 5, workspace, 5"
        "${mod}, 6, workspace, 6"
        "${mod}, SHIFT, 1, movetoworkspace, 1"
        "${mod}, SHIFT, 2, movetoworkspace, 2"
        "${mod}, SHIFT, 3, movetoworkspace, 3"
        "${mod}, SHIFT, 4, movetoworkspace, 4"
        "${mod}, SHIFT, 5, movetoworkspace, 5"
        "${mod}, SHIFT, 6, movetoworkspace, 6"
        "${mod}, mouse_down, workspace, e+1"
        "${mod}, mouse_up, workspace, e-1"

        # window focus/move
        "${mod}, left, movefocus, l"
        "${mod}, right, movefocus, r"
        "${mod}, up, movefocus, u"
        "${mod}, down, movefocus, d"
        "${mod}, SHIFT, left, movewindow, l"
        "${mod}, SHIFT, right, movewindow, r"
        "${mod}, SHIFT, up, movewindow, u"
        "${mod}, SHIFT, down, movewindow, d"

        # screenshots (grim + slurp + satty) and recording
        ", PRINT, exec, caelestia screenshot"
        "${mod}, PRINT, exec, caelestia screenshot -r"
        "${mod}, SHIFT, PRINT, exec, grim -g \"$(slurp)\" - | satty --filename -"
        "${mod}, ALT, R, exec, caelestia record -s"
        "${mod}, SHIFT, V, exec, caelestia clipboard"
        "${mod}, period, exec, caelestia emoji -p"

        # media / hardware keys
        ", XF86AudioRaiseVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"
        ", XF86AudioLowerVolume, exec, wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
        ", XF86AudioMute, exec, wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
        ", XF86AudioPlay, exec, playerctl play-pause"
        ", XF86AudioNext, exec, playerctl next"
        ", XF86AudioPrev, exec, playerctl previous"
        ", XF86MonBrightnessUp, exec, brightnessctl set 5%+"
        ", XF86MonBrightnessDown, exec, brightnessctl set 5%-"
      ];

      bindm = [
      ];

      windowrule = [
        "float on, match:class ^(org\\.pulseaudio\\.pavucontrol)$"
        "size 900 600, match:class ^(org\\.pulseaudio\\.pavucontrol)$"
        "float on, match:class ^(blueman-manager)$"
        "float on, match:title ^(Picture-in-Picture)$"
      ];
    };
  };

  # Caelestia wallpapers live here; the shell sets them via hyprland's
  # background layer itself (no hyprpaper, no swaybg).
  home.packages = with pkgs; [
    brightnessctl
    playerctl
  ];
}
