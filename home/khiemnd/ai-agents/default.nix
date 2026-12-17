{
  config,
  pkgs,
  lib,
  ...
}:

{
  imports = [ ./herdr.nix ];

  # AI coding agents. All three are packaged natively in nixpkgs and are
  # available both in graphical terminals and over SSH.
  home.packages = with pkgs; [
    claude-code
    opencode
    codex
    antigravity-cli # Google Antigravity terminal agent (`agy`)
    bun
    # Herdr TUI: terminal agent multiplexer (herdr.dev). The GUI desktop app
    # (herdr-app) is not packaged in nixpkgs; this is the terminal version.
    herdr
  ];

  # Claude Code and friends expect ~/.claude, ~/.config/opencode etc. Those are
  # runtime state, not part of this repo. API keys are provided at runtime
  # (never committed); see docs/OPERATIONS.md.
  home.sessionVariables = {
    CLAUDE_CONFIG_DIR = "${config.home.homeDirectory}/.claude";
  };
}
