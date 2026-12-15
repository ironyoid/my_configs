-- Hyprland session, ported from ~/.config/i3/config.
--
-- i3 is NOT replaced: its config, polybar and picom are untouched. Pick "i3" or
-- "Hyprland" in the SDDM session menu at login.
--
-- How i3 concepts map here:
--   tabbed container    -> group, with the groupbar styled as an i3 tab bar
--   stacking container  -> group with a vertically stacked groupbar
--   split h / split v   -> dwindle "preselect" for the next window
--   resize mode         -> "resize" submap
--   polybar             -> waybar (~/.config/waybar)
--   betterlockscreen    -> hyprlock, xss-lock/xset dpms -> hypridle
--
-- Docs: https://wiki.hypr.land/Configuring/Start/   API stubs: /usr/share/hypr/stubs/hl.meta.lua

local mod      = "SUPER" -- i3: set $mod Mod4
local home     = os.getenv("HOME")
local scripts  = home .. "/.config/hypr/scripts"
local terminal = "wezterm"


------------------
---- MONITORS ----
------------------

-- Two 31" 4K monitors at 1.25x, same arrangement as under X (HDMI left/primary, DP right).
-- X called them HDMI-A-0 / DisplayPort-0; the kernel names used here are HDMI-A-1 / DP-1.
hl.monitor({ output = "HDMI-A-1", mode = "3840x2160@60", position = "0x0",    scale = 1.25 })
hl.monitor({ output = "DP-1",     mode = "3840x2160@60", position = "3072x0", scale = 1.25 })
hl.monitor({ output = "",         mode = "preferred",    position = "auto",   scale = 1 })

-- XWayland apps render at native resolution and scale themselves via Xft.dpi
-- (~/.Xresources, loaded in autostart) instead of being upscaled and blurry.
hl.config({ xwayland = { force_zero_scaling = true } })


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- ~/.xprofile is X-only and is not read by this session. Its GDK_SCALE/GDK_DPI_SCALE
-- must not be set here: the monitor scale above already does that job.
hl.env("XCURSOR_THEME", "Adwaita") -- same theme GTK uses; keeps the shared gsettings value unchanged
hl.env("XCURSOR_SIZE", "24") -- 24 logical px * 1.25 = the 30 px used under X
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "xdgdesktopportal")
-- WezTerm 20240203 shows no window as a native Wayland client here; this wrapper config
-- loads ~/.wezterm.lua and runs it through XWayland instead (see the file for details).
hl.env("WEZTERM_CONFIG_FILE", home .. "/.config/hypr/wezterm.lua")


-------------------
---- AUTOSTART ----
-------------------

hl.on("hyprland.start", function()
    hl.exec_cmd("xrdb -merge ~/.Xresources")
    hl.exec_cmd("xsettingsd")
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme prefer-dark; "
        .. "gsettings set org.gnome.desktop.interface gtk-theme Adwaita-dark")
    hl.exec_cmd("/usr/lib/hyprpolkitagent/hyprpolkitagent")
    hl.exec_cmd("hypridle") -- lock before sleep, screen off when idle (~/.config/hypr/hypridle.conf)
    hl.exec_cmd("waybar")
end)


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- i3 colors: client.focused #6f6f6f #e6dc44 #1b1d1e #2e9ef4 #285577, the rest i3 defaults.
local yellow    = "rgb(e6dc44)" -- focused title background
local title_fg  = "rgb(1b1d1e)" -- focused title text
local border    = "rgb(285577)" -- focused child_border
local dim       = "rgb(222222)" -- unfocused title background / border
local dim_fg    = "rgb(888888)" -- unfocused title text

hl.config({
    general = {
        gaps_in  = 0,
        gaps_out = 0,
        border_size = 2,
        col = {
            active_border   = border,
            inactive_border = dim,
        },
        resize_on_border = true,
        layout = "dwindle",
    },

    decoration = {
        rounding = 0,
        shadow = { enabled = true, range = 7, render_power = 3, color = 0xbf000000 },
        blur   = { enabled = false },
    },

    -- picom only did a short fade; no window/workspace slide animations.
    animations = { enabled = true },

    dwindle = {
        preserve_split = true,  -- splits keep their orientation (needed for "layout toggle split")
        force_split    = 2,     -- new windows open right/below the focused one, like i3
        smart_resizing = false, -- keyboard resizing follows the tile position, not the mouse
    },

    -- Groups are the tabbed / stacking containers.
    group = {
        auto_group               = true, -- windows opened on a tabbed container become tabs
        insert_after_current     = true,
        focus_removed_window     = true,
        group_on_movetoworkspace = true, -- moving to a workspace that is one tabbed container joins it
        col = {
            border_active          = border,
            border_inactive        = dim,
            border_locked_active   = border,
            border_locked_inactive = dim,
        },
        groupbar = {
            enabled          = true,
            font_family      = "monospace", -- i3: font pango:monospace 11
            font_size        = 11,
            height           = 22,
            render_titles    = true,
            gradients        = true, -- filled tab backgrounds
            indicator_height = 0,
            rounding         = 0,
            gradient_rounding = 0,
            gaps_in          = 0,
            gaps_out         = 0,
            keep_upper_gap   = false,
            text_color          = title_fg,
            text_color_inactive = dim_fg,
            col = {
                active          = yellow,
                inactive        = dim,
                locked_active   = yellow,
                locked_inactive = dim,
            },
        },
    },

    misc = {
        disable_hyprland_logo    = true, -- plain black background (i3: xsetroot -solid "#000000")
        disable_splash_rendering = true,
        force_default_wallpaper  = 0,
        background_color         = "rgb(000000)",
        key_press_enables_dpms   = true,
        mouse_move_enables_dpms  = true,
    },
})

hl.animation({ leaf = "global", enabled = false, speed = 1, bezier = "default" })
hl.animation({ leaf = "fade",   enabled = true,  speed = 1, bezier = "default" })


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us,ru",
        kb_options = "grp:win_space_toggle", -- Super+Space switches layout, as under X
        repeat_rate  = 25,
        repeat_delay = 660,
        follow_mouse = 1, -- focus follows mouse, as in i3
    },
})


-----------------------------
---- i3 BEHAVIOR HELPERS ----
-----------------------------

-- Global on purpose, so the same actions can be scripted:
--   hyprctl eval 'i3.layout("tabbed")'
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

-- Is `dir` along the tab bar of the current container? (left/right for tabbed, up/down for stacking)
local function along_tabs(dir)
    if stacked() then
        return dir == "u" or dir == "d"
    end
    return dir == "l" or dir == "r"
end

---- split h / split v ----
-- i3 wraps the focused window in a new container so the next window opens beside/below it.
-- Here the direction is remembered per window and fed to dwindle's one-shot "preselect"
-- whenever that window has focus.
local split_dir = {} -- window address -> "r" | "d"
local opener          -- address of the window that had focus when a new window appeared

local function preselect(w)
    hl.dispatch(hl.dsp.layout("preselect " .. (split_dir[w.address] or "none")))
end

-- Take a tab out of its container and tile it on the given side of the container.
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
    split_dir[opener] = nil -- the split has been used
    -- The opener was a tab: auto_group made the new window a tab too, but a split was
    -- asked for, so put it beside/below the tabbed container instead.
    if w.group and w.group.size > 1 then
        leave_group(w, dir)
    end
end)

hl.on("window.close", function(w)
    split_dir[w.address] = nil
end)

---- layout tabbed / stacking / toggle split ----

local function by_position(a, b)
    if a.at.x ~= b.at.x then
        return a.at.x < b.at.x
    end
    return a.at.y < b.at.y
end

-- "tabbed" | "stacking". Tabbed and stacking share one global look: switching one
-- container to stacking draws every container stacked until `layout tabbed` is used again.
function i3.layout(kind)
    local w = active_tiled()
    if not w then
        return
    end

    local want_stacked = kind == "stacking"
    if stacked() ~= want_stacked then
        hl.config({ group = { groupbar = { stacked = want_stacked } } })
    end
    if w.group then
        return -- already a tabbed/stacking container
    end

    local own_container = split_dir[w.address] ~= nil
    split_dir[w.address] = nil
    preselect(w)

    hl.dispatch(hl.dsp.group.toggle())
    local g = w.group
    if not g or own_container then
        -- After `split h|v` the window is a container of its own: only it becomes a tab,
        -- and windows opened on it from now on join as further tabs.
        return
    end

    -- Otherwise the container is the workspace: every other tiled window becomes a tab,
    -- ordered as they were on screen.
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

-- Tabbed/stacking container -> back to tiles, laid out in tab order (side by side for
-- tabbed, top to bottom for stacking). Plain tiles -> flip the split orientation.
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
    -- A window leaving the container is tiled next to the focused one, so walk the tabs
    -- in order and let each land after its predecessor.
    hl.dispatch(hl.dsp.focus({ window = members[1] }))
    for i = 2, #members do
        leave_group(members[i], dir)
        hl.dispatch(hl.dsp.focus({ window = members[i] }))
    end
    hl.dispatch(hl.dsp.group.toggle({ window = members[1] }))
    hl.dispatch(hl.dsp.focus({ window = w }))
end

---- focus / move ----

-- Inside a tabbed container left/right walk the tabs first (up/down when stacking); past
-- the last tab focus leaves the container, or wraps around if nothing is there.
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

-- Tabs are reordered along the tab bar and leave the container at its ends or sideways.
-- A tile moved towards a tabbed container joins it. Floating windows move by 10 px.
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

-- i3 moves only the focused tab to the workspace, not the whole container.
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

---- floating ----

-- Floating toggle pops a single tab out instead of floating the whole container.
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

-- focus mode_toggle: jump between the tiled and the floating layer.
function i3.focus_mode_toggle()
    local w = hl.get_active_window()
    if w and w.floating then
        hl.dispatch(hl.dsp.window.cycle_next({ tiled = true }))
    else
        hl.dispatch(hl.dsp.window.cycle_next({ floating = true }))
    end
end

---- resize ----

-- i3 grows/shrinks the focused window. Dwindle instead moves the split edge right/down,
-- which shrinks a window sitting on the far side of its split: detect that and mirror the step.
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


---------------------
---- KEYBINDINGS ----
---------------------
-- Same keys as ~/.config/i3/config, in the same order.

local exec = hl.dsp.exec_cmd

-- volume (pactl works through pipewire-pulse)
hl.bind("XF86AudioRaiseVolume", exec("pactl set-sink-volume @DEFAULT_SINK@ +10%"),      { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", exec("pactl set-sink-volume @DEFAULT_SINK@ -10%"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        exec("pactl set-sink-mute @DEFAULT_SINK@ toggle"),      { locked = true })
hl.bind("XF86AudioMicMute",     exec("pactl set-source-mute @DEFAULT_SOURCE@ toggle"),  { locked = true })

-- lock: switch to the US layout first so the password is typed in the right one
hl.bind(mod .. " + CTRL + L", exec("hyprctl switchxkblayout all 0; pidof hyprlock || hyprlock"))

-- $mod + left/right mouse button: drag / resize windows (i3: floating_modifier $mod)
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- programs
hl.bind(mod .. " + D",         exec("rofi -show run"))
hl.bind(mod .. " + Return",    exec(terminal))
hl.bind(mod .. " + SHIFT + B", exec(terminal .. " start -- bluetui"))
hl.bind(mod .. " + SHIFT + N", exec(terminal .. " start -- nmtui"))

-- screenshots into ~/Pictures (maim -> grim/slurp)
hl.bind(mod .. " + Print",         exec(scripts .. "/screenshot.sh region"))
hl.bind(mod .. " + SHIFT + Print", exec(scripts .. "/screenshot.sh window"))
hl.bind("Print",                   exec(scripts .. "/screenshot.sh full"))

-- kill focused window
hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.close())

-- change focus / move focused window: j k l ; and the arrow keys
local directions = {
    { "J", "l" }, { "K", "d" }, { "L", "u" }, { "semicolon", "r" },
    { "left", "l" }, { "down", "d" }, { "up", "u" }, { "right", "r" },
}
for _, d in ipairs(directions) do
    hl.bind(mod .. " + " .. d[1],         call(i3.focus, d[2]))
    hl.bind(mod .. " + SHIFT + " .. d[1], call(i3.move, d[2]))
end

-- split in horizontal / vertical orientation
hl.bind(mod .. " + H", call(i3.split, "r"))
hl.bind(mod .. " + V", call(i3.split, "d"))

-- fullscreen
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

-- container layout: stacking, tabbed, toggle split
hl.bind(mod .. " + S", call(i3.layout, "stacking"))
hl.bind(mod .. " + W", call(i3.layout, "tabbed"))
hl.bind(mod .. " + E", i3.toggle_split)

-- toggle tiling / floating, change focus between tiling / floating windows
hl.bind(mod .. " + SHIFT + Z", i3.floating_toggle)
hl.bind(mod .. " + Z",         i3.focus_mode_toggle)

-- $mod+a (focus parent) has no equivalent: Hyprland windows have no parent container to focus.

-- workspaces 1-10
for i = 1, 10 do
    local key = i % 10 -- workspace 10 is on key 0
    hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, call(i3.move_to_workspace, i))
end

-- reload the configuration / "restart" (config + bar) / exit with confirmation
hl.bind(mod .. " + SHIFT + C", exec("hyprctl reload"))
hl.bind(mod .. " + SHIFT + R", exec("hyprctl reload; pkill -SIGUSR2 waybar"))
hl.bind(mod .. " + SHIFT + E", exec(scripts .. "/exit.sh"))

-- resize mode (i3: mode "resize"), same keys and step sizes: 10 ppt, arrows left/right 1 ppt
hl.bind(mod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    local function resize(key, x, y)
        hl.bind(key, call(i3.resize, x, y), { repeating = true })
    end
    resize("J",         -300, 0)    -- shrink width
    resize("K",         0,    170)  -- grow height
    resize("L",         0,    -170) -- shrink height
    resize("semicolon", 300,  0)    -- grow width

    resize("left",  -30, 0)
    resize("down",  0,   170)
    resize("up",    0,   -170)
    resize("right", 30,  0)

    -- back to normal: Enter, Escape or $mod+r
    hl.bind("Return",      hl.dsp.submap("reset"))
    hl.bind("Escape",      hl.dsp.submap("reset"))
    hl.bind(mod .. " + R", hl.dsp.submap("reset"))
end)


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

hl.window_rule({
    -- Tiled windows stay tiled when an app asks to maximize itself.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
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
