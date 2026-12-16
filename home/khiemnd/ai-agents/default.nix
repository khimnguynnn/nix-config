{
  config,
  pkgs,
  lib,
  ...
}:

{
  # AI coding agents. All three are packaged natively in nixpkgs and are
  # available both in graphical terminals and over SSH.
  home.packages = with pkgs; [
    claude-code
    opencode
    codex
    bun
  ];

  # Claude Code and friends expect ~/.claude, ~/.config/opencode etc. Those are
  # runtime state, not part of this repo. API keys are provided at runtime
  # (never committed); see docs/OPERATIONS.md.
  home.sessionVariables = {
    CLAUDE_CONFIG_DIR = "${config.home.homeDirectory}/.claude";
  };
}
