#!/usr/bin/env python3
# Super+u: tira todos os splits do workspace e põe as janelas lado a lado.
# Uso manual: unsplit.py [nome_do_workspace]
#
# Move as janelas para um workspace temporário, sai do original (vazio e
# invisível, o i3 apaga-o) e devolve-as: o workspace volta a nascer limpo.
import json, subprocess, sys

def msg(*args):
    return subprocess.run(["i3-msg", *args], capture_output=True, text=True).stdout

def windows(node):
    if node.get("window"):
        yield node
    for c in node["nodes"]:
        yield from windows(c)

def find_ws(node, name):
    if node["type"] == "workspace" and node["name"] == name:
        return node
    for c in node["nodes"]:
        r = find_ws(c, name)
        if r:
            return r

if len(sys.argv) > 1:
    name = sys.argv[1]
else:
    name = next(w["name"] for w in json.loads(msg("-t", "get_workspaces")) if w["focused"])

ws = find_ws(json.loads(msg("-t", "get_tree")), name)
wins = list(windows(ws)) if ws else []
if not wins:
    sys.exit()
focus = next((w["id"] for w in wins if w["focused"]), wins[0]["id"])

cmds  = [f"workspace {name}"]
cmds += [f"[con_id={w['id']}] move container to workspace unsplit-tmp" for w in wins]
cmds += ["workspace unsplit-tmp"]
cmds += [f"[con_id={w['id']}] move container to workspace {name}" for w in wins]
cmds += [f"workspace {name}", f"[con_id={focus}] focus"]
msg("; ".join(cmds))
