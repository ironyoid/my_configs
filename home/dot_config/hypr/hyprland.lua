local mod      = "SUPER"
local home     = os.getenv("HOME")
local hypr     = home .. "/.config/hypr"
local scripts  = hypr .. "/scripts"
local terminal = "wezterm"
local launcher = "rofi -show combi -modes combi -combi-modes drun,run -theme " .. hypr .. "/rofi.rasi"


hl.monitor({ output = "HDMI-A-1", mode = "3840x2160@60", position = "0x0",    scale = 1.25 })
hl.monitor({ output = "DP-1",     mode = "3840x2160@60", position = "3072x0", scale = 1.25 })
hl.monitor({ output = "",         mode = "preferred",    position = "auto",   scale = 1 })

hl.config({ xwayland = { force_zero_scaling = true } })


hl.env("XCURSOR_THEME", "Adwaita")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "xdgdesktopportal")
hl.env("WEZTERM_CONFIG_FILE", hypr .. "/wezterm.lua")

local function prepend(list, dir)
    if (":" .. list .. ":"):find(":" .. dir .. ":", 1, true) then return list end
    return dir .. ":" .. list
end

hl.env("XDG_DATA_DIRS", prepend(os.getenv("XDG_DATA_DIRS") or "/usr/local/share:/usr/share", hypr .. "/share"))
hl.env("PATH", prepend(os.getenv("PATH") or "/usr/local/bin:/usr/bin", hypr .. "/bin"))


local function newest(pattern)
    local pipe = io.popen("ls -t " .. pattern .. " 2>/dev/null")
    if not pipe then return nil end
    local path = pipe:read("*l")
    pipe:close()
    return path
end

local hy3_file = newest(hypr .. "/plugins/hy3-" .. hl.version() .. "-*.so")
if hy3_file then hl.plugin.load(hy3_file) end
local hy3 = hl.plugin.hy3


hl.on("hyprland.start", function()
    hl.exec_cmd("xrdb -merge ~/.Xresources")
    hl.exec_cmd("xsettingsd")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme prefer-dark; "
        .. "gsettings set org.gnome.desktop.interface gtk-theme Adwaita-dark")
    hl.exec_cmd("/usr/lib/hyprpolkitagent/hyprpolkitagent")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("waybar")
end)


local accent        = "rgba(8c9db3cc)"
local accent_resize = "rgba(c8a26aee)"
local inactive      = "rgba(2a2f38aa)"

hl.config({
    general = {
        gaps_in  = 2,
        gaps_out = 4,
        border_size = 2,
        col = {
            active_border   = accent,
            inactive_border = inactive,
        },
        resize_on_border = true,
        layout = hy3 and "hy3" or "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,
        shadow = { enabled = true, range = 20, render_power = 3, color = 0x99000000 },
        blur   = { enabled = true, size = 6, passes = 3, vibrancy = 0.1696, popups = true },
    },

    animations = { enabled = true },

    dwindle = {
        preserve_split = true,
        force_split    = 2,
    },

    misc = {
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        background_color         = "rgb(0f1115)",
        key_press_enables_dpms   = true,
        mouse_move_enables_dpms  = true,
    },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 3.2,  bezier = "easeOutQuint", style = "slidefade 20%" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })


hl.config({
    input = {
        kb_layout  = "us,ru",
        kb_options = "grp:win_space_toggle",
        repeat_rate  = 25,
        repeat_delay = 660,
        follow_mouse = 1,
    },
})


if hy3 then
    local tab          = "rgba(181b21cc)"
    local tab_selected = "rgba(262b34dd)"
    local tab_active   = "rgba(3a4250ee)"
    local tab_urgent   = "rgba(c2666bcc)"
    local text         = "rgb(7d8793)"
    local text_bright  = "rgb(e2e6eb)"

    hl.config({
        plugin = {
            hy3 = {
                group_inset      = 0,
                tab_first_window = false,
                autotile         = { enable = false },
                tabs = {
                    height       = 26,
                    padding      = 2,
                    radius       = 10,
                    border_width = 0,
                    render_text  = true,
                    text_center  = true,
                    text_font    = "JetBrainsMono Nerd Font",
                    text_height  = 11,
                    text_padding = 10,
                    blur         = true,
                    colors = {
                        active                    = tab_active,
                        active_border             = tab_active,
                        active_text               = text_bright,
                        active_alt_monitor        = tab_selected,
                        active_alt_monitor_border = tab_selected,
                        active_alt_monitor_text   = text_bright,
                        focused                   = tab_selected,
                        focused_border            = tab_selected,
                        focused_text              = "rgb(aab2bc)",
                        inactive                  = tab,
                        inactive_border           = tab,
                        inactive_text             = text,
                        urgent                    = tab_urgent,
                        urgent_border             = tab_urgent,
                        urgent_text               = text_bright,
                        locked                    = tab,
                        locked_border             = tab,
                        locked_text               = text,
                    },
                },
            },
        },
    })
else
    hl.timer(function()
        hl.notification.create({
            text    = "hy3 plugin is not loaded: plain tiling, no tabs. Run ~/.config/hypr/scripts/build-hy3.sh.",
            timeout = 15000,
            color   = "rgb(c2666b)",
        })
    end, { timeout = 5000, type = "oneshot" })
end


local exec = hl.dsp.exec_cmd

hl.bind("XF86AudioRaiseVolume", exec("pactl set-sink-volume @DEFAULT_SINK@ +10%"),      { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", exec("pactl set-sink-volume @DEFAULT_SINK@ -10%"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        exec("pactl set-sink-mute @DEFAULT_SINK@ toggle"),      { locked = true })
hl.bind("XF86AudioMicMute",     exec("pactl set-source-mute @DEFAULT_SOURCE@ toggle"),  { locked = true })

hl.bind(mod .. " + CTRL + L", exec("hyprctl switchxkblayout all 0; pidof hyprlock || hyprlock"))

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind(mod .. " + D",         exec(launcher))
hl.bind(mod .. " + Return",    exec(terminal))
hl.bind(mod .. " + SHIFT + B", exec(terminal .. " start -- bluetui"))
hl.bind(mod .. " + SHIFT + N", exec(terminal .. " start -- nmtui"))

hl.bind(mod .. " + Print",         exec(scripts .. "/screenshot.sh region"))
hl.bind(mod .. " + SHIFT + Print", exec(scripts .. "/screenshot.sh window"))
hl.bind("Print",                   exec(scripts .. "/screenshot.sh full"))

local step = { l = -1, u = -1, r = 1, d = 1 }

local function move(dir)
    local tiled = hy3 and hy3.move_window(dir, { once = true }) or hl.dsp.window.move({ direction = dir })
    return function()
        local w = hl.get_active_window()
        if w and w.floating then
            local horizontal = dir == "l" or dir == "r"
            hl.dispatch(hl.dsp.window.move({
                x = horizontal and 10 * step[dir] or 0,
                y = horizontal and 0 or 10 * step[dir],
                relative = true,
            }))
        elseif hy3 then
            tiled()
        else
            hl.dispatch(tiled)
        end
    end
end

local directions = {
    { "J", "l" }, { "K", "d" }, { "L", "u" }, { "semicolon", "r" },
    { "left", "l" }, { "down", "d" }, { "up", "u" }, { "right", "r" },
}
for _, d in ipairs(directions) do
    hl.bind(mod .. " + " .. d[1],         hy3 and hy3.move_focus(d[2]) or hl.dsp.focus({ direction = d[2] }))
    hl.bind(mod .. " + SHIFT + " .. d[1], move(d[2]))
end

hl.bind(mod .. " + F",         hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + SHIFT + Z", hl.dsp.window.float({ action = "toggle" }))

if hy3 then
    hl.bind(mod .. " + SHIFT + Q", hy3.kill_active())

    hl.bind(mod .. " + H", hy3.make_group("h"))
    hl.bind(mod .. " + V", hy3.make_group("v"))

    hl.bind(mod .. " + S", hy3.change_group("stacked"))
    hl.bind(mod .. " + W", hy3.change_group("tab"))
    hl.bind(mod .. " + E", hy3.change_group("opposite"))

    hl.bind(mod .. " + A", hy3.change_focus("raise"))
    hl.bind(mod .. " + Z", hy3.toggle_focus_layer())
else
    hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.close())
    hl.bind(mod .. " + E",         hl.dsp.layout("togglesplit"))
end

for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key,
        hy3 and hy3.move_to_workspace(tostring(i)) or hl.dsp.window.move({ workspace = i, follow = false }))
end

hl.bind(mod .. " + SHIFT + C", exec("hyprctl reload"))
hl.bind(mod .. " + SHIFT + R", exec("hyprctl reload; pkill -SIGUSR2 waybar"))
hl.bind(mod .. " + SHIFT + E", exec(scripts .. "/exit.sh"))

hl.bind(mod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    local function resize(key, x, y)
        hl.bind(key, hl.dsp.window.resize({ x = x, y = y, relative = true }), { repeating = true })
    end
    resize("J",         -300, 0)
    resize("K",         0,    170)
    resize("L",         0,    -170)
    resize("semicolon", 300,  0)

    resize("left",  -30, 0)
    resize("down",  0,   170)
    resize("up",    0,   -170)
    resize("right", 30,  0)

    hl.bind("Return",      hl.dsp.submap("reset"))
    hl.bind("Escape",      hl.dsp.submap("reset"))
    hl.bind(mod .. " + R", hl.dsp.submap("reset"))
end)

local resize_hint

hl.on("keybinds.submap", function(name)
    local resizing = name == "resize"
    local border = resizing and accent_resize or accent
    hl.config({ general = { col = { active_border = border } } })
    if resize_hint then
        pcall(function() resize_hint:dismiss() end)
        resize_hint = nil
    end
    if resizing then
        resize_hint = hl.notification.create({
            text    = "Resize mode: j k l ; or arrows. Esc or Enter to leave.",
            timeout = 4000,
            color   = "rgb(c8a26a)",
        })
    end
end)


hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

hl.layer_rule({
    name  = "bar-blur",
    match = { namespace = "^waybar$" },

    blur         = true,
    ignore_alpha = 0.3,
})

hl.layer_rule({
    name  = "launcher-blur",
    match = { namespace = "^rofi$" },

    blur         = true,
    ignore_alpha = 0.3,
    dim_around   = true,
    animation    = "popin 92%",
})
