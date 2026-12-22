{
  config,
  pkgs,
  lib,
  ...
}:

{
  imports = [ ./aws-sso.nix ];

  # DevOps / SRE tooling. Versions are pinned by the flake lock, not by
  # "latest" upstream installers.
  home.packages = with pkgs; [
    # clouds
    awscli2
    azure-cli
    # withExtraComponents: kubectl needs gke-gcloud-auth-plugin for GKE clusters.
    (google-cloud-sdk.withExtraComponents [ google-cloud-sdk.components.gke-gcloud-auth-plugin ])

    # kubernetes
    kubectl
    krew

    # TRYOUT: evaluate granted alongside aws-sso-cli (see aws-sso.nix).
    # Remove this line + the fish wiring in terminal/fish.nix when done.
    granted
    kubectx
    kubernetes-helm
    k9s
    argocd
    teleport

    # infrastructure as code
    terraform
    terragrunt
    tflint
    terraform-docs

    # containers
    docker-client
    docker-compose
    lazydocker

    # data stores (clients only)
    postgresql
    mongosh
    redis

    # misc platform tooling
    gh
    sops
    age
    ssh-to-age
    yq-go
  ];

  # kubectl discovers plugins by scanning PATH for `kubectl-<name>`; krew only
  # ships the `krew` binary, so provide the `kubectl-krew` alias explicitly.
  home.file.".local/bin/kubectl-krew".source = "${pkgs.krew}/bin/krew";

  # krew installs its plugins into ~/.krew/bin.
  home.sessionPath = [ "${config.home.homeDirectory}/.krew/bin" ];
}
