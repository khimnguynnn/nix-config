{
  config,
  pkgs,
  lib,
  ...
}:

{
  # Neovim + LazyVim. LazyVim is a Neovim config distribution managed at runtime
  # by lazy.nvim, so ~/.config/nvim is intentionally NOT managed by Home Manager
  # (it must stay writable for plugin install/update). Nix provides the editor
  # and tree-sitter; the other tools LazyVim expects are already declared
  # elsewhere: ripgrep/fd/unzip/wget/curl (cli.nix), lazygit (git.nix),
  # gcc/gnumake/nodejs (languages.nix), git (git.nix).
  home.packages = with pkgs; [
    neovim
    tree-sitter
  ];

  # One-time bootstrap: clone the LazyVim starter into ~/.config/nvim only if it
  # does not exist yet. The guard means your own edits and lazy.nvim's plugin
  # state are never overwritten on a later rebuild. Drop its .git so you can
  # track the config yourself if you want.
  home.activation.lazyvimBootstrap = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    nvimConfig="${config.home.homeDirectory}/.config/nvim"
    if [ ! -e "$nvimConfig" ]; then
      run ${pkgs.git}/bin/git clone --depth 1 https://github.com/LazyVim/starter "$nvimConfig"
      run rm -rf "$nvimConfig/.git"
    fi
  '';
}
