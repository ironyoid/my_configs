# i3 → Hyprland migration notes

Research session: 2026-10-31.

## Goal

Move from i3 + polybar (X11) to Hyprland, keeping the i3 keybindings and
window logic (tabs, stacking, `Super+S/W/E`), and replace polybar with
something nicer.

Current setup: `~/.config/i3/config`, `~/.config/polybar/config.ini`
(modules: i3 workspaces, xwindow, xkeyboard, cpu, wlan, vpn-int/vpn-ext via
`vpn_status.sh`, date). AMD Strix Halo GPU, two 4K monitors
(HDMI-A-0, DisplayPort-0).

## Findings

- **Hyprland 0.57.0** (2026-10-28) is in Arch `extra`. It is **Lua-only**:
  `.conf` configs no longer load. Config file: `~/.config/hypr/hyprland.lua`.
  Community converters exist (hyprlang2lua, hyprconf2lua), unofficial.
- **hy3** plugin (github.com/outfoxxed/hy3) gives i3-style tree tiling:
  splits, tabs, focus parent, and a Lua API under `hl.plugin.hy3`. Tag
  `hl0.57.0` matches Hyprland 0.57.0. The plugin must match the Hyprland
  version exactly. The AUR `hy3` package is stale (0.55), so don't use it.
- **Stacking** isn't in upstream hy3. Open PR #316 ("vertical tab (stack)
  layout", by ArijanJ, unreviewed since June 2026) adds it.
- `hy3.change_group("opposite")` already behaves like i3's
  `layout toggle split`: from a tab/stack group it returns to the previous
  split, otherwise it flips h/v (see `changeGroupToOppositeOn` in
  `src/Hy3Layout.cpp`).

### i3 → hy3 mapping

| i3 | hy3 (Lua) |
|---|---|
| `$mod+j/k/l/;` focus | `hy3.move_focus("l"/"d"/"u"/"r")` |
| `$mod+Shift+j/k/l/;` move | `hy3.move_window(...)` |
| `$mod+h` / `$mod+v` split | `hy3.make_group("h"/"v")` |
| `$mod+s` stacking | `hy3.change_group("stack")` (needs patch) |
| `$mod+w` tabbed | `hy3.change_group("tab")` |
| `$mod+e` toggle split | `hy3.change_group("opposite")` |
| `$mod+a` focus parent | `hy3.change_focus("raise")` |
| `$mod+z` focus tiling/floating | `hy3.toggle_focus_layer()` |
| `$mod+r` resize mode | Hyprland submap |

### X11 tools to replace

| Current | Wayland replacement |
|---|---|
| picom | built into Hyprland |
| betterlockscreen + xss-lock + `idle-suspend.sh` | hyprlock + hypridle |
| maim + xdotool | grim + slurp |
| xkb-switch | `hyprctl switchxkblayout` |
| xsetroot | hyprpaper / swww |
| rofi 2.0.0 | already Wayland-native |

### Bar options

- **Waybar** (extra, 0.15): closest to polybar (JSON + CSS); `vpn_status.sh`
  works as a custom module.
- **Quickshell shells** (quickshell 0.3.0 in extra): DankMaterialShell
  (`dms-shell-hyprland` in extra), Caelestia (Hyprland only), Noctalia.
  Use only the shell part and keep your own keybindings.

### Fallback

SwayFX (AUR, 0.6): i3 config works nearly as-is, including stacking, plus
blur, rounded corners and shadows. Less animation than Hyprland.

## Stacking patch: `hy3-stack-hl0.57.0.patch`

PR #316 rebased onto hy3 tag `hl0.57.0`. One conflict was resolved in
`src/TabGroup.cpp` `renderTabBar()`, against upstream commit 8922749 (tab
padding): upstream's `tab_entry_geometry()` path is kept for tabs and the
PR's branch is added for stacks.

- Compiles against the official Arch `hyprland-0.57.0-1` headers with 0
  warnings, same as unmodified hy3.
- Not runtime-tested yet.

Compile check, done rootless with nothing installed system-wide: download
the hyprland, aquamarine, hyprutils, hyprlang, hyprgraphics, hyprcursor,
hyprwire, lua, xcb-util-errors, re2, muparser, tomlplusplus, sdbus-cpp and
glslang `.pkg.tar.zst` files from an Arch mirror. Extract them into a
sysroot and rewrite `prefix=` in its `.pc` files. Then build with
`PKG_CONFIG_PATH=<sysroot>/usr/{lib,share}/pkgconfig` and
`-DCMAKE_CXX_FLAGS="-isystem <sysroot>/usr/include"`.

Each Hyprland update needs the patch re-applied on the matching hy3 tag.

```sh
git clone https://github.com/outfoxxed/hy3 && cd hy3
git checkout hl0.57.0
git apply ../hy3-stack-hl0.57.0.patch
```

## Next steps (not started)

1. Local PKGBUILD `hy3-stack`: hy3 `hl0.57.0` + patch, `depends=(hyprland=0.57.0)`
   so pacman blocks Hyprland upgrades until the plugin is rebuilt.
2. `~/.config/hypr/hyprland.lua` with all the i3 bindings above, plus
   hypridle/hyprlock and the screenshot binds.
3. Waybar config porting the polybar modules and colours (bg `#1b1d1e`,
   accent `#e6dc44`, JetBrainsMono Nerd Font).
4. Run Hyprland and test the stack layout.
5. Optionally, test and comment on PR #316 upstream (user's decision).
