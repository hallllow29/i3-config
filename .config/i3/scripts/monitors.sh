#!/usr/bin/env bash
# HDMI-2 à esquerda | HDMI-1 à direita, principal — sempre na taxa máxima disponível.
# Também usado pelo LightDM (display-setup-script) para o greeter já arrancar a max Hz.

[ -f ~/.config/dotfiles/local.env ] && . ~/.config/dotfiles/local.env
LEFT=${MONITOR_LEFT:-HDMI-2}
RIGHT=${MONITOR_RIGHT:-HDMI-1}
MODE=${MONITOR_MODE:-1920x1080}

# only for the dual-monitor setup: do nothing if both outputs aren't connected
connected=$(xrandr --query | awk '$2 == "connected" {print $1}')
grep -qx "$LEFT" <<<"$connected" && grep -qx "$RIGHT" <<<"$connected" || exit 0

# maior refresh rate disponível para $MODE num output
max_rate() {
  xrandr --query | awk -v out="$1" -v mode="$MODE" '
    $1 == out { inside = 1; next }
    inside && /^[^ ]/ { exit }
    inside && $1 == mode {
      for (i = 2; i <= NF; i++) { r = $i; gsub(/[*+]/, "", r); if (r + 0 > max) max = r + 0 }
      exit
    }
    END { if (max) printf "%.2f\n", max }'
}

current_rate() {
  xrandr --query | awk -v out="$1" '
    $1 == out { inside = 1; next }
    inside && /^[^ ]/ { exit }
    inside { for (i = 2; i <= NF; i++) if ($i ~ /\*/) { r = $i; gsub(/[*+]/, "", r); print r; exit } }'
}

# os outputs às vezes ainda não estão prontos logo no arranque: tenta até ~10s
for _ in $(seq 20); do
  lr=$(max_rate "$LEFT"); rr=$(max_rate "$RIGHT")
  if [ -n "$lr" ] && [ -n "$rr" ]; then
    xrandr \
      --output "$LEFT"  --mode "$MODE" --rate "$lr" --pos 0x0 \
      --output "$RIGHT" --mode "$MODE" --rate "$rr" --pos 1920x0 --primary
    [ "$(current_rate "$LEFT")" = "$lr" ] && [ "$(current_rate "$RIGHT")" = "$rr" ] && exit 0
  fi
  sleep 0.5
done
exit 0  # nunca bloquear o LightDM
