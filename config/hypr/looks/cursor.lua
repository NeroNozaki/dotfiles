-------------------------------
----------- CURSOR ------------
-------------------------------

-- XCursor theme (client-side fallback: GTK and apps without hyprcursor)
local cursor_size = "24"

-- Hyprcursor theme (server-side: Hyprland, Qt, Chromium, Electron).
-- Converted from the XCursor pack with:
--   ~/.dotfiles/scripts/hyprcursor-convert.sh ~/.dotfiles/icons/Osu!-Cursor-Mouse-Pack Osu-Cursor

hl.env("XCURSOR_SIZE", cursor_size)

hl.env("HYPRCURSOR_THEME", "hypr_Bibata-Modern-Classic")
hl.env("HYPRCURSOR_SIZE", cursor_size)
