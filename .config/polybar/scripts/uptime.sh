#!/usr/bin/env bash
# compact uptime: "up 3h12m"
s=$(cut -d. -f1 /proc/uptime); d=$((s/86400)); h=$((s%86400/3600)); m=$((s%3600/60))
out="${m}m"; [ $h -gt 0 ] && out="${h}h$out"; [ $d -gt 0 ] && out="${d}d$out"
echo "%{F#5b6573}up%{F-} $out"
