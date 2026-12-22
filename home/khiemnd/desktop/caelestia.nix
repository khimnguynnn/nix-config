{
  config,
  pkgs,
  inputs,
  lib,
  ...
}:

{
  # Official Caelestia Home Manager module (flake: github:caelestia-dots/shell).
  # The shell owns: bar, launcher, notifications, OSD, lock screen, wallpaper,
  # clipboard UI, screenshot/recording UI. No second bar/dunst/hyprlock/etc.
  imports = [ inputs.caelestia.homeManagerModules.default ];

  programs.caelestia = {
    enable = true;
    # Patch the notification click handler: clicking a notification body should
    # invoke its "default" action (freedesktop behaviour — e.g. Telegram's
    # "Open" jumps to the chat). Upstream (all versions, incl. current master)
    # only auto-invokes when a notification has exactly ONE action, so Telegram
    # notifications — which also carry a "Mark as read" action — do nothing on
    # body click and force expand-then-click. Invoke the default action (or the
    # first) whenever there is at least one. --replace-fail makes a rebuild
    # surface loudly if upstream ever changes this snippet.
    package = inputs.caelestia.packages.${pkgs.stdenv.hostPlatform.system}.with-cli.overrideAttrs (old: {
      postFixup = (old.postFixup or "") + ''
        qml=$out/share/caelestia-shell/modules/notifications/Notification.qml
        substituteInPlace "$qml" \
          --replace-fail 'actions.length === 1' 'actions.length >= 1'
        substituteInPlace "$qml" \
          --replace-fail \
            'actions[0].invoke();' \
            '(actions.find(a => a.identifier === "default") || actions[0]).invoke();'
      '';
    });
    # The shell flake bundles its matching CLI. Installing nixpkgs' caelestia-cli
    # as well would put two different CLI versions on PATH that write different
    # theme files; every binding below uses this one instead.
    cli.enable = true;
    # Started as a systemd user service bound to hyprland-session.target
    # (Home Manager starts that target from the Hyprland startup hook), so it
    # restarts on failure and is never launched twice.
    systemd.enable = true;

    # Declarative shell.json (HM now owns ~/.config/caelestia/shell.json).
    settings = {
      appearance.transparency.enabled = false;
      # Clicking a notification body invokes its default action (e.g. a Telegram
      # notification jumps to that chat). Off by default in the shell, which is
      # why clicks did nothing. Note: this shell version only auto-invokes when
      # the notification carries exactly one action.
      notifs.actionOnClick = true;
      # Lotus' direct-commit mode injects keys through a transient wlr virtual
      # keyboard (layout "lotus-wlr-virtual-keyboard"), toggling the active
      # layout on every burst. Silence the layout-changed toast; the real
      # layout switching still works.
      utilities.toasts.kbLayoutChanged = false;
      # Upstream default idle chain is lock(180s) -> dpms off(300s) ->
      # suspendThenHibernate(600s). Keep lock + screen-off, drop the sleep step.
      general.idle.timeouts = [
        {
          timeout = 180;
          idleAction = "lock";
        }
        {
          timeout = 300;
          idleAction = "dpms off";
          returnAction = "dpms on";
        }
      ];
    };
  };

  # Wallpaper ships with the repo (HM links it into ~/Pictures/Wallpapers).
  # `caelestia wallpaper -f <file>` derives the Material-You colour scheme from
  # the image and writes the GTK/Qt/btop/terminal themes - that *is* the dynamic
  # wallpaper-based theming, so nothing else may own those theme files.
  home.file."Pictures/Wallpapers/lavender-dusk.png".source = ../../../wallpapers/lavender-dusk.png;

  # Apply the wallpaper-derived scheme once, on the first graphical session.
  # Guarded so a user-chosen wallpaper/scheme is never overwritten afterwards.
  systemd.user.services.caelestia-theme-init = {
    Unit = {
      Description = "Apply the default wallpaper-derived colour scheme (first run only)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "caelestia-theme-init" ''
        state="''${XDG_STATE_HOME:-$HOME/.local/state}/caelestia/wallpaper/path.txt"
        [ -s "$state" ] && exit 0
        # wait briefly for the compositor, then set wallpaper + derived colours
        for _ in 1 2 3 4 5 6 7 8 9 10; do
          hyprctl version >/dev/null 2>&1 && break
          sleep 1
        done
        exec ${config.programs.caelestia.cli.package}/bin/caelestia wallpaper -f "$HOME/Pictures/Wallpapers/lavender-dusk.png"
      '';
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
  # swappy is the editor Caelestia's region picker opens. Its default
  # save_dir ($HOME/Desktop) does not exist here, so Save failed silently and
  # Copy gave no feedback; save next to the shell's own screenshots and close
  # the window once the image is saved/copied.
  xdg.configFile."swappy/config".text = lib.generators.toINI { } {
    Default = {
      save_dir = "${config.home.homeDirectory}/Pictures/Screenshots";
      save_filename_format = "swappy-%Y%m%d-%H%M%S.png";
      early_exit = true;
    };
  };

  home.packages = with pkgs; [
    bibata-caelestia
    matugen

    # screenshot / recording / clipboard stack used by the shell + keybinds
    fuzzel # `caelestia emoji -p` (dmenu-style emoji picker)
    grim
    slurp
    satty
    wl-clipboard
    cliphist
    gpu-screen-recorder
    swappy
  ];
}
