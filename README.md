# nix-config — declarative workstation

NixOS 26.11 workstation for a Minisforum MS-01 (`ms01`), configured with Flakes +
Home Manager. System state and user environment come from this repository; nothing
is configured by hand on the machine.

## Layout

```
flake.nix              inputs (nixpkgs pinned by rev), nixosConfigurations.ms01
hosts/ms01/            host wiring + hardware-configuration.nix (installer output)
modules/system/        nix daemon, locale, base packages
modules/networking/    NetworkManager, firewall
modules/hardware/      Intel graphics, PipeWire, bluetooth
modules/security/      sshd, polkit/keyring, sops-nix
modules/services/      xdg portals, docker
modules/desktop/       hyprland session, SDDM + SilentSDDM, fonts, fcitx5, GUI apps
home/khiemnd/          Home Manager user tree (terminal, development, devops,
                       ai-agents, theming, desktop)
secrets/               sops-encrypted files only (never plaintext)
docs/USAGE.md           Hướng dẫn dùng hằng ngày: phím tắt, CLI, xử lý sự cố (tiếng Việt)
docs/OPERATIONS.md      Rebuild / update / rollback / recovery / secrets (English)
```

## Daily commands

```sh
# validate without activating
sudo nixos-rebuild build --flake ~/nix-config#ms01

# temporary activation (reverts on reboot)
sudo nixos-rebuild test --flake ~/nix-config#ms01

# make it the boot default
sudo nixos-rebuild switch --flake ~/nix-config#ms01

# update pinned inputs deliberately
cd ~/nix-config && nix flake update && git commit -am "chore: flake update"
```

## Design rules

- One owner per desktop responsibility: Caelestia owns bar/launcher/notifications/
  lock/wallpaper; nothing else may start a bar, notification daemon or lock screen.
- WiFi credentials, API keys and private keys never enter this repo or the store.
- `system.stateVersion` stays `26.11`.
- Every change is: edit → `build` → review diff → `test` → `switch` → commit.
