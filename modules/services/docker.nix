{
  config,
  pkgs,
  lib,
  ...
}:

{
  virtualisation.docker = {
    enable = true;
    # Do not start dockerd at boot. It stays stopped until first use: any docker
    # command starts it on demand via docker.socket (or `sudo systemctl start
    # docker`). Note: `--restart=always` containers won't come back after a
    # reboot until docker is started again.
    enableOnBoot = false;
  };

  # docker CLI/plugins are installed per-user in home/khiemnd/devops.
  # No TCP socket is exposed - local unix socket only.
}
