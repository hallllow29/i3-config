#!/usr/bin/env bash
# Running docker containers (empty output when none, so the module hides)
n=$(docker ps -q 2>/dev/null | wc -l)
[ "$n" -gt 0 ] && echo "%{F#5b6573}󰡨%{F-} $n" || echo ""
