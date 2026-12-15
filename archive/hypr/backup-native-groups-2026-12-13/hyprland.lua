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
local gaps_in       = 5

hl.config({
    general = {
        gaps_in  = gaps_in,
        gaps_out = 12,
        border_size = 2,
        col = {
            active_border   = accent,
            inactive_border = inactive,
        },
        resize_on_border = true,
        layout = "dwindle",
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
        smart_resizing = false,
    },

    group = {
        auto_group               = true,
        insert_after_current     = true,
        focus_removed_window     = true,
        group_on_movetoworkspace = true,
        col = {
            border_active          = accent,
            border_inactive        = inactive,
            border_locked_active   = accent,
            border_locked_inactive = inactive,
        },
        groupbar = {
            enabled           = true,
            blur              = true,
            font_family       = "JetBrainsMono Nerd Font",
            font_size         = 11,
            font_weight_active = "bold",
            height            = 26,
            render_titles     = true,
            gradients         = true,
            gradient_rounding = 10,
            indicator_height  = 0,
            rounding          = 10,
            gaps_in           = 2,
            gaps_out          = 2,
            keep_upper_gap    = false,
            text_color          = "rgb(e2e6eb)",
            text_color_inactive = "rgb(7d8793)",
            col = {
                active          = "rgba(3a4250ee)",
                inactive        = "rgba(181b21cc)",
                locked_active   = "rgba(3a4250ee)",
                locked_inactive = "rgba(181b21cc)",
            },
        },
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


i3 = {}

local step = { l = -1, u = -1, r = 1, d = 1 }

local function active_tiled()
    local w = hl.get_active_window()
    if w and not w.floating then
        return w
    end
end

local function stacked()
    return hl.get_config("group.groupbar.stacked") == true
end

local function along_tabs(dir)
    if stacked() then
        return dir == "u" or dir == "d"
    end
    return dir == "l" or dir == "r"
end

local split_dir = {}
local opener

local function preselect(w)
    hl.dispatch(hl.dsp.layout("preselect " .. (split_dir[w.address] or "none")))
end

local function leave_group(w, dir)
    hl.dispatch(hl.dsp.layout("preselect " .. dir))
    hl.dispatch(hl.dsp.window.move({ out_of_group = true, window = w }))
end

function i3.split(dir)
    local w = active_tiled()
    if not w then
        return
    end
    split_dir[w.address] = dir
    preselect(w)
end

hl.on("window.active", function(w)
    if w and not w.floating then
        preselect(w)
    end
end)

hl.on("window.open_early", function()
    local w = hl.get_active_window()
    opener = w and w.address
end)

hl.on("window.open", function(w)
    local dir = opener and split_dir[opener]
    if not dir or w.floating then
        return
    end
    split_dir[opener] = nil
    if w.group and w.group.size > 1 then
        leave_group(w, dir)
    end
end)

hl.on("window.close", function(w)
    split_dir[w.address] = nil
end)

local function by_position(a, b)
    if a.at.x ~= b.at.x then
        return a.at.x < b.at.x
    end
    return a.at.y < b.at.y
end

function i3.layout(kind)
    local w = active_tiled()
    if not w then
        return
    end

    local want_stacked = kind == "stacking"
    if stacked() ~= want_stacked then
        hl.config({
            general = { gaps_in = gaps_in },
            group   = { groupbar = { enabled = true, stacked = want_stacked } },
        })
    end
    if w.group then
        return
    end

    local own_container = split_dir[w.address] ~= nil
    split_dir[w.address] = nil
    preselect(w)

    hl.dispatch(hl.dsp.group.toggle())
    local g = w.group
    if not g or own_container then
        return
    end

    local others, before = {}, 0
    for _, o in ipairs(hl.get_workspace_windows(w.workspace)) do
        if o ~= w and not o.floating and not o.group then
            others[#others + 1] = o
            if by_position(o, w) then
                before = before + 1
            end
        end
    end
    table.sort(others, by_position)
    for _, o in ipairs(others) do
        g:add(o)
    end
    hl.dispatch(hl.dsp.focus({ window = w }))
    for _ = 1, before do
        hl.dispatch(hl.dsp.group.move_window({ forward = true }))
    end
end

function i3.toggle_split()
    local w = active_tiled()
    if not w then
        return
    end
    local g = w.group
    if not g then
        hl.dispatch(hl.dsp.layout("togglesplit"))
        return
    end

    local dir = stacked() and "d" or "r"
    local members = {}
    for i, m in ipairs(g.members) do
        members[i] = m
    end
    hl.dispatch(hl.dsp.focus({ window = members[1] }))
    for i = 2, #members do
        leave_group(members[i], dir)
        hl.dispatch(hl.dsp.focus({ window = members[i] }))
    end
    hl.dispatch(hl.dsp.group.toggle({ window = members[1] }))
    hl.dispatch(hl.dsp.focus({ window = w }))
end

function i3.focus(dir)
    local w = hl.get_active_window()
    local g = w and w.group
    if g and g.size > 1 and along_tabs(dir) then
        local idx = g.current_index + step[dir]
        if idx >= 1 and idx <= g.size then
            hl.dispatch(hl.dsp.group.active({ index = idx }))
            return
        end
        hl.dispatch(hl.dsp.focus({ direction = dir }))
        if hl.get_active_window() == w then
            hl.dispatch(hl.dsp.group.active({ index = step[dir] > 0 and 1 or g.size }))
        end
        return
    end
    hl.dispatch(hl.dsp.focus({ direction = dir }))
end

function i3.move(dir)
    local w = hl.get_active_window()
    if not w then
        return
    end
    if w.floating then
        local horizontal = dir == "l" or dir == "r"
        hl.dispatch(hl.dsp.window.move({
            x = horizontal and 10 * step[dir] or 0,
            y = horizontal and 0 or 10 * step[dir],
            relative = true,
        }))
        return
    end

    local g = w.group
    if g and g.size > 1 then
        local idx = g.current_index + step[dir]
        if along_tabs(dir) and idx >= 1 and idx <= g.size then
            hl.dispatch(hl.dsp.group.move_window({ forward = step[dir] > 0 }))
        else
            leave_group(w, dir)
        end
        return
    end
    hl.dispatch(hl.dsp.window.move({ direction = dir, group_aware = true }))
end

function i3.move_to_workspace(n)
    local w = hl.get_active_window()
    if not w then
        return
    end
    if w.group and w.group.size > 1 then
        hl.dispatch(hl.dsp.window.move({ out_of_group = true }))
    end
    hl.dispatch(hl.dsp.window.move({ workspace = n, follow = false, window = w }))
end

function i3.floating_toggle()
    local w = hl.get_active_window()
    if not w then
        return
    end
    if not w.floating and w.group and w.group.size > 1 then
        hl.dispatch(hl.dsp.window.move({ out_of_group = true }))
    end
    hl.dispatch(hl.dsp.window.float({ action = "toggle", window = w }))
end

function i3.focus_mode_toggle()
    local w = hl.get_active_window()
    if w and w.floating then
        hl.dispatch(hl.dsp.window.cycle_next({ tiled = true }))
    else
        hl.dispatch(hl.dsp.window.cycle_next({ floating = true }))
    end
end

function i3.resize(dx, dy)
    local w = hl.get_active_window()
    if not w then
        return
    end
    local width, height = w.size.x, w.size.y
    hl.dispatch(hl.dsp.window.resize({ x = dx, y = dy, relative = true }))
    if w.floating then
        return
    end
    local fix_x = (w.size.x - width) * dx < 0 and -2 * dx or 0
    local fix_y = (w.size.y - height) * dy < 0 and -2 * dy or 0
    if fix_x ~= 0 or fix_y ~= 0 then
        hl.dispatch(hl.dsp.window.resize({ x = fix_x, y = fix_y, relative = true }))
    end
end

local function call(fn, ...)
    local args = { ... }
    return function()
        fn(table.unpack(args))
    end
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

hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.close())

local directions = {
    { "J", "l" }, { "K", "d" }, { "L", "u" }, { "semicolon", "r" },
    { "left", "l" }, { "down", "d" }, { "up", "u" }, { "right", "r" },
}
for _, d in ipairs(directions) do
    hl.bind(mod .. " + " .. d[1],         call(i3.focus, d[2]))
    hl.bind(mod .. " + SHIFT + " .. d[1], call(i3.move, d[2]))
end

hl.bind(mod .. " + H", call(i3.split, "r"))
hl.bind(mod .. " + V", call(i3.split, "d"))

hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

hl.bind(mod .. " + S", call(i3.layout, "stacking"))
hl.bind(mod .. " + W", call(i3.layout, "tabbed"))
hl.bind(mod .. " + E", i3.toggle_split)

hl.bind(mod .. " + SHIFT + Z", i3.floating_toggle)
hl.bind(mod .. " + Z",         i3.focus_mode_toggle)

for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, call(i3.move_to_workspace, i))
end

hl.bind(mod .. " + SHIFT + C", exec("hyprctl reload"))
hl.bind(mod .. " + SHIFT + R", exec("hyprctl reload; pkill -SIGUSR2 waybar"))
hl.bind(mod .. " + SHIFT + E", exec(scripts .. "/exit.sh"))

hl.bind(mod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    local function resize(key, x, y)
        hl.bind(key, call(i3.resize, x, y), { repeating = true })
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
    hl.config({
        general = { col = { active_border = border } },
        group   = { col = { border_active = border, border_locked_active = border } },
    })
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
