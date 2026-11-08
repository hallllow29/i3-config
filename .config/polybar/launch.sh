#!/usr/bin/env bash
# Mata instâncias antigas e lança a barra "main" em cada monitor
killall -q polybar
while pgrep -u "$UID" -x polybar >/dev/null; do sleep 0.2; done

# Sensor de temperatura do CPU (hwmonN muda entre boots): k10temp (AMD) / coretemp (Intel)
for h in /sys/class/hwmon/hwmon*; do
  case "$(cat "$h/name" 2>/dev/null)" in k10temp|coretemp|zenpower) export CPU_TEMP_PATH="$h/temp1_input"; break;; esac
done

if command -v xrandr >/dev/null; then
  # principal (com a tray) primeiro, depois os outros sem tray
  PRIMARY=$(polybar --list-monitors | grep primary | cut -d: -f1)
  [ -z "$PRIMARY" ] && PRIMARY=$(polybar --list-monitors | head -1 | cut -d: -f1)
  MONITOR=$PRIMARY polybar --reload main >/tmp/polybar-$PRIMARY.log 2>&1 &
  for m in $(polybar --list-monitors | cut -d: -f1); do
    [ "$m" = "$PRIMARY" ] && continue
    MONITOR=$m polybar --reload secondary >/tmp/polybar-$m.log 2>&1 &
  done
else
  polybar --reload main >/tmp/polybar.log 2>&1 &
fi
echo "Polybar lançada"
