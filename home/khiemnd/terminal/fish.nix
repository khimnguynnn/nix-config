{ config, pkgs, ... }:

{
  programs.fish = {
    enable = true;
    # Shell integrations (zoxide, atuin, direnv, fzf) are enabled declaratively
    # in cli.nix / development/direnv.nix - not repeated here.
    interactiveShellInit = ''
      set -g fish_greeting ""
      # TRYOUT: granted `assume` shell integration (remove when uninstalling granted).
      alias assume "source ${pkgs.granted}/share/assume.fish"
    '';

    shellAliases = {
      ls = "eza --icons --group-directories-first";
      ll = "eza -l --icons --group-directories-first --git";
      la = "eza -la --icons --group-directories-first --git";
      lt = "eza --tree --level=2 --icons";
      cat = "bat --style=plain";
      grep = "rg";
      find = "fd";
      k = "kubectl";
      kg = "kubectl get";
      kd = "kubectl describe";
      kl = "kubectl logs -f";
      kx = "kubectx";
      kn = "kubens";
      tf = "terraform";
      tg = "terragrunt";
      rebuild = "sudo nixos-rebuild switch --flake ~/nix-config#ms01";
      rebuild-test = "sudo nixos-rebuild test --flake ~/nix-config#ms01";
      update = "cd ~/nix-config && nix flake update && sudo nixos-rebuild switch --flake .#ms01";
      history-search = "history | rg";
    };

    # nixpkgs' vscode wrapper appends Electron Wayland/IME flags when
    # NIXOS_OZONE_WL is set (needed for fcitx5). VS Code's CLI does not know
    # them and prints a harmless "not in the list of known options" warning
    # for each, while still forwarding them to Electron. Drop only that noise.
    functions.code = ''
      command code $argv 2>| string match -rv "^Warning: '(ozone-platform-hint|enable-features|enable-wayland-ime|wayland-text-input-version)' is not in the list of known options, but still passed to Electron/Chromium\.\$" >&2
      return $pipestatus[1]
    '';
  };
}
