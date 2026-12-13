#!/usr/bin/env bash

if ps -eo args | rg -q 'kanata.*neo-fix-and-hrm\.kbd'; then
    state=1
else
    state=0
fi

send_notification() {
    if pgrep -x .noctalia-wrapp > /dev/null; then
        if [[ $state -eq 0 ]]; then
            noctalia msg osd-show '{"icon":"command","value":"Enabled"}'
        else
            noctalia msg osd-show '{"icon":"command-off","value":"Disabled","inactive":true}'
        fi
    else
        notify-send -u low -t 1500 "Mods" "$message"
    fi
}

if [[ $state -eq 1 ]]; then
    pkill kanata
else
    ~/.dotfiles/scripts/hypr-start-custom-keyboard.sh
fi

send_notification
