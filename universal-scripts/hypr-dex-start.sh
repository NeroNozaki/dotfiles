#!/usr/bin/env bash

if ! xrdb -query | rg -q '^hyprland\.dex_autostart:[[:space:]] *true$'; then
    printf 'hyprland.dex_autostart: true\n' | xrdb -merge
    dex --autostart --environment Hyprland
fi

