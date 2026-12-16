{ config, pkgs, lib, ... }:

{
  # DevOps / SRE tooling. Versions are pinned by the flake lock, not by
  # "latest" upstream installers.
  home.packages = with pkgs; [
    # clouds
    awscli2
    azure-cli
    google-cloud-sdk

    # kubernetes
    kubectl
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
}
