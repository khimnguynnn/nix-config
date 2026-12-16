{ ... }:

{
  imports = [
    ./fish.nix
    ./prompt.nix
    ./terminals.nix
    ./files.nix
    ./cli.nix
  ];

  home.packages = [ ];
}
