{
  config,
  pkgs,
  lib,
  ...
}:

{
  programs.fzf = {
    enable = true;
    enableFishIntegration = true;
    # Atuin owns Ctrl-R (shell history); fzf keeps Ctrl-T / Alt-C only.
    historyWidget.command = "";
    defaultOptions = [
      "--height=60%"
      "--layout=reverse"
      "--border=rounded"
      "--info=inline"
    ];
  };

  # nh: friendlier wrapper around nix/nixos-rebuild, plus `nh clean` to prune
  # old generations keeping the most recent ones. Automatic store GC is already
  # handled system-wide by nix.gc (modules/system/nix.nix), so nh's own cleanup
  # timer is intentionally left off - this is a manual convenience tool.
  programs.nh = {
    enable = true;
    flake = "/home/khiemnd/nix-config";
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
    options = [ "--cmd cd" ];
  };

  programs.atuin = {
    enable = true;
    enableFishIntegration = true;
    flags = [ "--disable-up-arrow" ];
    settings = {
      auto_sync = false;
      update_check = false;
      search_mode = "fuzzy";
      style = "compact";
      inline_height = 20;
      show_preview = true;
      filter_mode_shell_up_key_binding = "directory";
    };
  };

  home.packages = with pkgs; [
    helix # $EDITOR / $VISUAL
    ripgrep
    fd
    jq
    # yq (mikefarah yq-go) is installed in home/khiemnd/devops to avoid a
    # bin/yq collision with the python yq.
    btop
    nix-tree # inspect what is taking up space in the nix store
    tree
    unzip
    zip
    wget
    curl
    less
    which
    htop
    duf
    ncdu
    tldr
    gnupg
    openssl
    socat
    nmap
    iperf3
    mtr
    dig
    whois
    wireguard-tools
    pciutils
    usbutils
  ];
}
