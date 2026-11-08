#!/usr/bin/env bash
choice=$(printf "lock\nlogout\nsuspend\nreboot\nshutdown" | rofi -dmenu -i -p "power")
confirm() { [ "$(printf "no\nyes" | rofi -dmenu -p "$1?")" = yes ]; }
case "$choice" in
    lock)     i3lock -e -f -c 0b0f0d ;;
    logout)   confirm logout   && i3-msg exit ;;
    suspend)  systemctl suspend ;;
    reboot)   confirm reboot   && systemctl reboot ;;
    shutdown) confirm shutdown && systemctl poweroff ;;
esac
