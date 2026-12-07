
#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="${XDG_RUNTIME_DIR:-/tmp}/touchpad-state"

touchpad=$(hyprctl -j devices | jq -r '
    [.mice[] | select(.name | test("touchpad"; "i")) | .name]
    | first // empty
')

if [[ -z "$touchpad" ]]; then
    notify-send "Touchpad" "No touchpad found"
    exit 1
fi

if [[ -f "$STATE_FILE" ]] &&
   [[ "$(cat "$STATE_FILE")" == "enabled" ]]; then
    enabled=false
else
    enabled=true
fi

hyprctl eval "hl.device({ name = [[$touchpad]], enabled = $enabled })" &

send_notification() {
    if [[ "$enabled" == "true" ]]; then
        echo enabled > "$STATE_FILE"
        message="Enabled"
    else
        echo disabled > "$STATE_FILE"
        message="Disabled"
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
}

send_notification
