{ config, pkgs, ... }:

{
  programs.fish = {
    enable = true;
    # Shell integrations (zoxide, atuin, direnv, fzf) are enabled declaratively
    # in cli.nix / development/direnv.nix - not repeated here.
    interactiveShellInit = ''
      set -g fish_greeting ""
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
  };
}
