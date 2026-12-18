{
  config,
  pkgs,
  lib,
  ...
}:

{
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
  };

  # docker CLI/plugins are installed per-user in home/khiemnd/devops.
  # No TCP socket is exposed - local unix socket only.
}
