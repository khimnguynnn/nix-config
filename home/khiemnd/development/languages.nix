{
  config,
  pkgs,
  lib,
  ...
}:

{
  home.packages = with pkgs; [
    # Node.js: for JS/TS tooling and MCP servers
    nodejs
    pnpm
    yarn
    typescript
    typescript-language-server

    # Python
    python3
    uv
    ruff
    basedpyright

    # Go
    go
    gopls
    gotools
    golangci-lint

    # Rust
    rustc
    cargo
    rust-analyzer
    clippy
    rustfmt

    # Nix tooling
    nixfmt
    nil
    nix-output-monitor
    nh

    # build/dev essentials
    gcc
    gnumake
    pkg-config
    gdb
  ];

  home.sessionVariables = {
    GOPATH = "${config.home.homeDirectory}/go";
    GOBIN = "${config.home.homeDirectory}/go/bin";
    PNPM_HOME = "${config.home.homeDirectory}/.local/share/pnpm";
  };

  home.sessionPath = [
    "${config.home.homeDirectory}/go/bin"
    "${config.home.homeDirectory}/.cargo/bin"
    "${config.home.homeDirectory}/.local/share/pnpm"
  ];
}
