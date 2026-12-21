---------------
---- INPUT ----
---------------

hl.config({
    input = {
        kb_layout  = "cu",
        kb_variant = "basic",
        kb_model   = "",
        kb_options = "",
        kb_rules   = "",
        repeat_rate = 20,
        repeat_delay = 400,

        follow_mouse = 1,

        sensitivity = 0, -- -1.0 - 1.0, 0 means no modification.

        touchpad = {
            natural_scroll = true,
        },
    },
})


hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

-- Example per-device config
-- See https://wiki.hypr.land/Configuring/Advanced-and-Cool/Devices/ for more
hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

hl.device({
    name = "dell08ca:00-04f3:30c4-touchpad",
    sensitivity = 0.25,
})
