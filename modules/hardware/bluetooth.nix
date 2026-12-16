{
  config,
  pkgs,
  lib,
  ...
}:

{
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  # Bluetooth control UI. Caelestia's bar exposes network/audio, not bluetooth,
  # so blueman is the single owner of bluetooth management.
  services.blueman.enable = true;
}
