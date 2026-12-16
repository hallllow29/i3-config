#!/usr/bin/env bash
# Keyboard layout. Set in ~/.config/dotfiles/local.env (written by install.sh):
#   KB_LAYOUT="pt,us"  KB_VARIANT=",altgr-intl"  KB_OPTIONS="grp:alt_shift_toggle"
# Alt+Shift (or clicking the keyboard module in polybar) switches between them.
[ -f ~/.config/dotfiles/local.env ] && . ~/.config/dotfiles/local.env
if [ -z "$KB_LAYOUT" ]; then                       # fall back to the system layout
  . /etc/default/keyboard 2>/dev/null
  KB_LAYOUT=${XKBLAYOUT:-us}; KB_VARIANT=$XKBVARIANT
fi
setxkbmap -option ''
setxkbmap -layout "$KB_LAYOUT" -variant "${KB_VARIANT:-}" -option "${KB_OPTIONS:-grp:alt_shift_toggle}"
