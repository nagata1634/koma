# SPDX-FileCopyrightText: 2026 nagata1634
# SPDX-License-Identifier: MIT
import itertools, random
from roles import decide, usable
def o(name, x, tall=False, **k):
    return {"name": name, "enabled": True, "connected": True, "priority": 1, "x": x, "y": 0, "width": 1440 if tall else 2560, "height": 2560 if tall else 1440, **k}
E, A, B = o("eDP-1", 0), o("DP-7", 1920), o("DP-8", 3889, True)
S8, S7 = {"name": "DP-8", "tall": True}, {"name": "DP-7", "tall": False}
def order(outs, saved): return decide(outs, saved)["order"]
assert order([A, B], S8) == ["DP-7", "DP-8"]
assert order([E, A, B], S8) == ["DP-7", "DP-8", "eDP-1"]
assert order([E, A, B], S7) == ["DP-8", "DP-7", "eDP-1"]           # DP-7 固定
assert order([E, A], S8) == ["DP-7", "eDP-1"]                       # 固定先が無い → 本体
assert order([o("DP-1", 0), o("DP-2", 2560)], S8) == ["DP-2", "DP-1"]  # 本体も無い → 左の外付け
assert order([E], S8) == ["eDP-1"] and decide([E], S8)["single"]
assert decide([], S8)["action"] == "none" and decide([o(f"DP-{i}", i) for i in range(11)], S8)["action"] == "none"
assert decide([A, {**B, "width": 2560, "height": 1440}], S8)["action"] == "order"   # 縦が無ければ左の外付けへ
D5, D6 = {**A, "name": "DP-5"}, {**B, "name": "DP-6"}
assert order([E, D5, D6], S8) == ["DP-5", "DP-6", "eDP-1"]                          # 抜き差しで名前が変わっても縦を選ぶ
assert order([E, {**A, "name": "DP-8"}, {**B, "name": "DP-7"}], S8) == ["DP-8", "DP-7", "eDP-1"]  # 名前が入れ替わっても縦
assert decide([o("DP-1", 0, True), o("DP-2", 9, True)], S8)["action"] == "hold"     # 縦が 2 枚で名前も違う
assert order([E, A, B], {"name": "eDP-1", "tall": False})[1] == "eDP-1"
assert order([A, B, o("DP-9", 9, mirror=True), {**E, "enabled": False}], S8) == ["DP-7", "DP-8"]  # ミラー・無効は数えない
assert order([o("DP-5", 0, True), o("DP-8", 1440, True), o("DP-6", 2880, True)], S8) == ["DP-5", "DP-8", "DP-6"]  # 縦だけ 3 枚
assert decide([A, B], None)["action"] == "none"                    # 覚えていなければ変えない
random.seed(1)
for n in range(0, 13):
    for _ in range(300):
        outs = [o(("eDP-1" if i == 0 and random.random() < .5 else f"DP-{i}"), random.randrange(9000), random.random() < .4, **({"mirror": True} if random.random() < .1 else {})) for i in range(n)]
        saved = random.choice([None, S8, S7, {"name": "DP-1", "tall": random.random() < .5}])
        d, u = decide(outs, saved), usable(outs)
        if d["action"] == "order":
            assert sorted(d["order"]) == sorted(x["name"] for x in u)
            assert decide(random.sample(outs, len(outs)), saved)["order"] == d["order"] or len({(x["x"], x["y"], x["name"]) for x in u}) < len(u)
            same = [x for x in u if saved and not x["name"].startswith("eDP") and (x["height"] > x["width"]) == saved["tall"]]
            if len(u) > 1 and len(same) == 1: assert d["order"][1] == same[0]["name"]
            if any(x["name"] == "eDP-1" for x in u) and len(u) > 1 and d["order"][1] != "eDP-1": assert d["order"][-1] == "eDP-1" or len(u) == 2
        assert (d["action"] == "none") == (len(u) == 0 or len(u) > 10 or (len(u) > 1 and not saved))
print("全部合格")
