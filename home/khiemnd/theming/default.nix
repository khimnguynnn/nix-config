{
  config,
  pkgs,
  lib,
  ...
}:

{
  # ---------------------------------------------------------------------------
  # Ownership: the *runtime* colour theme (GTK CSS, dconf gtk-theme /
  # color-scheme / icon-theme, Qt qtengine colours) is owned by Caelestia, which
  # derives it from the current wallpaper (`caelestia wallpaper -f …` ->
  # apply_colours). This module only provides the static foundation:
  # cursor, icon theme, font rendering, and the packages the runtime themes need.
  # Nothing here re-asserts a colour scheme on every rebuild, so a wallpaper
  # change is never undone by `nixos-rebuild`.
  # ---------------------------------------------------------------------------

  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
  };

  gtk = {
    enable = true;

    iconTheme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };

    # Caelestia writes `adw-gtk3-dark` to dconf; keep the declared theme
    # identical so a rebuild and the runtime theme never disagree. adw-gtk3 is
    # the Adwaita-dark clone with libadwaita-matching colours.
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };

    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
      gtk-cursor-theme-name = "Bibata-Modern-Ice";
      gtk-cursor-theme-size = 24;
    };
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
  };

  # Qt: qtengine is Caelestia's own Qt platform theme; the CLI writes
  # ~/.config/qtengine/{config.json,caelestia.colors}, so Qt applications
  # (Dolphin, KDE tools) follow the wallpaper-derived palette and get Papirus
  # icons. qadwaitadecorations supplies matching client-side decorations.
  qt = {
    enable = true;
    platformTheme.name = "qtengine";
    style = {
      name = null;
      package = null;
    };
  };

  # Cursor only: Caelestia owns color-scheme / gtk-theme / icon-theme here.
  dconf.settings."org/gnome/desktop/interface" = {
    cursor-theme = "Bibata-Modern-Ice";
    cursor-size = 24;
  };

  home.packages = with pkgs; [
    adw-gtk3 # GTK theme Caelestia selects
    gnome-themes-extra # HighContrast + Adwaita fallbacks
    adwaita-icon-theme
    papirus-icon-theme
    bibata-cursors
    material-symbols
    qtengine # Qt platform theme written by caelestia-cli
    qadwaitadecorations # Qt client-side decorations
    qadwaitadecorations-qt6
  ];
}
