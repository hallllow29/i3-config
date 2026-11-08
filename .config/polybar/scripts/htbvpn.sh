#!/usr/bin/env bash
# IP da tun0 (VPN HackTheBox). --copy copia para o clipboard.
LOCK=$(printf '')
IP=$(ip -4 -o addr show dev tun0 2>/dev/null | awk '{print $4}' | cut -d/ -f1)

if [ "$1" = "--copy" ]; then
  if [ -n "$IP" ]; then
    printf '%s' "$IP" | xclip -selection clipboard
    notify-send -i network-vpn "HTB VPN" "IP $IP copiado para o clipboard"
  else
    notify-send -i network-vpn "HTB VPN" "Sem VPN ligada (tun0)"
  fi
  exit 0
fi

if [ -n "$IP" ]; then
  echo "%{F#f7768e}$LOCK htb%{F-} $IP"
else
  echo "%{F#565f89}$LOCK htb off%{F-}"
fi
