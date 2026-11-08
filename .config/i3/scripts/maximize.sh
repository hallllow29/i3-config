#!/usr/bin/env bash
# Maximiza a janela focada na área do workspace (polybar continua visível).
# Carregar outra vez devolve-a ao split.
GAP=0
read -r floating marked <<<"$(i3-msg -t get_tree | python3 -c '
import json,sys
def find(n):
    if n.get("focused"): return n
    for c in n.get("nodes",[])+n.get("floating_nodes",[]):
        r=find(c)
        if r: return r
f=find(json.load(sys.stdin)) or {}
print(f.get("floating","").endswith("_on"), "max" in f.get("marks",[]))')"

if [ "$marked" = "True" ]; then
  i3-msg 'unmark max; floating disable' >/dev/null
else
  read -r x y w h <<<"$(i3-msg -t get_workspaces | python3 -c '
import json,sys
r=[w for w in json.load(sys.stdin) if w["focused"]][0]["rect"]
print(r["x"],r["y"],r["width"],r["height"])')"
  i3-msg "mark --add max; floating enable; resize set $((w-2*GAP)) px $((h-2*GAP)) px; move position $((x+GAP)) px $((y+GAP)) px" >/dev/null
fi
