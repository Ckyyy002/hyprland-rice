#!/usr/bin/env python3
"""Put the saved Shima settings and colours back after a Ryoku update.

Usage: restore_shima.py [--write] [iris|colours|sections|all]   (default: dry run, all)

Writes shima-settings/inir.json > iris and colours.json > themePalette through the
ryoku-shell daemon (`settings.patch`, the call the Hub uses). Run it by hand after an
update; --dry lists what differs and writes nothing.
shortcut: paths are the old release's (themePalette); an update that renames them needs this updated.
"""
import json, os, socket, sys

home = os.path.expanduser("~")
here = os.path.dirname(os.path.abspath(__file__)) + "/shima-settings/"
args = sys.argv[1:]
write = "--write" in args
what = next((a for a in args if a in ("iris", "colours", "sections", "all")), "all")
saved = {"inir.iris": json.load(open(here + "inir.json"))["iris"],
         "themePalette": json.load(open(here + "colours.json"))["themePalette"]}
# Every other shell.json section (dock, bars, frameBars, qsbar, ...). Not theme/themePalette:
# the theme keys differ between Ryoku releases. weatherLocation is personal and never saved.
full = json.load(open(here + "../ryoku-config/shell.json"))
sections = {k: v for k, v in full.items() if k not in ("inir", "theme", "themePalette", "weatherLocation")}
saved.update(sections)
want = {"iris": ["inir.iris"], "colours": ["themePalette"], "sections": list(sections), "all": list(saved)}[what]
now = json.load(open(home + "/.config/ryoku/shell.json"))

def lookup(path):
    node = now
    for seg in path.split("."):
        node = node.get(seg) if isinstance(node, dict) else None
    return node

def flat(o, p=""):
    if isinstance(o, dict):
        r = {}
        for k, v in o.items(): r.update(flat(v, p + "." + k))
        return r
    return {p: o}

def patch(path, value):
    s = socket.socket(socket.AF_UNIX); s.settimeout(5)
    s.connect(os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}") + "/ryoku-shell.sock")
    s.sendall(("call settings.patch " + json.dumps({"path": path, "value": value, "id": "rs"}) + "\n").encode())
    return json.loads(s.recv(4096).decode().splitlines()[0]).get("ok") is True

for path in want:
    a, b = flat(saved[path]), flat(lookup(path) or {})
    diff = [k for k in sorted(set(a) | set(b)) if a.get(k, "<absent>") != b.get(k, "<absent>")]
    print(f"{path}: {len(diff)} value(s) differ from the saved ones")
    for k in diff[:15]: print("   ", k, "| saved:", a.get(k, "<absent>"), "| now:", b.get(k, "<absent>"))
    if write and diff:
        print("   restored" if patch(path, saved[path]) else "   ryoku-shell refused")
if not write: print("dry run: nothing written (add --write)")
