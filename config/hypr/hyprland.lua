-- hyprland.lua
-- Converted from hyprland.conf (the old hyprlang format) to the new Lua
-- config format introduced in Hyprland 0.55+, to silence the "future
-- deprecation" warning for the .conf format.
--
-- IMPORTANT: if this file exists, Hyprland uses it EXCLUSIVELY and ignores
-- hyprland.conf entirely. The old hyprland.conf has been left in place
-- untouched as a backup/reference -- delete it whenever you're confident
-- this file is working correctly.
--
-- See https://wiki.hypr.land/Configuring/Start/ for the general format,
-- and https://wiki.hypr.land/Configuring/Basics/Binds/ for the bind API.


------------------
---- MONITORS ----
------------------

-- See https://wiki.hypr.land/Configuring/Basics/Monitors/
-- output = "" is the catch-all fallback rule for any unmatched monitor.
hl.monitor({ output = "",         mode = "2880x1920@120", position = "0x0",    scale = 1.25 })
hl.monitor({ output = "HDMI-A-1", mode = "3440x1440@100", position = "1920x0", scale = 1 })
hl.monitor({ output = "DP-1",     mode = "3440x1440@100", position = "1920x0", scale = 1 })


-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/
-- "hyprland.start" fires once at startup, equivalent to the old exec-once.
hl.on("hyprland.start", function()
  hl.exec_cmd("systemctl --user start hyprland-session.target")
  hl.exec_cmd("hypridle")
  hl.exec_cmd("udiskie --tray --notify")
  hl.exec_cmd("swww-init & wal -Ra")
  hl.exec_cmd("ags run /home/wolfick/Git/wufufu-powermenu")
  hl.exec_cmd("wl-paste --type text --watch cliphist store")
  hl.exec_cmd("wl-paste --type image --watch cliphist store")
  hl.exec_cmd([[gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark']]) -- for GTK3 apps
  hl.exec_cmd([[gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark']]) -- for GTK4 apps
  hl.exec_cmd("ags run /home/wolfick/Git/wufufu-powermenu")
end)

-- Note: the old config ran this GTK4 color-scheme line via plain `exec`
-- (re-run on every config reload too, not just once at login). Merged into
-- startup above since it's idempotent; if you actually rely on it re-firing
-- on every `hyprctl reload`, also call it from hl.on("config.reloaded", ...).


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Environment-variables/
hl.env("HYPRCURSOR_THEME", "rose-pine-hyprcursor")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "BreezeX-RosePine-Linux")
hl.env("XCURSOR_SIZE", "24")

hl.env("HYPRSHOT_DIR", "Pictures/Screenshots")

hl.env("AWWW_TRANSITION_FPS", "60")
hl.env("AWWW_TRANSITION", "grow")
hl.env("AWWW_TRANSITION_DURATION", "1")
hl.env("AWWW_TRANSITION_POS", "0.65,0.75")
-- Quotes preserved verbatim from the old config -- they look accidental
-- (env values aren't usually quoted), so the actual env var literally
-- includes the `"` characters. Let me know if you want them stripped.
hl.env("FYNANCE_PEM", "\"/mnt/Wufufu/Business/fynance-webapp/src/certs\"")

hl.env("EDITOR", "nvim")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")
hl.env("QT_STYLE_OVERRIDE", "kvantum")


-----------------------
---- LOOK AND FEEL ----
-----------------------

local ok, theme = pcall(dofile, os.getenv("HOME") .. "/.config/hypr/theme.lua")
if not ok then theme = {} end

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
  general = {
    gaps_in = 6,
    gaps_out = 5,
    border_size = 1,

    col = {
      active_border = { 
       colors = { theme.border1 or "rgba(33ccffee)", theme.border2 or "rgba(00ff99ee)" },
       angle = 45, 
      },
      inactive_border = "rgba(595959aa)",
    },

    layout = "dwindle",
  },

  decoration = {
    rounding = 10,
    inactive_opacity = 0.8,

    blur = {
      size = 4,
      passes = 1,
    },
  },

  animations = {
    enabled = true,
  },
})

-- Same custom bezier curve used throughout the old config's `animations` block
hl.curve("myBezier", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.05 } } })

hl.animation({ leaf = "windows",    enabled = true, speed = 7,  bezier = "myBezier" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 7,  bezier = "default", style = "popin 80%" })
hl.animation({ leaf = "border",     enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "borderangle",enabled = true, speed = 8,  bezier = "default" })
hl.animation({ leaf = "fade",       enabled = true, speed = 7,  bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6,  bezier = "default" })
hl.animation({ leaf = "layersIn",   enabled = true, speed = 4,  bezier = "myBezier", style = "slide" })
hl.animation({ leaf = "layersOut",  enabled = true, speed = 9,  bezier = "myBezier", style = "slide" })

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
  dwindle = {
    preserve_split = true, -- you probably want this
  },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
  master = {
    new_status = "master",
  },
})

----------------
----  MISC  ----
----------------

hl.config({
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
  },
  ecosystem = {
    no_donation_nag = true,
    no_update_news = true,
  },
})

-- vfr lives under `debug` as of Hyprland 0.55
hl.config({
  debug = {
    vfr = true,
  },
})

-- Don't auto-switch the panel to HDR / wide-gamut when a window goes
-- fullscreen. The switch forces a full DRM modeset (screen goes black
-- for a moment), and since the eDP panel runs at 8-bit it also triggers
-- "Wide color gamut is enabled but the display is not in 10bit mode".
hl.config({
  render = {
    cm_auto_hdr = 0,
  },
})


---------------
---- INPUT ----
---------------

hl.config({
  input = {
    kb_layout = "us",
    kb_variant = "",
    kb_model = "",
    kb_options = "",
    kb_rules = "",

    follow_mouse = 1,
    sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

    repeat_rate = 20,
    numlock_by_default = true,

    touchpad = {
      natural_scroll = true,
      tap_to_click = false,
    },
  },
})

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Gestures/ for more
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.gesture({ fingers = 4, direction = "up", action = "fullscreen" })


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER" -- Sets "Windows" key as main modifier

hl.bind("SUPER + ALT + T", hl.dsp.exec_cmd("kitty"))
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd("alacritty"))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + slash", hl.dsp.exec_cmd("rofi --show drun"))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
-- hl.bind(mainMod, hl.dsp.exec_cmd("rofi --show drun"), { release = true }) -- was commented out in the old config too
hl.bind(mainMod .. " + SUPER_L", hl.dsp.exec_cmd("ags request -i wufufu-powermenu toggle"), { release = true })
hl.bind("SUPER + ALT + escape", hl.dsp.exec_cmd("ags request -i wufufu-powermenu toggle"))
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd([[notify-send -u normal 'Power' "$(cat /sys/class/power_supply/BAT0/capacity)%"]]))
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("brave"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("libreoffice --writer"))
hl.bind(mainMod .. " + SHIFT + Z", hl.dsp.exec_cmd("zim"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("vscodium"))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("discord"))
hl.bind("SUPER + ALT + W", hl.dsp.exec_cmd("next-wallpaper"))
hl.bind("SUPER + ALT + SHIFT + W", hl.dsp.exec_cmd("next-wallpaper gif"))
hl.bind("SUPER + ALT + D", hl.dsp.exec_cmd("~/AppImage/drawio-x86_64-23.0.2.AppImage"))
hl.bind("SUPER + ALT + C", hl.dsp.exec_cmd("gnome-calculator"))
hl.bind("SUPER + ALT + G", hl.dsp.exec_cmd("gedit"))
hl.bind("SUPER + ALT + O", hl.dsp.exec_cmd("obsidian"))
hl.bind("SUPER + ALT + B", hl.dsp.exec_cmd("world-builder")) -- World Builder (books)
hl.bind("SUPER + ALT + V", hl.dsp.exec_cmd("vscodium"))
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.exec_cmd("~/.config/hypr/scripts/screenrecord.sh")) -- toggle screen recording

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Move windows with mainMod + shift + arrow keys
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

hl.bind("F11", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

-- Resize submap: mainMod+R to enter, arrows to resize, Shift+arrows for
-- bigger steps, Escape/Enter to exit. Binds inside the function are
-- automatically scoped to this submap -- no separate reset block needed.
hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
  hl.bind("right", hl.dsp.window.resize({ x = 10, y = 0, relative = true }), { repeating = true })
  hl.bind("left",  hl.dsp.window.resize({ x = -10, y = 0, relative = true }), { repeating = true })
  hl.bind("up",    hl.dsp.window.resize({ x = 0, y = -10, relative = true }), { repeating = true })
  hl.bind("down",  hl.dsp.window.resize({ x = 0, y = 10, relative = true }), { repeating = true })
  hl.bind("SHIFT + right", hl.dsp.window.resize({ x = 50, y = 0, relative = true }), { repeating = true })
  hl.bind("SHIFT + left",  hl.dsp.window.resize({ x = -50, y = 0, relative = true }), { repeating = true })
  hl.bind("SHIFT + up",    hl.dsp.window.resize({ x = 0, y = -50, relative = true }), { repeating = true })
  hl.bind("SHIFT + down",  hl.dsp.window.resize({ x = 0, y = 50, relative = true }), { repeating = true })
  hl.bind("escape", hl.dsp.submap("reset"))
  hl.bind("return", hl.dsp.submap("reset"))
end)

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
  local key = i % 10 -- 10 maps to key 0
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scroll through existing workspaces with mainMod + CONTROL + arrow
hl.bind(mainMod .. " + CONTROL + right", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + CONTROL + left",  hl.dsp.focus({ workspace = "e-1" }))

-- Screenshot functions
hl.bind("ALT + PRINT", hl.dsp.exec_cmd("hyprshot -m output"))
hl.bind("ALT + SHIFT + PRINT", hl.dsp.exec_cmd("hyprshot -m output --clipboard-only"))
hl.bind(mainMod .. " + PRINT", hl.dsp.exec_cmd("hyprshot -m window -z"))
hl.bind(mainMod .. " + SHIFT + PRINT", hl.dsp.exec_cmd("hyprshot -m window -z --clipboard-only"))
hl.bind("PRINT", hl.dsp.exec_cmd("hyprshot -m region -z"))
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd("hyprshot -m region -z --clipboard-only"))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- XF86 keybinds
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_SINK@ 0.01+ -l 1.5"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_SINK@ 0.01-"),         { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -n set 2%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -n set 2%-"), { locked = true, repeating = true })

-- Media keybinds
hl.bind("SUPER + ALT + left",  hl.dsp.exec_cmd("playerctl previous"))
hl.bind("SUPER + ALT + right", hl.dsp.exec_cmd("playerctl next"))
hl.bind("SUPER + ALT + down",  hl.dsp.exec_cmd("playerctl play-pause"))

-- Backlight
hl.bind("XF86KbdBrightnessDown", hl.dsp.exec_cmd("brightnessctl --device='rgb:kbd_backlight' set 10- -s"),  { locked = true, repeating = true })
hl.bind("XF86KbdBrightnessUp",   hl.dsp.exec_cmd("brightnessctl --device='rgb:kbd_backlight' set +10 -s"),  { locked = true, repeating = true })
hl.bind("XF86KbdLightOnOff", hl.dsp.exec_cmd([==[if [[ $(brightnessctl --device='rgb:kbd_backlight' get) > 0 ]]; then brightnessctl --device='rgb:kbd_backlight' set 0; else brightnessctl --device='rgb:kbd_backlight' --restore; fi;]==]))

-- Lock screen (pidof guard stops a second instance stacking on top)
hl.bind("CONTROL + ALT + Delete", hl.dsp.exec_cmd("pidof hyprlock || hyprlock"))

-- Hibernate on lid close
hl.bind("SUPER + ALT + P", hl.dsp.exec_cmd("systemctl hibernate"), { locked = true })


--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------

-- Obsidian Settings and Community plugins both get stay_focused from the rule
-- below, so while both are open they fight over focus. When Community plugins
-- opens, drop Settings' lock and focus plugins; when plugins closes, give the
-- lock back to Settings.
local OBS = "md.obsidian.Obsidian"
local obsidian_plugins = nil

local function obsidian_window(prefix)
  for _, w in ipairs(hl.get_windows()) do
    if w.class == OBS and (w.initial_title or ""):match("^" .. prefix) then return w end
  end
end

-- set_prop ignores Lua booleans; it wants "1"/"0".
local function set_stay_focused(w, on)
  hl.dispatch(hl.dsp.window.set_prop({ prop = "stay_focused", value = on and "1" or "0", window = w }))
end

-- Focus without warping the cursor to the window's center.
local function focus_no_warp(w)
  hl.config({ cursor = { no_warps = true } })
  hl.dispatch(hl.dsp.focus({ window = w }))
  hl.config({ cursor = { no_warps = false } })
end

hl.on("window.open", function(w)
  if w.class ~= OBS or not (w.initial_title or ""):match("^Community") then return end
  obsidian_plugins = w.address
  local settings = obsidian_window("Settings")
  if settings then set_stay_focused(settings, false) end
  focus_no_warp(w)
end)

hl.on("window.close", function(w)
  local ok, addr = pcall(function() return w.address end)
  if not ok or addr ~= obsidian_plugins then return end
  obsidian_plugins = nil
  local settings = obsidian_window("Settings")
  if settings then
    set_stay_focused(settings, true)
    focus_no_warp(settings)
  end
end)

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
hl.window_rule({ name = "float-mpv",
 match = { class = "mpv" },
 float = true,
-- size = {"monitor_w*0.6", "monitor_h*0.5"},
})
hl.window_rule({ name = "float-files",        match = { class = "xdg-desktop-portal-gtk" },  float = true, size = {1200, 800}})
hl.window_rule({
  name = "float-obsidian-settings",
  match = { class = "md.obsidian.Obsidian", initial_title = "^(Settings|Community).*" },
  float = true, size = {"(monitor_w*0.5)", "(monitor_h*0.8)"},
  stay_focused = true,
})
hl.window_rule({ name = "float-imv",        match = { class = "imv" },                       float = true })
hl.window_rule({ name = "float-calculator", match = { class = ".*[cC]alculator" },           float = true })
hl.window_rule({ name = "tile-libre-writer",match = { class = "^(LibreOffice Writer)$" },    tile = true })
hl.window_rule({ name = "keep-rofi-focus",  match = { class = "(Rofi)" },                    
  stay_focused = true,
 })

hl.window_rule({ name = "float-nexon",  match = { title = "^Nexon.*" }, float = true })
hl.window_rule({ name = "float-maplestory",  match = { title = "MapleStory" }, float = true, content = "game" })


hl.window_rule({
  name = "oauth-sign-in-dialogs",
  match = { title = ".*(Sign in|Authorize|OAuth|accounts\\.google\\.com).*" },
  float = true,
  size = "900 650",
  center = true,
})

-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/ (layer rules)
-- The redesigned powermenu is a single full-screen layer surface. Blur it,
-- but only where it is more opaque than ignore_alpha: that covers the panes
-- (>= 0.5) and skips the 0.42 backdrop dim, so the wallpaper between and
-- around the panes is darkened without being blurred.
hl.layer_rule({
  name = "wufufu-deck",
  match = { namespace = "^(wufufu-deck)$" },
  blur = true,
  ignore_alpha = 0.45,
  animation = "fade",
})

-- hyprshot's freeze overlay (-z) must appear/disappear instantly: any open
-- or close animation leaves the frozen frame on screen (fading/sliding in
-- or out) after hyprpicker's process has already been killed, so grim
-- captures a partially-animated overlay in the screenshot.
hl.layer_rule({
  name = "hyprpicker-noanim",
  match = { namespace = "^(hyprpicker)$" },
  no_anim = true,
})

-- slurp's own selection overlay (drawn on top of hyprpicker's frozen frame
-- while dragging) needs the same treatment, or its own open/close animation
-- can still leave a trace in the captured frame.
hl.layer_rule({
  name = "slurp-noanim",
  match = { namespace = "^(selection)$" },
  no_anim = true,
})

-- Video wallpapers (mpvpaper, launched by next_wallpaper.sh) start on top of
-- an awww still of their first frame. Any open animation (layersIn slides)
-- makes the video visibly drop in over that frame, so show it instantly.
hl.layer_rule({
  name = "mpvpaper-noanim",
  match = { namespace = "^(mpvpaper)$" },
  no_anim = true,
})
