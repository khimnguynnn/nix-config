# Operations runbook — ms01

Host: Minisforum MS-01 (`ms01`, `192.168.73.74`), NixOS 26.11, flake-based.
Everything below is executed on the machine (or over SSH) from `~/nix-config`.

## 1. Change workflow (mandatory order)

```sh
cd ~/nix-config

# 1. review what you are about to change
git diff

# 2. evaluate: fails on bad option names, type errors, assertions
nix flake check --no-build            # optional, slower
nixos-rebuild build --flake .#ms01    # must succeed

# 3. activate for the current boot only (reverts on reboot)
sudo nixos-rebuild test --flake .#ms01

# 4. verify, then make it permanent
sudo nixos-rebuild switch --flake .#ms01

# 5. commit only after a successful switch + verification
git add -A && git commit -m "feat(desktop): ..."
```

Never `git commit` before `switch` succeeded — the repo is the source of truth and a
broken commit is worse than an uncommitted local edit.

## 2. Updating

`nixpkgs` is pinned to an explicit revision in `flake.nix`
(`github:nixos/nixpkgs/58ac2f0e900f…`), and every other input is pinned in `flake.lock`.
This is deliberate: the host's kernel, GPU and audio stack are known-good at that
revision, so upgrades are explicit decisions rather than surprises.

Because the revision is in the URL, `nix flake update nixpkgs` is a **no-op** — update
it by moving the pin:

```sh
cd ~/nix-config
# 1. pick a revision from the 26.11 channel of the same release line
nix eval --raw github:nixos/nixpkgs/nixos-26.11#lib.trivial.version   # inspect current head
# 2. edit flake.nix: nixpkgs.url = "github:nixos/nixpkgs/<new-rev>";
# 3. re-lock and build (never switch blind)
nix flake lock --update-input nixpkgs
nixos-rebuild build --flake .#ms01
# 4. activate + verify (a kernel bump can affect GPU/audio), then commit
sudo nixos-rebuild switch --flake .#ms01
git commit -am "chore(flake): bump nixpkgs to <rev>"

# upstream inputs that do follow branches via the lock (home-manager, caelestia,
# SilentSDDM, sops-nix) are updated with:
nix flake update
```

Home Manager follows the same activation: `home-manager.users.khiemnd` is built into the
system closure, so `nixos-rebuild` activates both. There is no separate `home-manager switch`.

## 3. Rollback

```sh
# list generations
sudo nixos-rebuild list-generations          # or: nixos-rebuild --list-generations
sudo nix-env --profile /nix/var/nix/profiles/system --list-generations

# roll the system back one generation (no reboot needed to pick the old closure next boot)
sudo nix-env --profile /nix/var/nix/profiles/system --switch-generation <N>
sudo /nix/var/nix/profiles/system/bin/switch-to-configuration switch

# or simply boot the previous generation from the systemd-boot menu
```

Home Manager generations are inside the same closure; rolling the system back rolls the
user environment back too.

If a change breaks the session but SSH still works, roll back over SSH. If SSH is broken,
use the physical console/`systemd-boot` menu (previous generation is always listed).

## 4. Recovery (worst case)

1. Boot the previous NixOS generation from the systemd-boot menu (hold `Space` at boot).
2. If the bootloader itself is damaged: boot the NixOS installer USB, mount
   `/dev/nvme0n1p2` on `/mnt` and `/dev/nvme0n1p1` on `/mnt/boot`, then
   `nixos-enter --root /mnt` and run `nixos-rebuild switch --flake /home/khiemnd/nix-config#ms01`.
3. The original installer configuration is preserved in git history (`git log` →
   first commit contains the unmodified `/etc/nixos` files).

Nothing in this repo repartitions, formats or wipes disks. `/etc/nixos` is left untouched
as the fallback configuration.

## 5. Secrets (sops-nix)

Secret material never enters git or the store in plaintext.

```sh
# host age recipient (derived from the SSH host key, public info)
ssh-to-age < /etc/ssh/ssh_host_ed25519_key.pub

# edit/create an encrypted file (requires the age key on this host)
sops secrets/secrets.yaml

# a secret consumed by a service
sops.secrets."example/token" = {
  owner = "khiemnd";
  mode = "0400";
};
```

Decryption keys: `sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ]` and an optional
`/var/lib/sops-nix/key.txt`. `.sops.yaml` in the repo records the recipients — currently the
host key only, which means secrets can only be created on this machine and are lost if the
host is reinstalled. Add your own age key (`age-keygen -o ~/age.key`, then add the public
recipient to `.sops.yaml` and `sops updatekeys`) before storing anything you cannot recreate.

Runtime credentials for CLI tools (AWS, GitHub, Claude Code, OpenCode, `gh`) are **not**
managed here: they live in the user's own config/keyring (e.g. `~/.aws`, `gh auth login`,
`~/.claude`). Never commit them.

## 5b. Privilege boundaries

- `wheel` **keeps** password sudo. Passwordless sudo is deliberately *not*
  configured anywhere in this repo.
- `khiemnd` is in the `docker` group, which is practically root-equivalent on the
  host (container escape / host mounts). Accepted for a single-user dev box; drop
  the group if that is not acceptable and use rootless docker instead.
- `nix.settings.trusted-users = [ "root" ]` only. A trusted user may pass
  `--option post-build-hook …`, which the daemon executes as root — i.e. passwordless
  root — so `@wheel` is deliberately **not** trusted.
- Docker publishes container ports through its own iptables chain, which bypasses
  `nixos-fw`: a `docker run -p 5432:5432 …` is reachable from the LAN even though the
  firewall only allows 22. Publish to loopback explicitly when that matters
  (`-p 127.0.0.1:5432:5432`).
- sshd is key-only (`PasswordAuthentication = false`), root login disabled,
  and only port 22 is exposed.

## 5c. Display / refresh rate

Monitor rules live in `home/khiemnd/desktop/hyprland.nix` (`extraLuaFiles."ms01"`):

```lua
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@144", position = "auto", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })  -- fallback
```

The panel advertises 143.98 Hz, but its EDID *preferred* mode is 60 Hz, so the rate has
to be requested explicitly. Test a change without rebuilding, then make it permanent:

```sh
export XDG_RUNTIME_DIR=/run/user/1000
export HYPRLAND_INSTANCE_SIGNATURE=$(ls /run/user/1000/hypr | head -1)

hyprctl monitors -j | jq -r '.[] | "\(.name) \(.width)x\(.height)@\(.refreshRate)"'
hyprctl monitors -j | jq '.[] | .availableModes'

# Hyprland 0.57 is Lua-only: `hyprctl keyword monitor …` no longer exists.
hyprctl eval 'hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@144", position = "auto", scale = 1 })'
```

Then edit `ms01.lua` as above, `nixos-rebuild build`, and `switch` to persist it.

Adaptive sync: `misc.vrr = 1` enables VRR for fullscreen/game windows only (avoids
desktop flicker). Use `2` for fullscreen video too, `3` for always.

## 6. Verification checklist after any switch

```sh
systemctl --failed                        # must be empty
systemctl is-active sshd NetworkManager    # active
nmcli device status                        # wlan0 connected
ip -brief addr                             # expected address present
ss -tulpn | grep LISTEN                    # only 22 + expected local services
nix flake metadata --json | jq -r '.locks.root.inputs.nixpkgs.locked.rev'
git -C ~/nix-config status --short         # clean
```

Graphical checks (require a physical session, cannot be verified over SSH):
log into SDDM → Hyprland starts → Caelestia bar visible → launcher, notifications,
lock, clipboard, screenshots, audio OSD, and Fcitx5/Bamboo Vietnamese input work.

## 7. Known ownership map (do not duplicate)

| Responsibility          | Owner                                   |
|-------------------------|-----------------------------------------|
| Bar / launcher / OSD    | Caelestia shell (`caelestia.service`)    |
| Notifications           | Caelestia shell                          |
| Lock screen / idle      | Caelestia shell (`Lock`, `IdleMonitors`) |
| Wallpaper + theming     | Caelestia CLI (`caelestia wallpaper/scheme`) |
| Clipboard history       | `cliphist` service + Caelestia UI        |
| Login manager           | SDDM + SilentSDDM theme                  |
| Input method            | fcitx5 + Bamboo                          |
| Bluetooth UI            | blueman                                  |
| Audio                   | PipeWire + WirePlumber                   |
| Screen recording        | `caelestia record` (gpu-screen-recorder, `programs.gpu-screen-recorder`) |
| Screenshots             | grim + slurp + satty (`caelestia screenshot`) |
| Polkit agent            | `security.soteria`                       |
| SSH agent               | `gcr-ssh-agent` (from gnome-keyring)     |
| GPG agent               | `gpg-agent` (signing only, no SSH)       |
| GTK/Qt colour theme     | Caelestia (`apply_colours`) — nothing else writes gtk.css / qtengine config |
| Qt platform theme       | `qtengine`                               |
| Cursor / icon theme     | `home.pointerCursor` + `gtk.iconTheme`    |
| Terminal multiplexer    | herdr TUI (`herdr` via `ghostty-herdr`, `home/khiemnd/ai-agents/herdr.nix`); Kitty is the raw shell |
