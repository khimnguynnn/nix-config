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

    # LSP servers for the LazyVim extras, installed via Nix instead of Mason
    # (Mason's prebuilt binaries often do not run on NixOS). mason.nvim is
    # disabled in ~/.config/nvim/lua/plugins/nix.lua, so LazyVim sets these up
    # directly from PATH. gopls/basedpyright/ruff/nil/typescript-language-server
    # already come from languages.nix.
    yaml-language-server # yamlls — Kubernetes/Helm manifests (+ schemastore)
    helm-ls # helm_ls — Helm chart templates
    terraform-ls # terraformls
    dockerfile-language-server-nodejs # dockerls (docker-langserver)
    bash-language-server # bashls
    taplo # TOML
    marksman # Markdown
    vscode-langservers-extracted # jsonls / html / css / eslint
    regal # Rego / Open Policy Agent language server

    # Formatters & linters used by LazyVim (conform.nvim / nvim-lint)
    stylua # Lua
    shfmt # shell
    gofumpt # Go (stricter gofmt)
    hadolint # Dockerfile lint
    yamllint # YAML lint
    prettierd # yaml/json/markdown formatting

    delve # Go debugger (nvim-dap-go), since mason-nvim-dap is disabled
  ];

  # Individual plugin-spec files can still be managed declaratively: HM links
  # just this file, the rest of ~/.config/nvim stays writable for lazy.nvim.
  xdg.configFile."nvim/lua/plugins/yaml-highlight.lua".source = ./nvim/yaml-highlight.lua;

  # One-time bootstrap: clone the LazyVim starter into ~/.config/nvim only if it
  # does not exist yet. The guard means your own edits and lazy.nvim's plugin
  # state are never overwritten on a later rebuild. Drop its .git so you can
  # track the config yourself if you want.
  # Must run before linkGeneration: the managed plugin file above would
  # otherwise create ~/.config/nvim first and the clone would be skipped.
  home.activation.lazyvimBootstrap = lib.hm.dag.entryBetween [ "linkGeneration" ] [ "writeBoundary" ] ''
    nvimConfig="${config.home.homeDirectory}/.config/nvim"
    if [ ! -e "$nvimConfig" ]; then
      run ${pkgs.git}/bin/git clone --depth 1 https://github.com/LazyVim/starter "$nvimConfig"
      run rm -rf "$nvimConfig/.git"
    fi
  '';
}
