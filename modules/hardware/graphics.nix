{
  config,
  pkgs,
  lib,
  ...
}:

{
  # Intel Iris Xe (Alder Lake-P, i5-12600H). The kernel picks i915/xe itself;
  # we do not force a driver. Only add the VA-API stack.
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      libva-utils
    ];
  };

  # Groups that must exist for GPU access by the desktop user.
  users.groups.render = { };
  users.groups.video = { };
}
