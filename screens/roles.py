#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 nagata1634
# SPDX-License-Identifier: MIT
"""どの画面を何番にするかを決める（判定だけ。画面は変えない）。
  roles.py            今の構成での判定を出す（何も変えない）
  roles.py save       ウィジェットの画面（今の番号 1、1 枚なら番号 0）を覚える
番号 0＝主画面、番号 1＝ウィジェット。向きと名前で覚える（外付け 2 枚は EDID が同じで、名前は抜き差しで変わるため、向きが先）。
"""
import json
import os
import subprocess
import sys

SAVED = os.path.join(os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config"), "koma", "screens.json")
INTERNAL = ("eDP", "LVDS", "DSI")
MAX = 10


def is_internal(o):
    return o["name"].startswith(INTERNAL)


def is_tall(o):
    return o["height"] > o["width"]


def usable(outputs):
    return [o for o in outputs if o["enabled"] and o["connected"] and not o.get("mirror")]


def decide(outputs, saved):
    """→ {"action": "none|hold|order", "order": [名前…], "why": 文}。order のときだけ優先順を直してよい"""
    use = sorted(usable(outputs), key=lambda o: (o["x"], o["y"], o["name"]))
    n = len(use)
    if n == 0 or n > MAX:
        return {"action": "none", "order": [], "why": f"{n} 枚なので何もしない"}
    if n == 1:
        return {"action": "order", "order": [use[0]["name"]], "why": "1 枚だけ", "single": True}
    if not saved:
        return {"action": "none", "order": [], "why": "ウィジェットの画面をまだ覚えていない（save）"}
    # 外付けの名前（DP-7 など）は抜き差しで変わる。外付けは向きで探し、同じ向きが何枚もあるときだけ名前で選ぶ
    home = None
    if is_internal(saved):
        home = next((o for o in use if o["name"] == saved["name"]), None)
    else:
        same = [o for o in use if not is_internal(o) and is_tall(o) == saved["tall"]]
        home = same[0] if len(same) == 1 else next((o for o in same if o["name"] == saved["name"]), None)
        if not home and len(same) > 1:
            return {"action": "hold", "order": [], "why": "同じ向きの外付けが何枚もあり、名前も変わっていて見分けられない"}
    why = "覚えた画面"
    if not home:
        # 固定先がつながっていない: 本体 → 左の外付け。主画面にする 1 枚は残す
        home = next((o for o in use if is_internal(o)), None)
        why = "覚えた画面が無いので本体" if home else "覚えた画面も本体も無いので左の外付け"
        if not home:
            home = use[0]
    rest = [o for o in use if o is not home]
    main = min(rest, key=lambda o: (is_internal(o), is_tall(o), o["x"], o["y"], o["name"]))
    others = sorted((o for o in rest if o is not main), key=lambda o: (is_internal(o), o["x"], o["y"], o["name"]))
    return {"action": "order", "order": [o["name"] for o in [main, home, *others]], "why": why, "single": False}


def current(outputs):
    return [o["name"] for o in sorted(usable(outputs), key=lambda o: o["priority"])]


def read_outputs():
    data = json.loads(subprocess.check_output(["kscreen-doctor", "-j"], timeout=15))
    out = []
    for o in data["outputs"]:
        size = o.get("size") or {}
        out.append({"name": o["name"], "enabled": bool(o["enabled"]), "connected": bool(o["connected"]), "priority": o.get("priority", 0),
                    "x": (o.get("pos") or {}).get("x", 0), "y": (o.get("pos") or {}).get("y", 0),
                    "width": size.get("width", 0), "height": size.get("height", 0), "mirror": bool(o.get("replicationSource"))})
    return out


def load_saved():
    try:
        with open(SAVED) as f:
            d = json.load(f)["widgets"]
        return {"name": str(d["name"]), "tall": bool(d["tall"])}
    except (OSError, ValueError, KeyError, TypeError):
        return None


def main():
    outs = read_outputs()
    if sys.argv[1:] == ["save"]:
        now = current(outs)
        if not now:
            sys.exit("画面がありません")
        name = now[1] if len(now) > 1 else now[0]
        o = next(o for o in outs if o["name"] == name)
        os.makedirs(os.path.dirname(SAVED), exist_ok=True)
        with open(SAVED + ".tmp", "w") as f:
            json.dump({"widgets": {"name": name, "tall": is_tall(o)}}, f)
        os.replace(SAVED + ".tmp", SAVED)
        print(f"ウィジェットの画面を覚えました: {name}（{'縦' if is_tall(o) else '横'}）")
        return
    d = decide(outs, load_saved())
    print("今の順 ", " → ".join(current(outs)))
    print("判定   ", d["action"], " → ".join(d["order"]), f"（{d['why']}）")
    if d["action"] == "order":
        print("変更   ", "不要" if d["order"] == current(outs) else "必要（このプログラムは変えません）")


if __name__ == "__main__":
    main()
