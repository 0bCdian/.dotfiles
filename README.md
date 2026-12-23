# My Linux Environment Dotfiles ⚙️🐧

Here's where I will store all of my relevant configurations for things like fish,
nvim, kitty, hyprland etc. To use this dotfiles follow the instructions:

1. Clone this repo into your `$HOME` directory:

```bash
git clone git@github.com:0bCdian/.dotfiles.git
```

2. Install [stow](https://www.gnu.org/software/stow/) if you haven't already:

```bash
  sudo pacman -S stow
```

Or

```bash
yay stow
```

> [!NOTE]
> Go to the gnu stow link for more information on how to install on distros.

3. CD into the downloaded .dotfiles directory:

```bash
cd .dotfiles
```

4. Stow what you want, for example:

```bash
# This copies the contents of the hypr directory in $HOME/.config/hypr
stow hypr
```

---

## Desktop shell — omarchy fork 🐚

The Hyprland desktop shell is a **pinned, patched copy of [omarchy](https://github.com/basecamp/omarchy) 4.0's Quickshell shell** (bar, launcher, notifications, lock, idle, OSD, clipboard, emoji, polkit agent, and the `omarchy-menu` command palette). It replaces the old end4/illogical-impulse (`ii`) shell. Wallpaper stays on my own **waypaper-engine**; theming is curated **gruvbox-material**; the session runs under **uwsm**.

Only my changes live here, in `omarchy.patch`. Get omarchy at the pinned commit and apply them:

```bash
git init ~/.local/share/omarchy-shell && cd ~/.local/share/omarchy-shell
git sparse-checkout set applications bin config default icons install shell themes
git fetch --depth 1 --filter=blob:none https://github.com/basecamp/omarchy b7e2b6069b5c3aba1d474ce1a6b86db57fb2612e
git checkout FETCH_HEAD && git apply ~/.dotfiles/omarchy.patch
```

After changing the shell in `~/.local/share/omarchy-shell`, save it:

```bash
git add -A && git diff --cached --binary > ~/.dotfiles/omarchy.patch
```

To update omarchy, save first, then use a newer commit above in a new folder with `git apply --3way`, and fix any conflicts.

### Packages this adds

| Package | Deploys to | Purpose |
|---|---|---|
| `omarchy-config` | `~/.config/omarchy` | `shell.json` bar layout, `gruvbox-material` theme, menu overrides |
| `uwsm` | `~/.config/uwsm` | session env: exports `OMARCHY_PATH` and prepends its `bin/` to `PATH` |
| `hypr` | `~/.config/hypr` | launches the shell under uwsm; launcher/menu/clipboard/emoji/restart binds |

`waybar` and `swaync` are retired (no longer stowed).

### Install order (fresh machine)

```bash
# 1. system deps (Arch): uwsm gpu-screen-recorder gum + AUR localsend, plus
#    hyprsunset hyprpicker hyprlock tensaku grim slurp wl-clipboard, nerd fonts.
# 2. get the shell (above), then stow the packages
stow uwsm omarchy-config hypr
# 3. shell theme (runtime state, not stowed):
ln -sfn ~/.config/omarchy/themes/gruvbox-material ~/.local/state/omarchy/current/theme
# 4. lock PAM (sudo): /etc/pam.d/omarchy-lock-password  (see the plan)
# 5. log in via the "hyprland-uwsm" session at the greeter
```

> The full step-by-step (system integration + cutover) lives in
> `docs/superpowers/plans/2026-07-19-omarchy-shell-fork.md`; the design rationale
> is in `docs/superpowers/specs/2026-07-19-omarchy-shell-fork-design.md`.

### Relationship to end4 / `ii`

These dotfiles used to run the end4/illogical-impulse (`ii`) Quickshell shell.
That is fully retired: the `ii` packages (`eww`, `waybar`, `swaync`, `rofi`) and
the `ROLLBACK` scaffolding that kept it revivable are gone, so there is no
in-repo path back to it. The last commit that still carried `ii` is tagged
`end4-final` if it is ever needed.

The shell is now maintained as an independent fork of omarchy's, tracking
upstream selectively rather than following it. See `docs/` for the re-vendor
procedure.

---

> [!IMPORTANT]
> Please before opening an issue, read how gnu stow works.
> Also please only install what you know how to use,
> I don't have the time to help debug other's configs.
