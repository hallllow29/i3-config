#!/usr/bin/env bash
out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
vol=$(awk '{printf "%d", $2*100}' <<<"$out")
if grep -q MUTED <<<"$out"; then
    dunstify -r 9911 -u low "vol" "mute"
else
    dunstify -r 9911 -u low -h int:value:"$vol" "vol" "${vol}%"
fi
