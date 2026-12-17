{
  config,
  pkgs,
  lib,
  ...
}:

{
  # Herdr TUI (`herdr`, the terminal build) configuration. Herdr reads
  # ~/.config/herdr/config.toml.
  #
  # Herdr writes this file itself (settings UI, `herdr channel set`,
  # `herdr config reset-keys`). Because Home Manager owns it as a read-only
  # store symlink, those in-app writes fail with EROFS - change settings here
  # and `nixos-rebuild` instead (including `herdr config reset-keys`, which
  # rewrites config.toml). To go back to an unmanaged file: remove this module.
  #
  # Binding rules for this host: prefix is ctrl+b (tmux-style). Never bind
  # `alt+<letter>` for letters in keyd's [alt] layer
  # (modules/desktop/input.nix: a c v x z s f g n o p r t w l q -> Ctrl+letter
  # at evdev level), or herdr receives ctrl+<letter> and the binding never
  # fires. Safe alt letters: b d e h i j k m u y. Shift, ctrl and digits are
  # unaffected by keyd.
  xdg.configFile."herdr/config.toml".text = ''
    # First-run setup is skipped only when this key exists and is false;
    # omitting it makes herdr show the onboarding/settings popup on every start.
    onboarding = false

    [theme]
    name = "one-dark"
    auto_switch = false

    [ui]
    # prefix+c creates a tab immediately instead of prompting for a name.
    prompt_new_tab_name = false
    sidebar_width = 28

    [ui.toast]
    # Desktop notifications through the OS notification service (org.freedesktop.Notifications),
    # which on this host is the Caelestia shell. "herdr" would show an in-app toast instead.
    delivery = "system"

    [keys]
    prefix = "ctrl+b"

    # Workspace / worktree navigation. Shift rather than alt: see keyd note above.
    previous_workspace = "prefix+shift+h"
    next_workspace = "prefix+shift+l"
    switch_workspace = "prefix+shift+1..9"
    open_worktree = "prefix+shift+o"
    # prefix+shift+d stays the default close_workspace; removing a worktree is
    # destructive-ish (asks to confirm) so it gets a longer chord.
    remove_worktree = "prefix+alt+shift+d"
    focus_agent = "prefix+alt+1..9"
    move_tab_previous = "alt+shift+left"
    move_tab_next = "alt+shift+right"

    # Popups for lazily-invoked TUI tools. These do not touch the tab layout.
    [[keys.command]]
    key = "prefix+ctrl+g"
    type = "popup"
    command = "lazygit"
    width = "80%"
    height = "80%"

    [[keys.command]]
    key = "prefix+alt+d"
    type = "popup"
    command = "lazydocker"
    width = "80%"
    height = "80%"

    [[keys.command]]
    key = "prefix+alt+y"
    type = "pane"
    command = "yazi"
  '';
}
