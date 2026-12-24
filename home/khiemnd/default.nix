{
  config,
  pkgs,
  inputs,
  username,
  lib,
  ...
}:

{
  imports = [
    ./terminal
    ./development
    ./devops
    ./security
    ./ai-agents
    ./theming
    ./desktop
  ];

  home = {
    username = username;
    homeDirectory = "/home/${username}";
    stateVersion = "26.11";

    sessionVariables = {
      EDITOR = "hx";
      VISUAL = "hx";
      PAGER = "less";
      MANPAGER = "sh -c 'col -bx | bat -l man -p'";
      BROWSER = "google-chrome-stable";
      TERMINAL = "ghostty";
      # nix-direnv + direnv
      DIRENV_LOG_FORMAT = "";
    };

    sessionPath = [
      "$HOME/.local/bin"
      "$HOME/.nix-profile/bin"
    ];
  };

  programs.home-manager.enable = true;

  # XDG user directories (Pictures/Wallpapers is used by Caelestia).
  xdg.userDirs = {
    enable = true;
    createDirectories = true;
    pictures = "${config.home.homeDirectory}/Pictures";
  };

  home.activation.createWallpaperDirs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run mkdir -p "${config.home.homeDirectory}/Pictures/Wallpapers" \
                 "${config.home.homeDirectory}/Pictures/Screenshots" \
                 "${config.home.homeDirectory}/Videos/Recordings"
  '';
}
