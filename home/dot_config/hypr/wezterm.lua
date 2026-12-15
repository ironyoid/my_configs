local wezterm = require 'wezterm'
local user_config = wezterm.home_dir .. '/.wezterm.lua'

local config = dofile(user_config)
wezterm.add_to_config_reload_watch_list(user_config)

config.enable_wayland = false
config.window_background_opacity = 0.82

return config
