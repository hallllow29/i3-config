#!/usr/bin/env bash
# Current pentest target (set with: target <ip>). Left click copies, right click clears.
F="${XDG_CACHE_HOME:-$HOME/.cache}/pentest-target"
case "$1" in
  --copy)  [ -s "$F" ] && tr -d '\n' <"$F" | xclip -selection clipboard && notify-send -i edit-copy "Target" "$(cat "$F") copied"; exit 0 ;;
  --clear) rm -f "$F"; exit 0 ;;
esac
if [ -s "$F" ]; then
  echo "%{F#e0823d}%{F-} $(head -c 40 "$F")"
else
  echo ""   # hidden when no target is set
fi
