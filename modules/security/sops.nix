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
  sops.age = {
    keyFile = "/var/lib/sops-nix/key.txt";
    sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
  };

  # Nothing is declared in sops.secrets yet on purpose: an empty default file
  # would make activation fail. Add secrets together with their consumers.
  sops.validateSopsFiles = false;
}
