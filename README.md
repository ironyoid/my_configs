# my_configs

Arch Linux dotfiles, package lists, and deploy automation, managed with [chezmoi](https://www.chezmoi.io/).

The repo lives in `~/Projects/my_configs` and chezmoi reads it from there (`sourceDir` in `~/.config/chezmoi/chezmoi.toml`).

## Layout

- `home/` — chezmoi source dir. User-level configs (i3, polybar, picom, rofi, wezterm, VS Code, zsh, fonts, Hyprland, waybar, etc). Per-machine deltas via templates + `.chezmoiignore`.
- `hy3/` — the patched [hy3](https://github.com/outfoxxed/hy3) Hyprland plugin: `hy3-stacked.patch`, `build.sh`, and the working clone in `hy3/src` (ignored by git, recreated from the patch when missing).
- `packages/` — `pacman -Qqen`, `pacman -Qqem`, enabled systemd units, plus `hyprland.txt` for the Hyprland session. Re-capture with `scripts/capture-packages.sh`.
- `scripts/` — install/enable/capture helpers (run after the chezmoi bootstrap).
- `docs/` — manual-steps and verification for first-time deploys.
- `archive/` — earlier Hyprland configs and the migration research notes, kept for reference. Not deployed.

The `legacy/aug-2025` branch holds the pre-chezmoi state of this repo (raw config copies + AR0233 kernel patches), preserved for reference.

## Deploy

`chezmoi apply` is the deploy command: it writes every config from `home/` and, on machines with the Hyprland session, builds the hy3 plugin when the patch or the installed Hyprland version changed.

```bash
chezmoi diff     # what would change
chezmoi apply    # deploy
```

## Bootstrap on a new machine

Fresh Arch base, user with sudo, network up, `git`+`curl`+`base-devel` installed.

```bash
# 1. chezmoi: clone repo into ~/Projects/my_configs, prompt for chassis/wm/gpu/microcode/ru_layout/hyprland, apply.
sh -c "$(curl -fsLS get.chezmoi.io)" -- init --source ~/Projects/my_configs --apply ironyoid/my_configs

# 2. yay (AUR helper, one-time)
git clone https://aur.archlinux.org/yay.git /tmp/yay && (cd /tmp/yay && makepkg -si)

# 3. Packages (pacman + AUR, GPU + microcode + Hyprland based on chezmoi data)
~/Projects/my_configs/scripts/install-packages.sh

# 4. Hyprland machines only: build the hy3 plugin now that Hyprland is installed
chezmoi apply

# 5. Services
~/Projects/my_configs/scripts/enable-services.sh

# 6. Manual steps (SSH key, pacman.conf tweaks, lock-screen cache, etc.)
$EDITOR ~/Projects/my_configs/docs/manual-steps.md

# 7. Verify
$EDITOR ~/Projects/my_configs/docs/verification.md
```

## Per-machine variables

Set on `chezmoi init` (prompts) or by editing `~/.config/chezmoi/chezmoi.toml`:

| Variable    | Laptop      | EVO-X2 desktop |
|-------------|-------------|----------------|
| `chassis`   | `laptop`    | `desktop`      |
| `wm`        | `i3`        | `i3` (sway later) |
| `gpu`       | `nvidia`    | `amd`          |
| `microcode` | `intel`     | `amd`          |
| `ru_layout` | `true`      | `false`        |
| `hyprland`  | `false`     | `true`         |

## Hyprland session

Enabled by `hyprland = true`. It is a second SDDM session next to i3; the i3 files stay as they are.

- Config: `home/dot_config/hypr/` (`hyprland.lua`, hyprlock, hypridle, hyprpaper, rofi themes, `scripts/`, the Firefox scale wrapper in `bin/` and `share/`), `home/dot_config/waybar/`, and the two images in use in `home/Pictures/wallpapers/`.
- Four files are templates because they hold the home path: `hyprpaper.conf`, `hyprlock.conf`, `networkmanager-dmenu.ini`, `firefox.desktop`. `chezmoi re-add` skips templates, so edit those in the repo.
- Built plugins land in `~/.config/hypr/plugins/` and are not managed: they belong to one machine and one Hyprland version.

### hy3 plugin

```bash
~/.config/hypr/scripts/build-hy3.sh           # same as ~/Projects/my_configs/hy3/build.sh
~/.config/hypr/scripts/build-hy3.sh --force   # rebuild even when nothing changed
```

The script finds the hy3 commit that upstream pins for the installed Hyprland, moves `hy3/src` to it with the patch on top, builds, and installs `~/.config/hypr/plugins/hy3-<hyprland version>-<timestamp>.so`. It does nothing when the installed plugin already matches the patch, the pin and the Hyprland build.

- Edit the plugin in `hy3/src`, then run the script: after a successful build it rewrites `hy3-stacked.patch` from the working tree, so the patch in git is always what was built.
- When `hy3-stacked.patch` changes and `hy3/src` did not (a `git pull`), the script applies the new patch and keeps the old tree in `git stash`.
- After a Hyprland upgrade run `chezmoi apply` (or the script) before the next login. Without a matching plugin the session falls back to plain tiling and shows a notification.

## Ongoing sync

```bash
# After editing live configs locally:
chezmoi re-add && chezmoi diff
chezmoi cd && git add -A && git commit -m "sync" && git push

# To pull updates on the other machine:
chezmoi update    # = git pull + chezmoi apply
```

A useful shell alias:

```bash
alias dotsync='chezmoi re-add && chezmoi diff && (chezmoi cd && git add -A && git commit -m "sync: $(date +%F)" && git push)'
alias dotpull='chezmoi update'
```
