---------------------
---- KEYBINDINGS ----
---------------------
local apps = require("configuration.apps")
local helper = require("helpers")
local layouts = require("configuration.layouts")

local mod = "SUPER + " -- Sets "Windows" key as main modifier
local alt = "ALT + "
local ctrl = "CONTROL + "
local shift = "SHIFT + "
local ipc = "noctalia msg "

-- My Keybinds
hl.bind("F10" , hl.dsp.exec_cmd("~/.dotfiles/scripts/hypr-touchpad-toggle.sh"), { description = "toggle touchpad on/off" })
hl.bind(shift .. "F10", hl.dsp.exec_cmd(ipc .. "nightlight-force-toggle"), { desc = "toggle night light/bluelight filter" })
hl.bind(mod .. ctrl .. "R", hl.dsp.exec_cmd("hyprctl reload"), { desc = "reload hyrpland" })
hl.bind(mod .. "ESCAPE", hl.dsp.exec_cmd("~/.dotfiles/scripts/hypr-homerowmods-toggle.sh"), {desc = "toggle home row mods on/off"})
hl.bind(mod .. shift .. "W", hl.dsp.exec_cmd(ipc .. "panel-toggle ishan0121/wallpaper-deck:picker"))
-- hl.bind(mod .. "SPACE", helper.cycle_layout(layouts))
hl.bind(mod .. "c", hl.dsp.exec_cmd(ipc .. "plugin maddingo/hypr-layout-switcher:poller all cycle"), {desc = "cycle through hyprland layouts"})
hl.bind(mod .. "SPACE", hl.dsp.exec_cmd("stochos"), {desc = "activate stochos (mouse control overlay)"})

-- Example binds, see https://wiki.hypr.land/Configuring/Basics/Binds/ for more
hl.bind(mod .. "Return", hl.dsp.exec_cmd(apps.terminal), {desc = "open a terminal"})
hl.bind(mod .. "BackSpace", hl.dsp.window.close(), {desc = "close focused window"})
hl.bind(mod .. "Q", hl.dsp.window.close(), {desc = "close focused window"})
hl.bind(alt .. "F4", hl.dsp.window.close(), {desc = "close focused window"})
-- closeWindowBind:set_enabled(false)
hl.bind(mod .. shift .. "Q", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mod .. "E", helper.toggle_app("dev.noctalia.luciole", apps.fileManager), {desc = "open file manager"})
hl.bind(mod .. "T", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. "d", hl.dsp.exec_cmd(apps.menu), {desc = "open app launcher"})
hl.bind(mod .. "P", hl.dsp.window.pseudo())
hl.bind(mod .. "W", hl.dsp.exec_cmd(apps.browser), {desc = "open web browser"})
-- hl.bind(mod .. " + T", hl.dsp.layout("togglesplit"))    -- dwindle only

-- Move focus with mainMod + arrow keys
hl.bind(mod .. "h",  hl.dsp.focus({ direction = "left" }), {desc = "move focus left"})
hl.bind(mod .. "l", hl.dsp.focus({ direction = "right" }), {desc = "move focus right"})
hl.bind(mod .. "k",    hl.dsp.focus({ direction = "up" }), {desc = "move focus up"})
hl.bind(mod .. "j",  hl.dsp.focus({ direction = "down" }), {desc = "move focus down"})

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mod .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mod .. shift .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mod .. "S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. shift .. "S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mod .. "mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. "mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mod .. "mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. "mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
-- hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
-- hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
-- hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
-- hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd([[
		current=$(brightnessctl g)
		max=$(brightnessctl m)
		new=$(( current + max*5/100 ))
		if [ "$current" -eq $(( max/100 )) ]; then
			brightnessctl set 4%+ -q
		else
			brightnessctl set 5%+ -q
		fi
	]]),                  { locked = true, repeating = true })

hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd([[
		current=$(brightnessctl g)
		max=$(brightnessctl m)
		new=$(( current - max*5/100 ))
		if [ "$new" -lt $(( max/100 )) ]; then
			brightnessctl set 1% -q
		else
			brightnessctl set 5%- -q
		fi
	]]),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })


---- NOCTALIA ----
-- Core binds
hl.bind(mod .. "I", hl.dsp.exec_cmd(ipc .. "panel-toggle control-center"))
-- hl.bind(mod .. "comma", hl.dsp.exec_cmd(ipc .. "settings-toggle"))
hl.bind(mod .. "comma", helper.toggle_app("dev.noctalia.Noctalia", ipc .. "settings-toggle"))
hl.bind(mod .. "period", hl.dsp.exec_cmd(ipc .. "panel-toggle clipboard"))
hl.bind(alt .. "Tab", hl.dsp.exec_cmd(ipc .. "window-switcher hold"))
hl.bind(alt .. shift .. "Tab", hl.dsp.exec_cmd(ipc .. "window-switcher hold reverse"))
hl.bind(mod .. "F1", hl.dsp.exec_cmd(ipc .. "panel-toggle kenn/keybind-cheatsheet:cheatsheet"))

-- Media keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(ipc .. "volume-up"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(ipc .. "volume-down"), { repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(ipc .. "volume-mute"), { repeating = true })
-- hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(ipc .. "brightness-up"))
-- hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(ipc .. "brightness-down"))

-- Translated from AwesomeWM (configuration/keys.lua)
-- Move focused window by direction (swaps with the neighbour in tiling layouts)
hl.bind(mod .. shift .. "h", hl.dsp.window.move({ direction = "left" }),  { description = "move window left" })
hl.bind(mod .. shift .. "l", hl.dsp.window.move({ direction = "right" }), { description = "move window right" })
hl.bind(mod .. shift .. "k", hl.dsp.window.move({ direction = "up" }),    { description = "move window up" })
hl.bind(mod .. shift .. "j", hl.dsp.window.move({ direction = "down" }),  { description = "move window down" })
hl.bind(mod .. shift .. "left",  hl.dsp.window.move({ direction = "left" }),  { description = "move window left" })
hl.bind(mod .. shift .. "right", hl.dsp.window.move({ direction = "right" }), { description = "move window right" })
hl.bind(mod .. shift .. "up",    hl.dsp.window.move({ direction = "up" }),    { description = "move window up" })
hl.bind(mod .. shift .. "down",  hl.dsp.window.move({ direction = "down" }),  { description = "move window down" })

-- Resize focused window by 20px per press
hl.bind(mod .. ctrl .. "h", hl.dsp.window.resize({ x = -20, y = 0, relative = true }), { description = "resize window left",  repeating = true })
hl.bind(mod .. ctrl .. "l", hl.dsp.window.resize({ x = 20,  y = 0, relative = true }), { description = "resize window right", repeating = true })
hl.bind(mod .. ctrl .. "k", hl.dsp.window.resize({ x = 0, y = -20, relative = true }), { description = "resize window up",    repeating = true })
hl.bind(mod .. ctrl .. "j", hl.dsp.window.resize({ x = 0, y = 20,  relative = true }), { description = "resize window down",  repeating = true })
hl.bind(mod .. ctrl .. "left",  hl.dsp.window.resize({ x = -20, y = 0, relative = true }), { description = "resize window left",  repeating = true })
hl.bind(mod .. ctrl .. "right", hl.dsp.window.resize({ x = 20,  y = 0, relative = true }), { description = "resize window right", repeating = true })
hl.bind(mod .. ctrl .. "up",    hl.dsp.window.resize({ x = 0, y = -20, relative = true }), { description = "resize window up",    repeating = true })
hl.bind(mod .. ctrl .. "down",  hl.dsp.window.resize({ x = 0, y = 20,  relative = true }), { description = "resize window down",  repeating = true })

-- Maximize: fills the working area but keeps gaps and the bar
hl.bind(mod .. "m", hl.dsp.window.fullscreen({ mode = "maximized" }), { description = "toggle maximize" })

-- Screenshot
hl.bind("Print", hl.dsp.exec_cmd("flameshot gui"), { description = "launch flameshot" })

-- Lock screen (Awesome used betterlockscreen, which is X11-only; hyprlock is the Wayland equivalent)
hl.bind(mod .. alt .. "l", hl.dsp.exec_cmd(ipc .. "session lock"), { description = "lock screen" })
