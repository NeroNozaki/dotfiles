#!/usr/bin/env bash

set -u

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

# Return success only when a physical external mouse is connected.
# Uses sysfs so virtual pointer devices (kanata, kmonad, ...), the
# touchpad itself, the paired mouse interface of the touchpad's HID
# device, and internal PS/2 pointing devices are ignored.
has_external_mouse() {
    local event name path parent rel tp_parent="" tp_base=""

    for event in /sys/class/input/event*; do
        name=$(cat "$event/device/name" 2>/dev/null) || continue
        if [[ "${name,,}" == *touchpad* ]]; then
            path=$(readlink -f "$event/device") || continue
            tp_parent=$(dirname "$path")
            tp_base="${name,,}"
            tp_base="${tp_base% touchpad}"
            break
        fi
    done

    for event in /sys/class/input/event*; do
        [[ -d "$event/device" ]] || continue

        name=$(cat "$event/device/name" 2>/dev/null) || continue
        [[ "${name,,}" == *touchpad* ]] && continue

        # The mouse interface paired with the touchpad's HID device.
        [[ -n "$tp_base" && "${name,,}" == "${tp_base} mouse" ]] && continue

        # Only pointing devices that produce relative motion.
        rel=$(cat "$event/device/capabilities/rel" 2>/dev/null) || continue
        [[ -n "$rel" && "$rel" != "0" ]] || continue

        path=$(readlink -f "$event/device" 2>/dev/null) || continue
        parent=$(dirname "$path")

        # Virtual input devices created through uinput (kanata, ...).
        [[ "$parent" == "/sys/devices/virtual/input" ]] && continue

        # The mouse interface exposed by the touchpad's own HID device.
        [[ -n "$tp_parent" && "$parent" == "$tp_parent" ]] && continue

        # Internal PS/2 pointing devices such as the ImPS/2 TrackPoint.
        [[ "$path" == /sys/devices/platform/i8042/* ]] && continue

        return 0
    done

    return 1
}

apply_touchpad() {
    local names name applied=0
    names=$(get_touchpad_names)

    if [[ -z "$names" ]]; then
        echo "No touchpad found"
        return 1
    fi

    while IFS= read -r name; do
        [[ -n "$name" ]] || continue
        if ! hyprctl eval "hl.device({ name = [[$name]], enabled = $1 })" >/dev/null; then
            return 1
        fi
        applied=1
    done <<< "$names"

    [[ "$applied" == 1 ]] || return 1

    if [[ "$1" == "true" ]]; then
        printf 'enabled\n' > "$STATE_FILE"
        echo "No external mouse: touchpad enabled"
    else
        printf 'disabled\n' > "$STATE_FILE"
        echo "External mouse detected: touchpad disabled"
    fi
}

# Track the last seen external-mouse state so unrelated udev events do not
# overwrite a manual toggle.
last_external=""

sync_touchpad() {
    local external="false"
    local enabled="true"

    if has_external_mouse; then
        external="true"
        enabled="false"
    fi

    if [[ "$last_external" == "$external" ]]; then
        return
    fi

    if apply_touchpad "$enabled"; then
        last_external="$external"
    fi
}

# Apply the correct state at startup.
sync_touchpad

# Watch for input-device additions and removals.
udevadm monitor --udev --subsystem-match=input |
while IFS= read -r line; do
    if [[ "$line" == *" add "* || "$line" == *" remove "* ]]; then
        sleep 0.3
        sync_touchpad
    fi
done
