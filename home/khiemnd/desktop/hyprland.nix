{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

let
  # Palette — matches wallpapers/lavender-dusk.png and the Caelestia scheme so the
  # compositor, the shell and the wallpaper all agree on the accent colour.
  accent = "rgba(c4a7f7ff)";
  accentDim = "rgba(3b3a44aa)";

  # Programs referenced by the keybindings.
  terminal = "ghostty";
  fileManager = "dolphin";

  # Caelestia IPC: `caelestia shell <target> <function> [args]`.
  # The CLI that ships with the shell flake (programs.caelestia.cli.package) -
  # not nixpkgs' caelestia-cli, which is a different version.
  caelestiaCli = "${config.programs.caelestia.cli.package}/bin/caelestia";
  caelestia = "${caelestiaCli} shell";

  # Alt+Tab switcher: snappy-switcher (pure-C Wayland layer-shell overlay).
  # `next --mod alt` cycles the selection on each Tab while Alt is held, and the
  # daemon dismisses + activates the choice when Alt is released — the Windows
  # hold-Alt behaviour. `--mod` MUST match the bind's modifier or it errors.
  # The monocle layout keeps every tiled window full-size, so the chosen window
  # just comes to the front.
  snappy = "${inputs.snappy-switcher.packages.${pkgs.system}.default}/bin/snappy-switcher";

  # macOS Cmd+` : cycle between windows of the SAME app (e.g. two Chrome
  # profile windows). Collects mapped windows sharing the active window's
  # class, sorted stably by address, and focuses the next (or previous) one,
  # wrapping around. Does nothing if the app has only one window. The
  # monocle layout shows whatever it lands on full-size.
  sameAppSwitcher = pkgs.writeShellApplication {
    name = "same-app-switcher";
    runtimeInputs = [ pkgs.jq ];
    text = ''
      dir="''${1:-next}"
      active=$(hyprctl activewindow -j)
      class=$(printf '%s' "$active" | jq -r '.class // empty')
      cur=$(printf '%s' "$active" | jq -r '.address // empty')
      [ -z "$class" ] && exit 0

      mapfile -t wins < <(hyprctl clients -j \
        | jq -r --arg c "$class" '[ .[] | select(.class == $c and .workspace.id >= 0 and .mapped == true) ] | sort_by(.address) | .[].address')

      n=''${#wins[@]}
      [ "$n" -le 1 ] && exit 0

      idx=0
      for i in "''${!wins[@]}"; do
        if [ "''${wins[$i]}" = "$cur" ]; then
          idx=$i
          break
        fi
      done

      if [ "$dir" = "prev" ]; then
        next=$(( (idx - 1 + n) % n ))
      else
        next=$(( (idx + 1) % n ))
      fi

      hyprctl dispatch "hl.dsp.focus({ window = 'address:''${wins[$next]}' })" >/dev/null
    '';
  };

  # Copy the screenshot path as plain text so it can be pasted into apps that
  # don't accept clipboard images (e.g. OpenCode's TUI). If the clipboard holds
  # a PNG, save it under $XDG_RUNTIME_DIR (tmpfs, gone on reboot/logout);
  # otherwise fall back to the newest saved screenshot.
  screenshotPath = pkgs.writeShellApplication {
    name = "screenshot-path";
    runtimeInputs = with pkgs; [
      wl-clipboard
      coreutils
      libnotify
    ];
    text = ''
      dir="''${XDG_RUNTIME_DIR:-/tmp}/screenshots"
      saved="$HOME/Pictures/Screenshots"
      mkdir -p "$dir"

      file=""
      if wl-paste --list-types 2>/dev/null | grep -qx 'image/png'; then
        file="$dir/clipboard-$(date +%Y%m%d-%H%M%S).png"
        wl-paste --type image/png > "$file"
      else
        file=$(find "$dir" "$saved" -maxdepth 1 -type f -name '*.png' -printf '%T@ %p\n' 2>/dev/null | sort -nr | head -n1 | cut -d' ' -f2-)
      fi

      if [ -n "$file" ] && [ -s "$file" ]; then
        wl-copy "$file"
        notify-send -a caelestia-cli "Screenshot path copied" "$file"
      else
        notify-send -a caelestia-cli "No screenshot found" "Take a screenshot first"
        exit 1
      fi
    '';
  };

  # Home Manager 26.11 renders `settings` as hl.<key>(...) calls, which only
  # matches Hyprland's Lua API for the dispatcher/namespace functions. Structural
  # configuration (hl.config / hl.curve / hl.animation / hl.monitor /
  # hl.window_rule) and all binds are therefore written as Lua in an
  # extraLuaFiles module, which Home Manager requires before its own
  # `hl.on("hyprland.start")` hook — so a config error cannot leave the session
  # without a started graphical-session.target.
  configLua = ''
    --  ---------------------------------------------------------------
    --  Monitors: one preferred-mode output, scale auto. Caelestia reads the
    --  same monitor list for its per-monitor bar layout.
    --  ---------------------------------------------------------------
    --  Wildcard first: any output that has no explicit rule uses its preferred
    --  mode. The named rule below then wins for the attached panel.
    hl.monitor({
      output   = "",
      mode     = "preferred",
      position = "auto",
      scale    = "auto",
    })

    --  Main panel (1920x1080, FreeSync 48-144Hz). Its "preferred" mode is 60Hz,
    --  so the refresh rate must be requested explicitly: "WIDTHxHEIGHT@RATE".
    --  Cable/port note: 1080p144 needs ~325MHz TMDS, i.e. HDMI 2.0 or DP.
    hl.monitor({
      output   = "HDMI-A-1",
      mode     = "1920x1080@144",
      position = "auto",
      scale    = 1,
    })

    --  ---------------------------------------------------------------
    --  Look and feel: gaps 5/10, rounding 14, lavender accent, subtle blur.
    --  ---------------------------------------------------------------
    hl.config({
      general = {
        gaps_in  = 5,
        gaps_out = 10,

        border_size = 2,

        col = {
          active_border   = "${accent}",
          inactive_border = "${accentDim}",
        },

        resize_on_border = true,
        allow_tearing    = false,
        --  Native monocle: every tiled window always fills the work area, so
        --  switching never resizes anything. (The old "maximize on focus" hook
        --  shrank unfocused windows back to their dwindle tile, e.g. Telegram
        --  to 443x246, and Telegram dropped its message-field focus on that
        --  relayout - Alt+Tab back then needed a click before typing.)
        layout           = "monocle",
      },

      decoration = {
        rounding       = 14,
        rounding_power = 2,

        active_opacity   = 1.0,
        -- Very slight de-emphasis of unfocused windows; terminals and editors
        -- stay readable.
        inactive_opacity = 0.97,

        shadow = {
          enabled      = true,
          range        = 18,
          render_power = 3,
          color        = 0x66121016,
        },

        blur = {
          enabled        = true,
          size           = 6,
          passes         = 3,
          ignore_opacity = true,
          xray           = true,
          noise          = 0.02,
          contrast       = 0.9,
          brightness     = 0.85,
          vibrancy       = 0.17,
        },
      },

      animations = {
        enabled = true,
      },

      dwindle = {
        preserve_split = true,
        smart_split    = false,
      },

      master = {
        new_status = "master",
      },

      misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,
        vrr                     = 1, -- VRR on for fullscreen/game windows only
        focus_on_activate        = true,
        mouse_move_enables_dpms  = false,
        key_press_enables_dpms   = true,
      },

      cursor = {
        -- Don't warp the pointer to a window when it is activated (e.g. clicking
        -- a notification to jump to its app, or focus_on_activate raising a
        -- window). Keep the mouse where it is instead of recentering it.
        no_warps = true,
      },

      input = {
        kb_layout    = "us",
        follow_mouse = 1,
        sensitivity  = 0,
        numlock_by_default = false,
        -- Mouse scroll stays at full speed globally (hi-res smooth scroll in
        -- Chrome/GUI). The Logitech wheel's hi-res events make TUIs (k9s) jump
        -- multiple rows per notch, so terminals get a per-window slowdown via the
        -- "slow-terminal-scroll" window rule below instead of a global factor.

        touchpad = {
          natural_scroll = true,
          tap_to_click = true,
        },
      },

      ecosystem = {
        no_update_news = true,
      },
    })

    --  ---------------------------------------------------------------
    --  Motion: five curves and a full animation set (smooth, 200-400ms).
    --  ---------------------------------------------------------------
    hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}   } })
    hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}  } })
    hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}  } })
    hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}  } })
    hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}     } })

    hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
    hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
    hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, bezier = "easeOutQuint" })
    hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  bezier = "easeOutQuint", style = "popin 87%" })
    hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
    hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
    hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
    hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
    hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
    hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
    hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
    hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
    hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
    hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
    hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
    hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
    hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })

    --  ---------------------------------------------------------------
    --  Auto-start: nothing. Caelestia runs from its user service and owns
    --  bar / notifications / clipboard UI / wallpaper; cliphist and the fcitx5
    --  daemon are user services too. No second bar, no second notifier.
    --  ---------------------------------------------------------------

    --  ---------------------------------------------------------------
    --  Keybindings. "MOD + KEY" order matters: all modifiers first.
    --  ---------------------------------------------------------------
    local mod = "SUPER"

    -- applications
    hl.bind(mod .. " + RETURN",        hl.dsp.exec_cmd("${terminal}"))
    --  Raw terminal escape hatch: Ghostty starts herdr directly, Kitty is a
    --  plain fish session (no multiplexer) for quick one-off commands.
    hl.bind(mod .. " + SHIFT + RETURN", hl.dsp.exec_cmd("kitty"))
    hl.bind(mod .. " + D",             hl.dsp.exec_cmd("${caelestia} drawers toggle launcher"))
    --  Launcher also on Super+Space (Windows Start / Spotlight muscle memory).
    hl.bind(mod .. " + SPACE",         hl.dsp.exec_cmd("${caelestia} drawers toggle launcher"))
    hl.bind(mod .. " + E",             hl.dsp.exec_cmd("${fileManager}"))
    hl.bind(mod .. " + Q",             hl.dsp.window.close())
    hl.bind(mod .. " + V",             hl.dsp.window.float({ action = "toggle" }))
    hl.bind(mod .. " + P",             hl.dsp.window.pseudo({ action = "toggle" }))
    hl.bind(mod .. " + J",             hl.dsp.layout("togglesplit"))
    hl.bind(mod .. " + F",             hl.dsp.window.fullscreen({ action = "toggle", mode = "fullscreen" }))
    hl.bind(mod .. " + SHIFT + F",     hl.dsp.window.fullscreen({ action = "toggle", mode = "maximized" }))
    --  Super+M: toggle the current workspace between monocle (default) and
    --  dwindle, for splitting the screen side by side and back.
    hl.bind(mod .. " + M", function()
      local ws = hl.get_active_special_workspace() or hl.get_active_workspace()
      if not ws then return end
      local next_layout = (ws.tiled_layout == "monocle") and "dwindle" or "monocle"
      hl.workspace_rule({ workspace = ws.addressable_name, layout = next_layout })
    end)
    hl.bind(mod .. " + L",             hl.dsp.exec_cmd("${caelestia} lock lock"))
    hl.bind(mod .. " + TAB",           hl.dsp.workspace.toggle_special("magic"))
    hl.bind(mod .. " + SHIFT + TAB",   hl.dsp.window.move({ workspace = "special:magic" }))
    hl.bind(mod .. " + escape",        hl.dsp.exec_cmd("${caelestia} drawers toggle session"))
    hl.bind(mod .. " + G",             hl.dsp.group.toggle())

    -- focus
    hl.bind(mod .. " + left",  hl.dsp.focus({ direction = "left" }))
    hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
    hl.bind(mod .. " + up",    hl.dsp.focus({ direction = "up" }))
    hl.bind(mod .. " + down",  hl.dsp.focus({ direction = "down" }))

    --  Alt+Tab / Alt+Shift+Tab: snappy-switcher overlay. Hold Alt, tap Tab to
    --  advance (Shift+Tab to go back); release Alt to commit. The daemon is
    --  started from the hyprland.start hook below. `--mod alt` must match ALT.
    hl.bind("ALT + Tab",         hl.dsp.exec_cmd("${snappy} next --mod alt"))
    hl.bind("ALT + SHIFT + Tab", hl.dsp.exec_cmd("${snappy} prev --mod alt"))

    --  macOS Cmd+` : cycle windows of the same app (e.g. two Chrome profiles).
    --  Alt+` forward, Alt+Shift+` backward. keyd leaves grave unmapped, so
    --  Hyprland receives it.
    hl.bind("ALT + grave",         hl.dsp.exec_cmd("${sameAppSwitcher}/bin/same-app-switcher next"))
    hl.bind("ALT + SHIFT + grave", hl.dsp.exec_cmd("${sameAppSwitcher}/bin/same-app-switcher prev"))

    -- move windows
    hl.bind(mod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
    hl.bind(mod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
    hl.bind(mod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
    hl.bind(mod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

    -- workspaces 1-6
    for i = 1, 6 do
      hl.bind(mod .. " + " .. i,         hl.dsp.focus({ workspace = i }))
      hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i, follow = true }))
    end

    -- cycle workspaces with the scroll wheel
    hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
    hl.bind(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

    -- move / resize with the mouse
    hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
    hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

    -- Caelestia CLI subcommands (NOT `caelestia shell ...`: there `-r` means
    -- --restart, so `shell screenshot -r` restarted the whole shell)
    hl.bind("PRINT",               hl.dsp.exec_cmd("${caelestiaCli} screenshot"))
    hl.bind("SUPER + PRINT",       hl.dsp.exec_cmd("${caelestiaCli} screenshot -r"))
    --  Copy the screenshot's file path as text (pastes into OpenCode, which
    --  cannot read the image clipboard in this session).
    hl.bind("SUPER + SHIFT + PRINT", hl.dsp.exec_cmd("${screenshotPath}/bin/screenshot-path"))
    hl.bind("SUPER + SHIFT + R",   hl.dsp.exec_cmd("${caelestiaCli} record"))
    hl.bind("SUPER + SHIFT + S",   hl.dsp.exec_cmd("${caelestiaCli} record -r"))
    hl.bind("SUPER + SHIFT + V",   hl.dsp.exec_cmd("${caelestiaCli} clipboard"))
    hl.bind("SUPER + period",      hl.dsp.exec_cmd("${caelestiaCli} emoji -p"))

    -- hardware keys
    hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
    hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
    hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
    hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })
    hl.bind("XF86AudioNext",        hl.dsp.exec_cmd("playerctl next"),       { locked = true })
    hl.bind("XF86AudioPause",       hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
    hl.bind("XF86AudioPlay",        hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
    hl.bind("XF86AudioPrev",        hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

    --  ---------------------------------------------------------------
    --  Window rules: float the few dialogs that expect it. Effects are last
    --  match wins, so keep the generic float rule first.
    --  ---------------------------------------------------------------
    hl.window_rule({
      name  = "float-pavucontrol",
      match = { class = "^(org\\.pulseaudio\\.pavucontrol)$" },
      float = true,
      size  = { 900, 640 },
      center = true,
    })

    hl.window_rule({
      name  = "float-blueman",
      match = { class = "^(blueman-manager)$" },
      float = true,
      size  = { 900, 700 },
      center = true,
    })

    hl.window_rule({
      name  = "float-pip",
      match = { title = "^(Picture-in-Picture)$" },
      float = true,
    })

    -- XWayland drag fix (upstream-recommended)
    hl.window_rule({
      name  = "fix-xwayland-drags",
      match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
      },
      no_focus = true,
    })

    -- Ignore maximize requests (most Wayland apps behave better)
    hl.window_rule({
      name           = "suppress-maximize-events",
      match          = { class = ".*" },
      suppress_event = "maximize",
    })

    -- Slow the mouse wheel to ~one row per notch inside terminals only, so k9s
    -- and other TUIs stop over-scrolling from the Logitech hi-res wheel. GUI
    -- apps keep the full global scroll_factor. Tune the value (lower = slower).
    hl.window_rule({
      name        = "slow-terminal-scroll",
      match       = { class = "^(com\\.mitchellh\\.ghostty|kitty)$" },
      scroll_mouse = 0.4,
    })

    --  The snappy-switcher daemon is started by a systemd user service
    --  (see systemd.user.services.snappy-switcher below), not from here: the
    --  hyprland.start hook raced the compositor on a cold boot and the daemon
    --  died, so Alt+Tab needed a manual restart each login.
  '';
in
{
  wayland.windowManager.hyprland = {
    enable = true;

    # Hyprland is also enabled system-wide (modules/desktop/hyprland.nix) so the
    # SDDM session exists; this side owns the user's declarative configuration.
    # Package and portal package are left to NixOS (modules/services/portals.nix)
    # so there is exactly one portal service and one Hyprland build.
    package = null;
    portalPackage = null;

    # See configLua above: structural config and binds live in Lua.
    settings = { };

    extraLuaFiles."ms01" = configLua;

    systemd.enable = true;
    systemd.variables = [ "--all" ];
  };

  # snappy-switcher (Alt+Tab overlay) daemon as a session service: starts with
  # the graphical session, restarts if it dies, and inherits the Hyprland env
  # imported by systemd.variables above. Reliable across logins, unlike the
  # old hyprland.start exec hook which raced the compositor.
  systemd.user.services.snappy-switcher = {
    Unit = {
      Description = "snappy-switcher daemon (Alt+Tab overlay)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      # Don't give up restarting: a Hyprland reload closes snappy's layer
      # surface and the daemon exits cleanly, which must not be the end of it.
      StartLimitIntervalSec = 0;
    };
    Service = {
      ExecStart = "${snappy} --daemon";
      # "always", not "on-failure": the daemon exits with status 0 when the
      # compositor closes its layer surface on a config reload, so on-failure
      # left it dead and Alt+Tab stopped working until the next login.
      Restart = "always";
      RestartSec = 2;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # Caelestia paints the wallpaper itself (no hyprpaper / swaybg).
  home.packages = [
    pkgs.brightnessctl
    pkgs.playerctl
    inputs.snappy-switcher.packages.${pkgs.system}.default
  ];
}
