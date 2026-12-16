#!/usr/bin/env bash
# Kills old bars and starts one per monitor. Picks modules from the hardware found.
killall -q polybar
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

# CPU temperature sensor (hwmonN changes between boots)
for h in /sys/class/hwmon/hwmon*; do
  case "$(cat "$h/name" 2>/dev/null)" in
    k10temp|coretemp|zenpower) export CPU_TEMP_PATH="$h/temp1_input"; break ;;
  esac
done

# Hardware detection
has_wlan=; has_eth=
for n in /sys/class/net/*; do
  [ -e "$n/device" ] || continue                      # skip virtual (lo, docker, tun)
  if [ -d "$n/wireless" ]; then has_wlan=1; else has_eth=1; fi
done
for p in /sys/class/power_supply/*; do
  case "$(cat "$p/type" 2>/dev/null)" in
    Battery) [ "$(cat "$p/scope" 2>/dev/null)" = Device ] || export BATTERY=${BATTERY:-$(basename "$p")} ;;
    Mains)   export ADAPTER=${ADAPTER:-$(basename "$p")} ;;
  esac
done
bl=$(ls /sys/class/backlight 2>/dev/null | head -1)
[ -n "$bl" ] && export BACKLIGHT_CARD=$bl

m="target vpn"
[ -n "$has_eth" ]  && m="$m eth"
[ -n "$has_wlan" ] && m="$m wlan"
m="$m cpu memory temperature"
command -v docker >/dev/null && m="$m docker"
m="$m pulseaudio"
[ -n "$BACKLIGHT_CARD" ] && m="$m backlight"
[ -n "$BATTERY" ] && m="$m battery"
m="$m keyboard"
export POLYBAR_MODULES="$m tray powermenu"
export POLYBAR_MODULES_SECONDARY="$m powermenu"

if command -v xrandr >/dev/null; then
  # primary monitor (with the tray) first, then the others without it
  PRIMARY=$(polybar --list-monitors | grep primary | cut -d: -f1)
  [ -z "$PRIMARY" ] && PRIMARY=$(polybar --list-monitors | head -1 | cut -d: -f1)
  MONITOR=$PRIMARY polybar --reload main >/tmp/polybar-$PRIMARY.log 2>&1 &
  for mon in $(polybar --list-monitors | cut -d: -f1); do
    [ "$mon" = "$PRIMARY" ] && continue
    MONITOR=$mon polybar --reload secondary >/tmp/polybar-$mon.log 2>&1 &
  done
else
  polybar --reload main >/tmp/polybar.log 2>&1 &
fi
echo "Polybar started"
