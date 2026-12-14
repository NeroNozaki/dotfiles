-----------------------
----- PERMISSIONS -----
-----------------------

-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Permissions/
-- Please note permission changes here require a Hyprland restart and are not applied on-the-fly
-- for security reasons

hl.config({
  ecosystem = {
    enforce_permissions = true,
  },
})

-- NixOS has no static binary paths, so match the /nix/store paths with regex.
-- These are matched with RE2::FullMatch against the canonical /proc/<pid>/exe.
hl.permission({
  binary = [[/nix/store/[a-z0-9]{32}-grim-[0-9.]*/bin/grim]],
  type = "screencopy",
  mode = "allow",
})

hl.permission({
  binary = [[/nix/store/[a-z0-9]{32}-xdg-desktop-portal-hyprland-[0-9.]*/libexec/\.xdg-desktop-portal-hyprland-wrapped]],
  type = "screencopy",
  mode = "allow",
})

hl.permission({
  binary = [[/nix/store/[a-z0-9]{32}-noctalia-[0-9.]*/bin/\.noctalia-wrapped]],
  type = "screencopy",
  mode = "allow",
})

-- hl.permission({ binary = [[/nix/store/[a-z0-9]{32}-hyprpm-[0-9.]*/bin/hyprpm]], type = "plugin", mode = "allow" })

hl.permission("^hl-virtual-keyboard-noctalia$", "keyboard", "allow")
