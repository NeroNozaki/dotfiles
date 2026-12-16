-------------------
---- AUTOSTART ----
-------------------

local apps = require("configuration.apps")

-- See https://wiki.hypr.land/Configuring/Basics/Autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
-- hl.on("hyprland.start", function ()
--   hl.exec_cmd(terminal)
--   hl.exec_cmd("nm-applet")
--   hl.exec_cmd("waybar & hyprpaper & firefox")
-- end)

hl.on("hyprland.start", function()
    -- hl.exec_cmd(apps.terminal)
    -- hl.exec_cmd("hyprsunset -t 3500")
    -- hl.exec_cmd("dunst")
    hl.exec_cmd("nm-applet")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("~/.dotfiles/scripts/hypr-touchpad-watcher.sh")
    hl.exec_cmd("~/.dotfiles/scripts/hypr-start-custom-keyboard.sh")
    hl.exec_cmd("noctalia")
    hl.exec_cmd("emacs --daemon")
    hl.exec_cmd("dex -a")
end)
