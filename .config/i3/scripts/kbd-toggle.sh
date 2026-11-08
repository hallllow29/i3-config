#!/usr/bin/env bash
# alterna o layout entre EN (us altgr-intl, AltGr+, = ç) e PT
if setxkbmap -query | grep -q '^layout:.*pt'; then
    setxkbmap -layout us -variant altgr-intl
    name="EN"
else
    setxkbmap -layout pt
    name="PT"
fi
pkill -USR1 -x i3status   # força a barra a atualizar já
notify-send -t 800 "Teclado: $name" 2>/dev/null
