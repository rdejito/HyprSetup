
-- Hyprland Lua config — Catppuccin Mocha rice
-- See https://wiki.hypr.land/configuring/ for option reference.


-- This is an example Hyprland Lua config file.
-- Refer to the wiki for more information.
-- https://wiki.hypr.land/configuring/

-- Please note not all available settings / options are set here.
-- For a full list, see the wiki

-- You can (and should!!) split this configuration into multiple files
-- Create your files separately and then require them like this:
-- require("myColors")


------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/configuring/core/monitors/
hl.monitor({
    output   = "HDMI-A-1",
--    output   = "eDP-1",
    mode     = "preferred",
    position = "0x0",
    scale    = "1",
})
hl.monitor({
    output   = "eDP-1",
--   output   = "HDMI-A-1",
    mode     = "1920x1080@60",
    position = "1920x0",
    scale    = "1",
})


-----------------------------
---- WORKSPACE ↔ MONITOR ----
-----------------------------

-- Split workspaces between the laptop panel and the external display:
--   1-5 -> laptop (eDP-1)
--   6-10 -> external (HDMI-A-1), only while it is connected
--
-- When HDMI is disconnected Hyprland moves 6-10 back to the laptop on its
-- own, and a workspace whose monitor is missing gets created on the focused
-- monitor instead, so all 1-10 stay usable on the laptop alone.

local laptopOutput   = "eDP-1"
local externalOutput = "HDMI-A-1"

local laptopWorkspaces   = { 1, 2, 3, 4, 5 }
local externalWorkspaces = { 6, 7, 8, 9, 10 }

for _, id in ipairs(laptopWorkspaces) do
    hl.workspace_rule({ workspace = tostring(id), monitor = laptopOutput })
end

for _, id in ipairs(externalWorkspaces) do
    hl.workspace_rule({ workspace = tostring(id), monitor = externalOutput })
end

-- Workspace each monitor starts on
hl.workspace_rule({ workspace = tostring(laptopWorkspaces[1]),   monitor = laptopOutput,   default = true })
hl.workspace_rule({ workspace = tostring(externalWorkspaces[1]), monitor = externalOutput, default = true })

-- Put existing workspaces on their configured output. Mostly relevant when
-- HDMI is (re)connected while 6-10 already exist on the laptop.
local function moveExistingWorkspaces(ids, output)
    if not hl.get_monitor(output) then
        return
    end

    for _, id in ipairs(ids) do
        if hl.get_workspace(tostring(id)) then
            hl.dispatch(hl.dsp.workspace.move({ workspace = tostring(id), monitor = output }))
        end
    end
end

local function syncWorkspaceMonitors()
    moveExistingWorkspaces(laptopWorkspaces, laptopOutput)
    moveExistingWorkspaces(externalWorkspaces, externalOutput)
end

hl.on("monitor.added", syncWorkspaceMonitors)
hl.on("hyprland.start", syncWorkspaceMonitors)


---------------------
---- MY PROGRAMS ----
---------------------

-- Set programs that you use
local terminal    = "kitty"
local fileManager = "thunar"
local menu        = "wofi --show drun"


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
-- hl.on("hyprland.start", function ()
--   hl.exec_cmd(terminal)
--   hl.exec_cmd("nm-applet")
--   hl.exec_cmd("waybar & hyprpaper & your-browser")
-- end)

hl.on("hyprland.start", function()
    -- Keep system fonts in sync with ~/.config/fonts/fonts.env (run before bars/clients)
    hl.exec_cmd(os.getenv("HOME") .. "/.config/fonts/apply-fonts.sh")
    hl.exec_cmd("waybar")
    -- nm-applet is not autostarted: its tray menu hides toggle state, so
    -- network management is handled by custom/network (network-status/menu).
    -- blueman-applet is the pairing agent (passkey/PIN dialogs) for the
    -- custom/bluetooth module; its tray icon is disabled in install.sh.
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("dunst")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")
    -- hyprsunset is intentionally not started: its gamma profile dimmed both
    -- HDMI-A-1 and eDP-1 at 00:00. HDMI brightness is handled by DDC/CI,
    -- with an optional HDMI-only CTM dimmer for extra eye relief.
    hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/hdmi-soft-light start")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/configuring/core/environment-variables/

hl.env("XCURSOR_SIZE", "32")
hl.env("HYPRCURSOR_SIZE", "32")

-- Qt / Electron: use qt6ct for theming and native Wayland where possible
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")

-- NVIDIA proprietary driver (the GTX 1050 Ti drives HDMI-A-1)
hl.env("GBM_BACKEND", "nvidia-drm")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("LIBVA_DRIVER_NAME", "nvidia")

-- Mavuika cursor theme (installed from ~/.local/share/icons/mavuika-cursor)
hl.env("XCURSOR_THEME", "mavuika-cursor")
hl.env("HYPRCURSOR_THEME", "mavuika-cursor")

-- Include Flatpak exports so launchers (wofi) see Flatpak apps such as Sober,
-- and so their icons resolve. Preserve any existing XDG_DATA_DIRS entries too.
local flatpakDataDirs = os.getenv("HOME") .. "/.local/share/flatpak/exports/share:/var/lib/flatpak/exports/share:/usr/local/share:/usr/share"
local existingDataDirs = os.getenv("XDG_DATA_DIRS")
if existingDataDirs and existingDataDirs ~= "" then
    flatpakDataDirs = flatpakDataDirs .. ":" .. existingDataDirs
end
hl.env("XDG_DATA_DIRS", flatpakDataDirs)


-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/configuring/core/advanced-configuration/permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

-- hl.config({
--   ecosystem = {
--     enforce_permissions = true,
--   },
-- })

-- hl.permission("/usr/(bin|local/bin)/grim", "screencopy", "allow")
-- hl.permission("/usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland", "screencopy", "allow")
-- hl.permission("/usr/(bin|local/bin)/hyprpm", "plugin", "allow")


-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Refer to https://wiki.hypr.land/configuring/core/config-options/
hl.config({
    general = {
        gaps_in  = 2,
        gaps_out = 8,

        border_size = 2,

        col = {
            active_border   = { colors = {"rgba(cba6f7ee)", "rgba(f5c2e7ee)"}, angle = 45 },
            inactive_border = "rgba(313244aa)",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = false,

        -- Please see https://wiki.hypr.land/configuring/extra/tearing/ before you turn this on
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        -- Change transparency of focused and unfocused windows
        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        blur = {
            enabled   = true,
            size      = 3,
            passes    = 1,
            vibrancy  = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

-- Default curves and animations, see https://wiki.hypr.land/configuring/core/animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, damping = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 3,    bezier = "easeInOutCubic", style = "slide" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 3,    bezier = "easeInOutCubic", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 3,    bezier = "easeInOutCubic", style = "slide" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Ref https://wiki.hypr.land/configuring/core/rules/workspace-rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- See https://wiki.hypr.land/configuring/layouts/dwindle-layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/configuring/layouts/master-layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/configuring/layouts/scrolling-layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

----------------
----  MISC  ----
----------------

hl.config({
    misc = {
        force_default_wallpaper = 0,     -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo   = true,  -- If true disables the random hyprland logo / anime girl background. :(
    },
})


----------------
---- LAYERS ----
----------------

hl.config({
    layers = {
        allow_new_top_layers_over_existing_fullscreen = true, -- Set to false to make newly mapped top layers render below existing covering fullscreen window
    },
})


---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "us",
        kb_variant = "",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = false,
        },
    },
})

-- Mavuika cursor only ships 32px Xcursor images and hyprcursor does not scale
-- those, so use libXcursor instead to honor XCURSOR_SIZE.
hl.config({
    cursor = {
        enable_hyprcursor = false,
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/configuring/core/devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})


---------------------
---- KEYBINDINGS ----
---------------------

-- i3-style bindings, based on the i3 default config.
-- mainMod stays SUPER (Windows key) instead of i3's default Alt.
local mainMod = "SUPER"

-- i3 core bindings ---------------------------------------------------------

-- Start a terminal / application launcher
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + D",      hl.dsp.exec_cmd(menu))

-- Close the focused window
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.close())

-- Focus: j/k/l/semicolon (i3's home-row layout), plus the arrow keys
hl.bind(mainMod .. " + J",         hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + K",         hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + L",         hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + semicolon", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + left",      hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + down",      hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + up",        hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + right",     hl.dsp.focus({ direction = "right" }))

-- Move the focused window: Shift + j/k/l/semicolon, or Shift + arrows
hl.bind(mainMod .. " + SHIFT + J",         hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + K",         hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + L",         hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + semicolon", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + left",      hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + down",      hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + up",        hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + right",     hl.dsp.window.move({ direction = "right" }))

-- Split direction. Hyprland's dwindle layout has no fixed i3-style
-- horizontal/vertical containers; preselect decides where the next window
-- opens instead (right = horizontal split, below = vertical split).
hl.bind(mainMod .. " + H", hl.dsp.layout("preselect right"))
hl.bind(mainMod .. " + V", hl.dsp.layout("preselect down"))

-- Toggle split orientation (i3's "layout toggle split")
hl.bind(mainMod .. " + E", hl.dsp.layout("togglesplit"))

-- Fullscreen and floating
hl.bind(mainMod .. " + F",             hl.dsp.window.fullscreen({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + space", hl.dsp.window.float({ action = "toggle" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Reload config (i3: $mod+Shift+c)
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.reload_config())

-- Exit prompt (i3: $mod+Shift+e), reusing the existing power menu
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/power-menu"))

-- Cycle power profile (power-saver -> balanced -> performance)
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/power-profile-toggle"))

-- Lock screen. mainMod+L is focus up and mainMod+Shift+L is move up in i3,
-- so use mainMod+Escape (which i3 leaves free) instead.
hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd("pidof hyprlock >/dev/null 2>&1 || hyprlock"))

-- Screenshots: native grim/slurp helper. Flameshot's active-monitor capture
-- is unsupported on Wayland, so it is no longer part of these bindings.
hl.bind("Print", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/screenshot region"))
hl.bind(mainMod .. " + Print", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/screenshot full"))
hl.bind(mainMod .. " + SHIFT + Print", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/screenshot window"))

-- Clipboard history (cliphist watchers are started in the autostart block)
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/clipboard-menu"))

-- Wallpaper picker (wofi images -> hyprpaper). i3's SUPER+W tabbed layout has
-- no dwindle equivalent; SUPER+W is used for the wallpaper picker instead.
hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/wallpaper-picker"))

-- Music player popup, positioned below the Waybar music module.
hl.bind(mainMod .. " + M", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/music-panel toggle-right"))

-- Resize mode (i3: $mod+r). Enter with mainMod+r, leave with Return/Escape
-- or mainMod+r.
local resizeStep = 10

hl.define_submap("resize", function()
    hl.bind("J",         hl.dsp.window.resize({ x = -resizeStep, y = 0,           relative = true })) -- shrink width
    hl.bind("K",         hl.dsp.window.resize({ x = 0,           y = resizeStep,  relative = true })) -- grow height
    hl.bind("L",         hl.dsp.window.resize({ x = 0,           y = -resizeStep, relative = true })) -- shrink height
    hl.bind("semicolon", hl.dsp.window.resize({ x = resizeStep,  y = 0,           relative = true })) -- grow width

    hl.bind("left",  hl.dsp.window.resize({ x = -resizeStep, y = 0,           relative = true }))
    hl.bind("down",  hl.dsp.window.resize({ x = 0,           y = resizeStep,  relative = true }))
    hl.bind("up",    hl.dsp.window.resize({ x = 0,           y = -resizeStep, relative = true }))
    hl.bind("right", hl.dsp.window.resize({ x = resizeStep,  y = 0,           relative = true }))

    hl.bind("Return",        hl.dsp.submap("reset"))
    hl.bind("Escape",        hl.dsp.submap("reset"))
    hl.bind(mainMod .. " + R", hl.dsp.submap("reset"))
end)

hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- i3 bindings with no sane Hyprland/dwindle equivalent are intentionally left
-- unbound instead of being mapped to something misleading:
--   mainMod+S (stacking), mainMod+A (focus parent),
--   mainMod+space (focus tiling/floating mode), mainMod+Shift+R (restart).
-- Hyprland cannot restart in place without ending the session.

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })

-- Brightness keys: HDMI monitor only, via DDC/CI. eDP-1 is not touched.
local hdmiBrightness = os.getenv("HOME") .. "/.local/bin/hdmi-brightness"
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd(hdmiBrightness .. " up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(hdmiBrightness .. " down"), { locked = true, repeating = true })
hl.bind(mainMod .. " + B",       hl.dsp.exec_cmd(hdmiBrightness .. " reset")) -- HDMI back to 100%

-- HDMI-only software dimming (CTM); eDP-1 is never touched.
local hdmiSoftLight = os.getenv("HOME") .. "/.local/bin/hdmi-soft-light"
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd(hdmiSoftLight .. " toggle"))
hl.bind(mainMod .. " + ALT + XF86MonBrightnessDown", hl.dsp.exec_cmd(hdmiSoftLight .. " dimmer"), { locked = true, repeating = true })
hl.bind(mainMod .. " + ALT + XF86MonBrightnessUp",   hl.dsp.exec_cmd(hdmiSoftLight .. " brighter"), { locked = true, repeating = true })
-- Easier alternatives: some keyboards/layouts do not emit XF86MonBrightness*
-- while Alt is held. These use plain punctuation keys instead.
hl.bind(mainMod .. " + CTRL + minus", hl.dsp.exec_cmd(hdmiSoftLight .. " dimmer"), { locked = true, repeating = true })
hl.bind(mainMod .. " + CTRL + equal", hl.dsp.exec_cmd(hdmiSoftLight .. " brighter"), { locked = true, repeating = true })

-- Laptop backlight control stays on a modifier combo
hl.bind(mainMod .. " + XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind(mainMod .. " + XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/

-- Example window rules that are useful

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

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

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

-- Browser file pickers (Facebook uploads, etc.) are xdg-desktop-portal-gtk
-- windows. Keep them floating, centered and pinned so they cannot hide behind
-- the browser or get lost after a workspace switch.
hl.window_rule({
    name  = "portal-file-dialogs",
    match = { class = "xdg-desktop-portal-gtk" },

    float  = true,
    center = true,
    pin    = true,
})

-- Track the last focused non-portal window. Portal pickers take focus as soon
-- as they open, so hl.get_active_monitor()/get_active_workspace() at that point
-- describe the monitor the portal picked (often HDMI), not the app that asked
-- for the picker. The app is the right reference.
local last_normal_addr = nil

hl.on("window.active", function(w)
    if w and w.class ~= "xdg-desktop-portal-gtk" then
        last_normal_addr = w.address
    end
end)

-- Move portal dialogs (browser uploads, Wordcraft save-as, etc.) to the
-- monitor/workspace of the app that requested them, and keep them floating,
-- pinned and centered so they cannot hide or get lost.
local function place_portal_window(addr)
    local win = hl.get_window(addr)
    if not win then
        return
    end

    local ref = last_normal_addr and hl.get_window(last_normal_addr) or nil
    local mon = (ref and ref.monitor) or hl.get_active_monitor()
    local ws  = (ref and ref.workspace) or hl.get_active_workspace()
    if not mon or not ws then
        return
    end

    hl.dispatch(hl.dsp.window.move({ window = win, monitor = mon, follow = false }))
    hl.dispatch(hl.dsp.window.move({ window = win, workspace = ws, follow = false }))
    hl.dispatch(hl.dsp.window.float({ window = win, action = "set" }))
    hl.dispatch(hl.dsp.window.pin({ window = win }))
    hl.dispatch(hl.dsp.window.center({ window = win }))
    hl.dispatch(hl.dsp.focus({ window = win }))
end

hl.on("window.open", function(w)
    if not w or w.class ~= "xdg-desktop-portal-gtk" then
        return
    end

    -- The portal sizes/positions itself right after the window opens, which
    -- overrides anything dispatched inline. Re-apply once it has settled.
    local addr = w.address
    if not addr then
        return
    end
    hl.timer(function()
        place_portal_window(addr)
    end, { timeout = 250, type = "oneshot" })
end)

-- Keep the Catppuccin launcher looking clean: blur behind wofi
hl.layer_rule({
    name  = "wofi-blur",
    match = { namespace = "^wofi$" },
    blur  = true,
})
