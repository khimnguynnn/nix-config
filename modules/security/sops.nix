{
  config,
  pkgs,
  lib,
  ...
}:

{
  # sops-nix is imported as a flake module in flake.nix.
  #
  # Only the key material wiring is declared here. No secrets are committed:
  # the encrypted file(s) live in secrets/ and are created with `sops` using the
  # host age key derived from the SSH host key. See docs/OPERATIONS.md.
  # Decryption key is the host age key derived from the SSH host ed25519 key
  # (see .sops.yaml). No separate keyFile: pointing sops.age.keyFile at a
  # non-existent /var/lib/sops-nix/key.txt made sops-install-secrets abort
  # before rendering any secret or template, so /run/secrets was never created.
  sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];

  # Nothing is declared in sops.secrets yet on purpose: an empty default file
  # would make activation fail. Add secrets together with their consumers.
  sops.validateSopsFiles = false;

  # Work Git identity. The work email lives encrypted in secrets/git.yaml and
  # never enters this (public) repo. sops decrypts it at activation and renders
  # a gitconfig snippet; git includes that file for repos under ~/namitech/
  # (see home/khiemnd/development/git.nix). Personal identity stays the default.
  sops.secrets.git_work_email = {
    sopsFile = ../../secrets/git.yaml;
    key = "work_email";
  };
  sops.templates."git-work.conf" = {
    owner = "khiemnd";
    content = ''
      [user]
          name = Khiem Nguyen Dinh
          email = ${config.sops.placeholder.git_work_email}
    '';
  };
}
