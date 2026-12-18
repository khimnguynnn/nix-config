{
  config,
  pkgs,
  lib,
  ...
}:

{
  # macOS-style stem darkening. FreeType ships with this off, which is why small
  # or light text looks thinner here than on macOS; macOS darkens glyph stems
  # during rasterization. This is not exposed through fontconfig — only via the
  # FREETYPE_PROPERTIES env var, read by every FreeType client (Chrome, GTK,
  # terminals). With hinting = "slight" below, even TrueType fonts (Inter,
  # JetBrains Mono) go through the autofitter, so its darkening applies too.
  environment.sessionVariables.FREETYPE_PROPERTIES =
    "cff:no-stem-darkening=0 autofitter:no-stem-darkening=0 type1:no-stem-darkening=0 t1cid:no-stem-darkening=0";

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      inter
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only
      material-symbols
      rubik
      noto-fonts
      noto-fonts-cjk-sans
      liberation_ttf
      font-awesome_5 # swappy's paint toolbar icons
    ];

    fontconfig = {
      enable = true;
      antialias = true;
      hinting = {
        enable = true;
        style = "slight";
      };
      subpixel = {
        rgba = "rgb";
      };
      defaultFonts = {
        sansSerif = [ "Inter" ];
        serif = [ "Noto Serif" ];
        monospace = [ "JetBrainsMono Nerd Font" ];
        emoji = [ "Noto Color Emoji" ];
      };
    };
  };
}
