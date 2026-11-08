#!/usr/bin/env python3
# Super+m: a janela com foco ocupa o espaço todo (tabbed); outra vez volta ao split.
# Sobe na árvore até ao primeiro contentor com 2+ janelas, ignorando contentores
# criados pelo split que só têm uma.
import json, subprocess

def msg(*args):
    return subprocess.run(["i3-msg", *args], capture_output=True, text=True).stdout

tree = json.loads(msg("-t", "get_tree"))

def path_to_focused(node, path):
    if node.get("focused"):
        return path + [node]
    for c in node["nodes"] + node["floating_nodes"]:
        p = path_to_focused(c, path + [node])
        if p:
            return p
    return None

path = path_to_focused(tree, []) or []
target = next((n for n in reversed(path[:-1])
               if n["type"] in ("con", "workspace") and len(n["nodes"]) >= 2), None)
if target:
    cid = target["id"]
    if target["layout"] in ("tabbed", "stacked"):
        prev = "splitv" if f"_mono_v_{cid}" in target.get("marks", []) else "splith"
        msg(f"[con_id={cid}] layout {prev}; [con_id={cid}] unmark _mono_v_{cid}")
    else:
        if target["layout"] == "splitv":
            msg(f"[con_id={cid}] mark --add _mono_v_{cid}")
        msg(f"[con_id={cid}] layout tabbed")
