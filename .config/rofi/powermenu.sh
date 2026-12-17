#!/usr/bin/env bash
# Power menu (rofi dmenu)
lock=$(printf '  Lock')
suspend=$(printf '  Suspend')
logout=$(printf '  Logout')
reboot=$(printf '  Reboot')
shutdown=$(printf '  Shutdown')

choice=$(printf '%s\n' "$lock" "$suspend" "$logout" "$reboot" "$shutdown" |
  rofi -dmenu -i -p "Power" -theme-str 'window {width: 320px;} listview {lines: 5;} inputbar {children: [prompt];}')

case "$choice" in
  "$lock")     ~/.config/i3/scripts/lock.sh ;;
  "$suspend")  ~/.config/i3/scripts/lock.sh && systemctl suspend ;;
  "$logout")   i3-msg exit ;;
  "$reboot")   systemctl reboot ;;
  "$shutdown") systemctl poweroff ;;
esac
