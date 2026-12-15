-- WezTerm config used inside the Hyprland session only (hyprland.lua points
-- WEZTERM_CONFIG_FILE here). It loads the normal ~/.wezterm.lua unchanged and adds one
-- override, so i3 keeps using ~/.wezterm.lua directly.
--
-- Why: the stable WezTerm (20240203) never shows a window as a native Wayland client on
-- current Hyprland. Through XWayland it works and looks exactly like it does under i3.
-- Once a newer WezTerm is installed, delete this file and the WEZTERM_CONFIG_FILE line
-- in hyprland.lua.
local wezterm = require 'wezterm'
local user_config = wezterm.home_dir .. '/.wezterm.lua'

local config = dofile(user_config)
wezterm.add_to_config_reload_watch_list(user_config) -- edits to ~/.wezterm.lua still live-reload

config.enable_wayland = false

return config
