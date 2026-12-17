#!/usr/bin/env bash
# Lock screen with a wallpaper (default: ~/.config/i3/lockscreen.jpg).
# i3lock only takes a PNG the size of the whole X screen, so this builds one
# with the image fitted to every monitor, and caches it per monitor layout.
# Extra args go to i3lock (xss-lock passes -n).
IMG=${LOCK_IMAGE:-$HOME/.config/i3/lockscreen.jpg}
CACHE=${XDG_CACHE_HOME:-$HOME/.cache}/lockscreen
mkdir -p "$CACHE"

screen=$(xrandr --query | awk '/^Screen 0/{print $8 "x" $10}' | tr -d ,)
monitors=$(xrandr --query | grep -oE ' connected( primary)? [0-9]+x[0-9]+\+[0-9]+\+[0-9]+' | awk '{print $NF}')
key=$(printf '%s %s %s' "$screen" "$monitors" "$(stat -c %Y "$IMG" 2>/dev/null)" | md5sum | cut -c1-12)
out="$CACHE/$key.png"

if [ ! -f "$out" ] && [ -f "$IMG" ] && command -v magick >/dev/null; then
  args=(-size "$screen" xc:'#0b0e13')
  for m in $monitors; do                       # m = WxH+X+Y
    geo=${m%%+*}; pos=${m#"$geo"}
    args+=( \( "$IMG" -resize "${geo}^" -gravity center -extent "$geo" \) -gravity northwest -geometry "$pos" -composite )
  done
  # slightly darker, so the unlock ring stands out
  magick "${args[@]}" -fill '#0b0e13' -colorize 25% -depth 8 "$out.tmp.png" && mv "$out.tmp.png" "$out"
  find "$CACHE" -name '*.png' ! -name "$key.png" -delete 2>/dev/null
fi

if [ -f "$out" ]; then
  exec i3lock -e -f -i "$out" "$@"
else
  exec i3lock -e -f -c 0b0e13 "$@"
fi
