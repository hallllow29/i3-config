#!/usr/bin/env bash
# Instala os dotfiles do i3 (faz backup das configs existentes primeiro)
set -e
cd "$(dirname "$0")"
TS=$(date +%Y%m%d-%H%M%S)
for d in i3 i3status polybar picom rofi dunst kitty; do
  [ -e ~/.config/$d ] && mv ~/.config/$d ~/.config/$d.bak.$TS && echo "backup: ~/.config/$d.bak.$TS"
  cp -a .config/$d ~/.config/
done
echo "Feito. Recarrega o i3 com Super+Shift+r."
