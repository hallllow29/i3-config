#!/usr/bin/env bash
# VPN IP (tun0 by default; set VPN_IF to change). --copy puts it in the clipboard.
IF="${VPN_IF:-tun0}"
IP=$(ip -4 -o addr show dev "$IF" 2>/dev/null | awk '{print $4}' | cut -d/ -f1)

if [ "$1" = "--copy" ]; then
  if [ -n "$IP" ]; then
    printf '%s' "$IP" | xclip -selection clipboard
    notify-send -i network-vpn "VPN" "IP $IP copied"
  else
    notify-send -i network-vpn "VPN" "No VPN up ($IF)"
  fi
  exit 0
fi

if [ -n "$IP" ]; then
  echo "%{F#8aa4c8}󰖂%{F-} $IP"
else
  echo ""   # hidden when the VPN is down
fi
