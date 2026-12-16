{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs.vscode = {
    enable = true;
    package = pkgs.vscode;
    profiles.default = {
      extensions = with pkgs.vscode-extensions; [
        jnoortheen.nix-ide
        ms-python.python
        golang.go
        rust-lang.rust-analyzer
        charliermarsh.ruff
        mkhl.direnv
      ];
      # NOTE: settings.json is intentionally NOT managed here.
      # Managing userSettings would symlink ~/.config/Code/User/settings.json
      # into the read-only Nix store, which makes VS Code (and VS Code Settings
      # Sync via GitHub) fail to write it with EROFS. Leaving it unmanaged lets
      # VS Code own a normal, writable settings.json that Settings Sync can
      # merge/replace. Extensions stay declarative; mutableExtensionsDir
      # defaults to true, so Settings Sync can still install extra extensions.
    };
  };
}
