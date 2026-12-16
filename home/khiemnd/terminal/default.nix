{ ... }:

{
  imports = [
    ./fish.nix
    ./prompt.nix
    ./terminals.nix
    ./multiplexer.nix
    ./files.nix
    ./cli.nix
  ];

  home.packages = [ ];
}
