# Hướng dẫn sử dụng — ms01

Máy: Minisforum MS-01 (`ms01`, `192.168.73.74`), NixOS 26.11 + Hyprland 0.57 + Caelestia Shell.
Tài liệu này chỉ mô tả **những gì đã được khai báo trong repo** — không có phím nào ngoài danh sách này.

> **Trước khi dùng:** nếu chưa chạy `sudo nixos-rebuild switch --flake ~/nix-config#ms01`
> thì máy vẫn đang ở generation cũ (1080p60, vài service chưa có). Chạy một lần rồi
> logout/login lại.

---

## 1. Đăng nhập và phiên làm việc

| Bước | Việc xảy ra |
|---|---|
| Bật máy | systemd-boot → SDDM (theme SilentSDDM, nền lavender-dusk) |
| Nhập mật khẩu | gnome-keyring tự mở khoá theo mật khẩu đăng nhập |
| Chọn session | `Hyprland` (đã là mặc định) |
| Vào desktop | Hyprland → Caelestia shell (bar + notification + OSD), cliphist, fcitx5 tự start |

Nếu hỏng phiên đồ hoạ: `Ctrl+Alt+F2` → đăng nhập console → `sudo nixos-rebuild switch
--rollback` (hoặc chọn generation cũ trong menu systemd-boot, giữ `Space` lúc boot).

---

## 2. Phím tắt Hyprland

Nguồn duy nhất: `home/khiemnd/desktop/hyprland.nix` (khối `ms01.lua`). Kiểm tra lại bằng
`hyprctl binds` hoặc xem trực tiếp `~/.config/hypr/ms01.lua`.

### Ứng dụng và cửa sổ

| Phím | Tác dụng |
|---|---|
| `SUPER + Return` | Ghostty (terminal chính, mở thẳng vào herdr) |
| `SUPER + Shift + Return` | Kitty (terminal thường, fish trần—không qua herdr) |
| `SUPER + D` | Launcher của Caelestia |
| `SUPER + E` | Dolphin (file manager) |
| `SUPER + Q` | Đóng cửa sổ đang focus |
| `SUPER + V` | Bật/tắt cửa sổ nổi (float) |
| `SUPER + P` | Bật/tắt pseudo-tile |
| `SUPER + J` | Đổi hướng split (dwindle) |
| `SUPER + F` | Fullscreen |
| `SUPER + Shift + F` | Maximize (giữ khoảng trống) |
| `SUPER + G` | Gộp/bỏ gộp cửa sổ thành tab (group) |
| `SUPER + Tab` | Bật/tắt scratchpad (workspace đặc biệt `magic`) |
| `SUPER + Shift + Tab` | Đưa cửa sổ vào scratchpad |
| `SUPER + L` | Khoá màn hình |
| `SUPER + Esc` | Menu phiên (logout / reboot / shutdown) |

### Di chuyển

| Phím | Tác dụng |
|---|---|
| `SUPER + ←/→/↑/↓` | Đổi focus theo hướng |
| `SUPER + Shift + ←/→/↑/↓` | Di chuyển cửa sổ theo hướng |
| `SUPER + 1…6` | Chuyển workspace 1–6 |
| `SUPER + Shift + 1…6` | Mang cửa sổ sang workspace tương ứng |
| `SUPER + lăn chuột` | Workspace trước/sau |
| `SUPER + kéo chuột trái` | Di chuyển cửa sổ |
| `SUPER + kéo chuột phải` | Resize cửa sổ |

### Ảnh, quay phim, clipboard

| Phím | Tác dụng |
|---|---|
| `Print` | Chụp màn hình (Caelestia area picker → satty để annotate) |
| `SUPER + Print` | Chụp theo vùng chọn |
| `SUPER + Shift + R` | Quay màn hình (bắt đầu/dừng) |
| `SUPER + Shift + S` | Quay theo vùng |
| `SUPER + Shift + V` | Lịch sử clipboard (chọn bằng phím) |
| `SUPER + Period` | Bảng chọn emoji (fuzzel) |

Ảnh lưu vào `~/Pictures/Screenshots`, video vào `~/Videos/Recordings`.

### Phím cứng

`XF86Audio*` → âm lượng qua `wpctl` (OSD hiện trên bar), `XF86MonBrightness*` →
`brightnessctl`, `XF86AudioNext/Play/Pause/Prev` → `playerctl`.
Phím media không cần `SUPER`, và vẫn hoạt động khi màn hình khoá.

---

## 3. Caelestia Shell

Caelestia sở hữu: bar, launcher, notification, OSD, lock screen, wallpaper, clipboard UI,
screenshot UI, recorder. Không có dunst/waybar/hyprlock/hyprpaper chạy song song.

### Bằng phím

| Phím | Tác dụng |
|---|---|
| `SUPER + D` | Launcher (gõ tên app, tính toán, tìm file…) |
| `SUPER + Esc` | Menu phiên |
| `SUPER + L` | Khoá màn hình (mở khoá bằng mật khẩu) |

### Bằng CLI (dùng trong terminal)

```sh
caelestia shell drawers toggle launcher     # launcher
caelestia shell drawers toggle dashboard    # dashboard
caelestia shell drawers toggle session      # menu phiên
caelestia shell drawers toggle utilities    # utilities (toggle wifi/bt…)
caelestia shell drawers list                # liệt kê drawer có thể bật
caelestia shell nexus                       # cửa sổ cấu hình shell
caelestia shell lock lock                   # khoá màn hình
caelestia shell notifs                      # thông báo (xem/xoá)
caelestia shell -l                          # log của shell
caelestia shell -r                          # restart shell (sau khi sửa config)
```

### Đổi wallpaper và màu động

Đây là cơ chế theming: màu được suy ra từ ảnh nền rồi ghi vào GTK/Qt/btop/fuzzel.

```sh
caelestia wallpaper -f ~/Pictures/Wallpapers/xxx.png   # đổi nền + đổi màu theo nền
caelestia wallpaper -r ~/Pictures/Wallpapers           # random trong thư mục
caelestia wallpaper                                    # xem nền hiện tại
caelestia scheme list                                  # các bảng màu có sẵn
caelestia scheme set -n catppuccin -m dark             # đổi tay, không theo nền
caelestia scheme set -n dynamic                        # quay lại chế độ theo nền
caelestia scheme set -r                                # ngẫu nhiên
```

Lần login đầu tiên có một unit `caelestia-theme-init` tự set nền `lavender-dusk.png`
một lần duy nhất; sau đó lựa chọn của bạn được giữ nguyên (guard:
`~/.local/state/caelestia/wallpaper/path.txt`).

### Quay màn hình

```sh
caelestia record            # toàn màn hình
caelestia record -r         # chọn vùng
caelestia record -s         # kèm âm thanh (micro)
caelestia record -p         # pause/resume
caelestia clipboard         # mở lịch sử clipboard
caelestia clipboard -d      # xoá một mục khỏi lịch sử
```

Ghi hình dùng `gpu-screen-recorder` bản có setcap (module `programs.gpu-screen-recorder`),
nên không hỏi mật khẩu.

---

## 4. Terminal

### Ghostty (chính) — `SUPER + Return`

Ghostty chạy `ghostty-herdr`: attach vào server herdr; bấm `Ctrl + b q` để detach
thì rơi xuống fish bình thường (không đóng cửa sổ). Tab/split do herdr quản lý—Ghostty
không còn `Ctrl+Shift+T` / `Ctrl+Shift+Enter`.

| Phím | Tác dụng |
|---|---|
| `Ctrl + Shift + W` | Đóng cửa sổ Ghostty (agent trong herdr vẫn chạy) |
| `Ctrl + Shift + C / V` | Copy / paste |
| Chuột bôi đen | Copy ngay (copy-on-select) |

Kitty là terminal dự phòng, mở trực tiếp bằng `SUPER + Shift + Return` hoặc `kitty`
(fish trần, không qua herdr).

### Fish (shell mặc định)

Alias có sẵn (`alias` để xem hết):

| Lệnh | Thực chất là |
|---|---|
| `ls`, `ll`, `la`, `lt`, `lla` | `eza` (icon, git status, tree cho `lt`) |
| `cat` | `bat --style=plain` |
| `grep` → `rg`, `find` → `fd` | ripgrep / fd |
| `k`, `kg`, `kd`, `kl` | kubectl, get, describe, logs -f |
| `kx`, `kn` | kubectx / kubens |
| `tf`, `tg` | terraform / terragrunt |
| **`rebuild`** | `sudo nixos-rebuild switch --flake ~/nix-config#ms01` |
| **`rebuild-test`** | `sudo nixos-rebuild test --flake ~/nix-config#ms01` |
| **`update`** | `nix flake update` rồi switch |
| `history-search` | tìm trong history bằng rg |

Tiện ích:

| Phím / lệnh | Tác dụng |
|---|---|
| `Ctrl + R` | **atuin** — lịch sử thông minh, đồng bộ, fuzzy search |
| `Ctrl + T` | fzf chèn đường dẫn vào command line |
| `Alt + C` | fzf `cd` vào thư mục con |
| `z <từ khoá>` | zoxide nhảy tới thư mục hay dùng |
| `cdi` | `z` tương tác (chọn bằng fzf) |
| `direnv allow` | bật `.envrc` (nix-direnv tự dùng `flake.nix`/`shell.nix` của project) |
| `starship` | prompt; hiện git, k8s context, terraform workspace, ngôn ngữ |

### Herdr (multiplexer + agent workspace)

Ghostty mở thẳng vào đây. Prefix là `Ctrl + b` (nhấn, nhả, rồi bấm phím). Config do
Home Manager quản lý: `home/khiemnd/ai-agents/herdr.nix` → `~/.config/herdr/config.toml`.

| Phím | Tác dụng |
|---|---|
| `Ctrl + b ?` | Help overlay (toàn bộ binding) |
| `Ctrl + b c` | Tab mới |
| `Ctrl + b 1..9` / `Ctrl + b n` / `Ctrl + b p` | Chuyển tab |
| `Ctrl + b v` / `Ctrl + b -` | Split dọc / ngang |
| `Ctrl + b h/j/k/l` | Focus pane |
| `Ctrl + b z` / `Ctrl + b r` / `Ctrl + b x` | Zoom / resize mode / đóng pane |
| `Ctrl + b w` | Workspace picker |
| `Ctrl + b Shift + n` | Workspace mới |
| `Ctrl + b Shift + h/l` | Workspace trước/sau (thêm trong config) |
| `Ctrl + b Shift + d` | Đóng workspace |
| `Ctrl + b Shift + g` | Tạo git worktree mới |
| `Ctrl + b Shift + o` | Mở worktree (thêm trong config) |
| `Ctrl + b Alt + Shift + d` | Xoá worktree (thêm trong config) |
| `Ctrl + b Alt + 1..9` | Nhảy tới agent thứ N (thêm trong config) |
| `Ctrl + b o` | Nhảy tới agent đang chờ bạn |
| `Ctrl + b e` | Mở scrollback trong `$EDITOR` (helix) |
| `Ctrl + b b` | Ẩn/hiện sidebar |
| `Ctrl + b Ctrl + g` | lazygit popup (thêm trong config) |
| `Ctrl + b Alt + d` / `Ctrl + b Alt + y` | lazydocker popup / yazi pane (thêm trong config) |
| `Ctrl + b q` | Detach—agent vẫn chạy nền, gõ `herdr` để vào lại |

Lưu ý: đừng thêm binding `Alt + chữ` cho các chữ keyd đang map (`a c v x z s f g n o p r t w l q`).

Ngoài terminal: `herdr status`, `herdr agent list`, `herdr agent wait <id> --state blocked`,
`herdr worktree create <branch>`, `herdr config check`.

### Yazi (file manager terminal)

```sh
yazi     # hoặc 'y'
```

| Phím | Tác dụng |
|---|---|
| `h/j/k/l` | Di chuyển |
| `gg` / `G` | Lên đầu / xuống cuối |
| `Space` | Chọn file |
| `y` | Copy (yank) |
| `d` | Xoá vào trash |
| `a` | Tạo file/thư mục |
| `r` | Đổi tên |
| `/` | Tìm trong thư mục |
| `z` | Nhảy bằng zoxide |
| `g h` / `g c` | Về `~` / về `~/nix-config` (thêm trong config) |
| `q` | Thoát |

### Bộ CLI khác

`btop` (CPU/RAM/GPU), `duf` (dung lượng), `ncdu`, `tldr`, `bat`, `eza`, `lazygit`,
`lazydocker`, `jq`, `yq`, `gh`, `sops`, `nh`, `nom`.

---

## 5. Quy trình làm việc với NixOS

```sh
cd ~/nix-config
git status                      # xem đang sửa gì
nixos-rebuild build --flake .#ms01     # build thử, chưa đụng hệ thống
sudo nixos-rebuild test --flake .#ms01 # áp dụng tạm (reboot là mất)
sudo nixos-rebuild switch --flake .#ms01  # áp dụng vĩnh viễn
```

- `test` an toàn để thử desktop; `switch` mới ghi vào generation mặc định.
- Quay lui: `sudo nixos-rebuild switch --rollback`, hoặc chọn generation cũ ở systemd-boot.
- Home Manager nằm trong cùng closure — không có lệnh `home-manager` riêng.
- Khi sửa `.nix`: `nix fmt` (nixfmt) trước khi commit.
- Chi tiết update/rollback/recovery: `docs/OPERATIONS.md`.

### Hyprland khi đang chạy

```sh
hyprctl reload                                  # nạp lại config (~/.config/hypr/*.lua)
hyprctl monitors -j | jq '.[] | {name, width, height, refreshRate}'
hyprctl clients -j | jq -r '.[] | "\(.class) \(.title)"'
hyprctl binds                                   # toàn bộ phím tắt đang có hiệu lực
hyprctl configerrors                            # lỗi config (nếu có)
hyprctl dispatch ...                            # gọi dispatcher
hyprctl eval 'hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@144", position = "auto", scale = 1 })'
```

Lưu ý: Hyprland 0.57 **chỉ đọc Lua**, nên `hyprctl keyword monitor …` không còn tác dụng —
dùng `hyprctl eval` như trên.

---

## 6. Tiếng Việt (Fcitx5 + Bamboo)

| Phím | Tác dụng |
|---|---|
| `Ctrl + Space` | Bật/tắt bộ gõ (Telex) |
| `Super + Space` | (mặc định fcitx5, nếu có nhiều input method) |

- Cấu hình: `modules/desktop/input.nix` (group `Default` gồm `keyboard-us` + `bamboo`).
- Kiểm tra: `fcitx5-diagnose`; Giao diện: `fcitx5-configtool`.
- Trong GTK/Qt app, `Ctrl+Space` đã được fcitx5 bắt trước khi tới app.

---

## 7. Ứng dụng đồ hoạ

| App | Ghi chú |
|---|---|
| Google Chrome | `google-chrome-stable`; mật khẩu lưu trong gnome-keyring (Secret portal) |
| Slack | |
| VS Code | `code`; extension nix-ide/python/go/rust-analyzer/ruff/direnv đã cài sẵn |
| Dolphin | `SUPER + E`; Ark để mở file nén |
| Pavucontrol | `pavucontrol` — chọn thiết bị âm thanh, tự float |
| Blueman | `blueman-manager` — pair/browse thiết bị bluetooth, tự float |

File picker trong Chrome/Slack/VS Code do `xdg-desktop-portal` (gtk portal) cung cấp.

---

## 8. Xử lý sự cố nhanh

```sh
systemctl --failed                     # service hệ thống lỗi
systemctl --user --failed              # service người dùng lỗi (caelestia, cliphist, fcitx5)
journalctl --user -u caelestia -n 50   # log shell
caelestia shell -l                     # log shell qua CLI
journalctl -u display-manager -b       # lỗi SDDM
wpctl status                           # âm thanh
nmcli device status                    # mạng
vainfo                                 # tăng tốc phần cứng (VA-API)
```

| Triệu chứng | Kiểm tra |
|---|---|
| Không có bar | `systemctl --user status caelestia`; `caelestia shell -r` |
| Gõ tiếng Việt không được | `fcitx5-diagnose`, `Ctrl+Space`, `~/.config/fcitx5/profile` |
| Clipboard trống | `systemctl --user status cliphist`; `cliphist list \| head` |
| Màn hình về 60Hz | `hyprctl monitors -j`; xem mục 5c trong `docs/OPERATIONS.md` |
| Không mở được app | `journalctl --user -f` rồi chạy app từ terminal |
| Polkit không hiện hộp thoại | `systemctl --user status polkit-soteria` |

---

## 9. Bản đồ sở hữu (đừng cài trùng)

| Việc | Thành phần |
|---|---|
| Bar / launcher / OSD / notification | Caelestia shell |
| Lock screen, idle | Caelestia shell |
| Wallpaper + màu GTK/Qt | Caelestia CLI (`apply_colours`) |
| Clipboard history | `cliphist` (+ UI của Caelestia) |
| Login | SDDM + SilentSDDM |
| Bộ gõ | fcitx5 + Bamboo (`fcitx5-daemon.service`) |
| Bluetooth UI | blueman |
| Âm thanh | PipeWire + WirePlumber |
| Quay phim | `caelestia record` → gpu-screen-recorder |
| Polkit agent | soteria |
| SSH agent | gcr-ssh-agent |
