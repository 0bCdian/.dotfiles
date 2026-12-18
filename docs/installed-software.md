# Installed software

Snapshot of what is installed on this machine (EndeavourOS / Arch, Hyprland +
omarchy-shell) so the setup can be recreated elsewhere. Generated 2026-10-10
from `pacman`, `~/.local/bin`, `omarchy plugin list` and shell history; versions
are intentionally not pinned except where noted.

Order to rebuild: base OS → pacman packages → AUR packages → curl/cargo/npm
tools → omarchy plugins → `stow` the dotfiles (see the repo README).

## 1. Official repo packages (explicitly installed)

```bash
sudo pacman -S --needed \
  act adobe-source-han-sans-{cn,jp,kr}-fonts alsa-firmware alsa-utils amd-ucode \
  android-tools arp-scan bat bitwarden blanket blueman bluez-utils bottom calibre \
  cantarell-fonts cups-pdf dconf-editor discord downgrade duf efibootmgr efitools \
  ethtool fastfetch ffmpegthumbnailer flatpak fnm foliate font-manager freerdp \
  fsarchiver ghostty gifski gimp github-cli glances gnome-calculator \
  gnome-disk-utility gnome-text-editor gnome-tweaks go gpu-screen-recorder gum \
  handbrake haveged hdparm hplip hwinfo hyprpolkitagent hyprsunset inetutils k9s \
  kdenlive kvantum lact lazygit libreoffice-fresh loupe lsd lsscsi lxappearance \
  maim man-pages mission-center most mtr ncdu neovide networkmanager-openvpn ntp \
  nushell nwg-displays nwg-look obs-studio obsidian okular opentofu ouch pamixer \
  pass pika-backup piper putty pv pyenv qalculate-gtk qbittorrent qmk rebuild-detector \
  rustup satty sddm speedtest-cli sqlc sqlitebrowser steam stow tectonic terraform \
  timeshift tldr traceroute ttf-opensans uwsm valgrind virtualbox wayland-utils \
  xdg-terminal-exec yazi zig
```

Also installed as explicit packages but tied to the base install / this
hardware, so only add them if they apply: `base`, `endeavouros-keyring`,
`endeavouros-mirrorlist`, `eos-*`, `kernel-install-for-dracut`, `os-prober`,
`sof-firmware`, `b43-fwcutter`, `xf86-video-amdgpu`, `xf86-video-ati`,
`jfsutils`, `mtools`, `sg3_utils`, `hwdetect`, `netctl`, `xl2tpd`,
`riscv64-elf-gcc`, `welcome`, `plasma-browser-integration`, `libgsf`,
`libwnck3`, `ex-vi-compat`, `nano-syntax-highlighting`, `shunit2`,
`foomatic-db-nonfree`, `system-config-printer`, `xorg-xhost`, `xorg-xinit`,
`xorg-xinput`, `xorg-xkill`, `strace`.

## 2. AUR packages (`yay -S`)

```bash
yay -S --needed \
  awww-bin bibata-cursor-theme btop-gpu-git cliamp debtap dnsglobe gomplate-bin \
  gradience gtk-engine-murrine hid_listen httpie-desktop-bin hyprprop-git kanata \
  lazydocker-bin localsend mpvpaper neofetch noisetorch opentabletdriver phonto \
  power-options-gtk quickshell-git reiserfsprogs sherlock-launcher-bin speedtest-rs \
  splix swaync-git tensaku ttfx upscayl-bin vicinae visual-studio-code-bin wal-qt \
  waypai waypaper-engine wayshot webkit2gtk yaru-icon-theme zen-browser-bin
```

`wal-qt` and `waypaper-engine` are my own packages (PKGBUILDs in
`waypaper_packages_aur`; the pacman copy lives in `/opt/waypaper-engine`).
There is also a dev install from `make install-ui` in `~/.local/opt/waypaper-engine`
with `~/.local/bin/waypaper-{engine,daemon}`, which shadows the packaged one on
`PATH`. The daemon runs as the user service
`~/.config/systemd/user/waypaper-daemon.service`.

## 3. Installed with curl / manual (live in `~/.local/bin` or `$HOME`)

Not tracked by pacman; reinstall with the original command.

| Tool | Where | Install |
|------|-------|---------|
| claude (Claude Code) | `~/.local/bin/claude` | `curl -fsSL https://claude.ai/install.sh \| bash` |
| cursor, cursor-agent (`agent`) | `~/.local/bin` | `curl https://cursor.com/install -fsS \| bash` |
| zed | `~/.local/bin/zed` → `~/.local/zed.app` | `curl https://zed.dev/install.sh \| sh` |
| herdr | `~/.local/bin/herdr` | `curl -fsSL https://herdr.dev/install.sh \| sh` |
| atuin | `~/.atuin/bin/atuin` | `curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh \| sh` (fish hook already in `config.fish`) |
| bun | `~/.bun/bin/bun` | `curl -fsSL https://bun.sh/install \| bash` |
| spicetify | `~/.spicetify` | `curl -fsSL https://raw.githubusercontent.com/spicetify/cli/main/install.sh \| sh` (Spotify: SpotX, `bash <(curl -sSL https://raw.githubusercontent.com/SpotX-CLI/SpotX-Linux/main/install.sh)`) |
| minikube | `/usr/local/bin` | `curl -LO https://github.com/kubernetes/minikube/releases/latest/download/minikube-linux-amd64 && sudo install minikube-linux-amd64 /usr/local/bin/minikube` |
| kubectl | `~/.local/bin` | binary from kubernetes.io release (no installer script) |
| tessl | `~/.local/bin/tessl` | `npm i -g @tessl/cli` |
| omasnap | `~/.local/bin/omasnap` | built from <https://github.com/omacom/omasnap> (see "Hyprland binding" in its README); required by `omarchy-capture-screenshot` |
| gowall | `~/.local/bin/gowall` | source in `~/dev/gowall` (<https://github.com/Achno/gowall>), built manually |
| biome | `~/.local/bin/biome` | release binary from <https://github.com/biomejs/biome> |
| tt | `~/.local/bin/tt` | release binary, origin not recorded |
| osu | `~/.local/bin/osu.AppImage` | AppImage from osu.ppy.sh |
| graphify, graphify-mcp | `~/.local/bin` → uv tool | `uv tool install graphifyy` |
| console-ninja | `~/.console-ninja` | installed by the VS Code extension |

Helper scripts in `~/.local/bin` that are mine, not installs: `finance-docker`,
`waypaper-debug-dp2`, `bashly`. A batch of Python entry points dated 2024-09
(`alembic`, `flake8`, `keystone-*`, `oslo*`, `pyside6-*`, ...) came from old
`pip --user` installs; recreate only if a project needs them.

Cruft I would not reinstall: `cursor_bin.zs-old` (268 MB backup).

## 4. Language tool managers

- **fnm** (pacman): Node versions installed 18.12, 20.9, 20.18, 22.13, 22.16, 23.2, 23.6, 24.15. Waypaper work needs Node 24 / pnpm 11 (see `waypaper-engine/.mise.toml`).
- **rustup** (pacman) + **cargo install**: `ast-outline`, `tauri-cli` (`cargo-tauri`), `kacau-wall` (`git clone https://codeberg.org/touto/kacau.git && cargo install --locked --path ./kacau-wall`).
- **go install** (`~/go/bin`): `gopls`, `goimports`, `staticcheck`, `swag`, `sqlc`.
- **uv tool**: `graphifyy`.
- **npm -g** (tried over time, not currently on PATH): `firebase-tools`, `vercel`, `@google/gemini-cli`, `@astrojs/language-server`, `@olrtg/emmet-language-server`, `pino-pretty`. Reinstall per need.
- **Broken right now:** `tms` (tmux-sessionizer, `cargo install tmux-sessionizer`) fails with `libgit2.so.1.8: cannot open shared object` after a libgit2 upgrade. Rebuild with `cargo install --force tmux-sessionizer`.
- **Flatpak** user apps: `org.gnome.Epiphany.Canary`, `org.gnome.Epiphany.Devel`.

## 5. omarchy-shell

The shell itself is a stowed copy of the omarchy dev tree (omacom/omarchy,
`4.0.0.alpha`) under `omarchy-shell/.local/share/omarchy-shell`, not a package.
It runs on Quickshell (`quickshell-git`) and expects `omasnap`, `hyprpicker`,
`slurp`, `grim`, `gpu-screen-recorder`, `inotifywait` (`inotify-tools`) and `mpv` on
`PATH`. `omasnap` must be recent enough to know `--notify` (2026-12 or later).

Plugins (`omarchy plugin list`, only non-default ones):

| Plugin | Source | Notes |
|--------|--------|-------|
| `io.github.sirjul1337.lock-explorer` | <https://github.com/SirJul1337/omarchy-lock-explorer> | real directory in `~/.config/omarchy/plugins/`; re-clone it there |
| `obsy.notification-center` | this repo, `omarchy-config/.config/omarchy/plugins/notification-center` | stowed |
| `obsy.waypaper` | this repo, `omarchy-config/.config/omarchy/plugins/waypaper` | stowed; needs `waypaper-daemon` ≥ 3.3.0 on `PATH` |

Disabled first-party plugins: `omarchy.background` (waypaper-engine owns the
wallpaper), `omarchy.active-window`, `omarchy.dropbox`, `omarchy.elsewhen`,
`omarchy.keyboard-layout`. Bar layout lives in `shell.json`.

Local patches on top of the stock shell (lost on a plain upstream update, all
in commits `eaa79e4` and `dd06755`):

- `~/.config/hypr/hyprland/rules.lua`: `no_anim` layer rule for `omarchy-menu` so the menu fade is not captured in screenshots.
- `shell.json`: `omarchy.indicators` has `alwaysShow: true` (keeps the stop-recording button from moving; upstream issue omacom/omarchy#9291).

## 6. Recreate on a new machine

1. Install EndeavourOS or Arch, then `yay` and the packages in sections 1–2.
2. `git clone git@github.com:0bCdian/.dotfiles.git ~ && cd ~/.dotfiles && stow <dir>` for each directory you want (see README).
3. Run the section 3 and 4 commands you need.
4. Re-clone the lock-explorer plugin into `~/.config/omarchy/plugins/`, build `omasnap`.
5. `systemctl --user enable --now waypaper-daemon` and restart the shell (`omarchy restart shell`).

To refresh this list: `pacman -Qentq` (official), `pacman -Qemq` (AUR),
`omarchy plugin list | grep -v first-party`, and `ls ~/.local/bin`.
