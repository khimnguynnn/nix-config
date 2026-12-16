# secrets/

Only sops-encrypted files belong here. Nothing in this directory may be
readable plaintext.

```sh
# create/edit an encrypted file (host age key is used automatically)
sops secrets/secrets.yaml

# inspect without writing plaintext to disk
sops -d secrets/secrets.yaml
```

Wire a secret to a service in `modules/security/sops.nix`:

```nix
sops.secrets."cloudflare/api-token" = {
  owner = "khiemnd";
  mode = "0400";
};
# consumed at runtime as /run/secrets/cloudflare/api-token
```

Rules:
- never commit plaintext, `.env`, private keys or kubeconfigs;
- rotate any secret that was ever committed (removing the line is not enough);
- runtime credentials for CLIs (`gh auth login`, `~/.aws`, `~/.claude`) stay in
  the user's own config, not in this repo.
