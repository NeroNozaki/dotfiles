#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/touchpad-state"

# Returns the touchpad node plus its sibling mouse-emulation node (if present).
# Hyprland only disables the named device, so both must be toggled together to
# avoid leaving the touchpad half-disabled.
get_touchpad_names() {
    hyprctl -j devices | jq -r '
        [.mice[].name] as $names
        | ($names | map(select(test("touchpad|trackpad"; "i"))) | first // empty) as $tp
        | if $tp == "" then empty
          else
              $tp,
              ($tp | sub("(touchpad|trackpad)$"; "mouse") as $sibling
               | select($sibling != $tp and ($names | index($sibling)) != null)
               | $sibling)
          end
    '
}

names=$(get_touchpad_names)

if [[ -z "$names" ]]; then
    notify-send "Touchpad" "No touchpad found"
    exit 1
fi

state="disabled"
if [[ -f "$STATE_FILE" ]]; then
    state=$(cat "$STATE_FILE" 2>/dev/null || true)
fi

if [[ "$state" == "enabled" ]]; then
    enabled=false
    message="Disabled"
else
    enabled=true
    message="Enabled"
fi

# Run synchronously so the state file and notification cannot get ahead of
# Hyprland's actual device configuration.
while IFS= read -r name; do
    [[ -n "$name" ]] || continue
    if ! hyprctl eval "hl.device({ name = [[$name]], enabled = $enabled })" >/dev/null; then
        notify-send "Touchpad" "Failed to toggle touchpad"
        exit 1
    fi
done <<< "$names"

if [[ "$enabled" == "true" ]]; then
    printf 'enabled\n' > "$STATE_FILE"
else
    printf 'disabled\n' > "$STATE_FILE"
fi

if pgrep -x .noctalia-wrapp > /dev/null; then
    if [[ "$enabled" == "true" ]]; then
        noctalia msg osd-show '{"icon":"device-laptop","value":"Enabled"}'
    else
        noctalia msg osd-show '{"icon":"device-laptop-off","value":"Disabled","inactive":true}'
    fi
else
    notify-send -u low -t 1500 "Touchpad" "$message"
fi
