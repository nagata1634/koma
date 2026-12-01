import random
import watch
def o(n, p, x=0, tall=False, **k): return {"name": n, "enabled": True, "connected": True, "priority": p, "x": x, "y": 0, "width": 1000 if tall else 2000, "height": 2000 if tall else 1000, **k}
class World:
    def __init__(s, outs, saved=("DP-8", True)):
        s.t, s.outs, s.lock, s.said, s.applied, s.fight, s.broken = 0.0, outs, False, [], [], False, False
        s.saved = {"name": saved[0], "tall": saved[1]} if saved else None
        s.w = watch.Watcher(lambda: s.t, s.read, lambda: s.saved, lambda: s.lock, s.apply, s.said.append)
    def read(s):
        if s.broken: raise OSError()
        return [dict(x) for x in s.outs]
    def apply(s, order):
        s.applied.append((s.t, order))
        if not s.fight:
            for x in s.outs: x["priority"] = order.index(x["name"]) + 1 if x["name"] in order else 0
    def run(s, sec):
        end = s.t + sec
        while s.t < end:
            at = s.w.step(); s.t = end if at is None else min(end, max(s.t + .1, at))
A = lambda: [o("eDP-1", 1), o("DP-7", 2, 1920), o("DP-8", 3, 3889, True)]
w = World(A()); w.run(29); assert not w.applied                      # 起動後 30 秒は待つ
w.run(60); assert [x[1] for x in w.applied] == [["DP-7", "DP-8", "eDP-1"]] and w.w.step() is None   # 1 回で直り、眠る
w.outs = [o("DP-7", 1), o("DP-8", 2, 1, True)]; w.w.event("screens"); w.run(60); assert len(w.applied) == 1   # 正しければ触らない
w.lock = True; w.outs = A(); w.w.event("screens"); w.run(300); assert len(w.applied) == 1   # ロック中は触らない
w.lock = False; w.w.event("unlock"); t = w.t; w.run(60); assert len(w.applied) == 2 and w.applied[1][0] - t >= 10   # 解除 5 秒後＋5 秒安定
w = World(A()); w.run(40); n = len(w.applied); w.fight = True; w.outs = A()
for _ in range(20): w.w.event("screens"); w.run(30)
assert len(w.applied) <= 3 and w.w.stopped, w.applied              # 取り合いになったら止まる
w = World(A()); w.run(31)
for i in range(6): w.outs[1]["x"] += 1; w.w.event("screens"); w.run(3)
assert not w.applied; w.run(20); assert len(w.applied) == 1         # 落ち着くまで待つ
w = World(A(), None); w.run(100); assert not w.applied and len(w.said) == 1; w.w.event("screens"); w.run(60); assert len(w.said) == 1
w = World(A()); w.broken = True; w.run(100); assert not w.applied and w.w.step() is not None; w.broken = False; w.run(100); assert len(w.applied) == 1
random.seed(2)
for _ in range(400):                                               # でたらめに抜き差ししても、落ち着けば正しい順か、止まっているか
    w = World([])
    for _ in range(random.randrange(1, 6)):
        w.lock = random.random() < .2
        names = random.sample(["eDP-1", "DP-7", "DP-8", "DP-9", "DP-10"], random.randrange(0, 6))
        w.outs = [o(n, i + 1, random.randrange(5000), n == "DP-8") for i, n in enumerate(names)]; w.w.event("screens"); w.run(random.choice([1, 7, 700]))
    w.lock = False; w.w.event("unlock"); w.run(900)
    d = watch.roles.decide(w.outs, w.saved)
    assert w.w.stopped or d["action"] != "order" or watch.roles.current(w.outs) == d["order"], (w.outs, d)
print("見張りも合格")
