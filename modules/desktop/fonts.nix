{
  config,
  pkgs,
  lib,
  ...
}:

{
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
