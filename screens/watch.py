#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 nagata1634
# SPDX-License-Identifier: MIT
"""画面の増減を見張り、優先順が違えば直す。はじめは何も変えず、するつもりのことを言うだけ（--apply で変える）。
合図（KScreen の変化・ロックの解除・スリープからの復帰）が来たときだけ動き、ふだんは眠っている。
  watch.py            見張る（変えない）
  watch.py --apply    見張って、優先順だけを直す
  watch.py --once     1 回だけ判定する
"""
import os
import queue
import subprocess
import sys
import threading
import time

import roles

STABLE = 5      # 同じ構成がこれだけ続いたら採用（秒）
BOOT_WAIT = 30  # 起動直後は待つ
UNLOCK_WAIT = 5
WINDOW, LIMIT = 600, 3  # 10 分に 3 回まで。超えたら止まる


class Watcher:
    """時計・画面・ロック・変更の仕方は外から渡す（試験のため）。step() は「次に見る時刻」か None（合図まで眠る）を返す"""

    def __init__(self, now, read, saved, locked, apply, say):
        self.now, self.read, self.saved, self.locked, self.apply, self.say = now, read, saved, locked, apply, say
        self.not_before = now() + BOOT_WAIT
        self.pending = True
        self.seen, self.since = None, 0
        self.changes, self.stopped = [], False
        self.told = None

    def event(self, name):
        self.pending = True
        if name in ("unlock", "resume"):
            self.not_before = max(self.not_before, self.now() + UNLOCK_WAIT)

    def step(self):
        if self.stopped or not self.pending:
            return None
        t = self.now()
        if t < self.not_before:
            return self.not_before
        if self.locked():
            return None  # 解除の合図で起きる（pending は残る）
        try:
            outs = self.read()
        except Exception as e:
            self.say(f"画面を読めません: {type(e).__name__}")
            return t + 30
        sign = tuple(sorted((o["name"], o["enabled"], o["connected"], o["x"], o["y"], o["width"], o["height"], o["priority"]) for o in outs))
        if sign != self.seen:
            self.seen, self.since = sign, t
            return t + STABLE
        if t - self.since < STABLE:
            return self.since + STABLE
        self.pending = False
        d = roles.decide(outs, self.saved())
        if d["action"] != "order":
            if d != self.told:
                self.say(f"何もしない: {d['why']}")
            self.told = d
            return None
        if d["order"] == roles.current(outs):
            return None
        self.changes = [c for c in self.changes if t - c < WINDOW]
        if len(self.changes) >= LIMIT:
            self.stopped = True
            self.say("短い間に何度も直したので止まります（ほかの何かと取り合っているかもしれない）")
            return None
        self.changes.append(t)
        self.say(" → ".join(roles.current(outs)) + " を " + " → ".join(d["order"]) + f" に（{d['why']}）")
        self.apply(d["order"])
        self.pending, self.seen = True, None  # 変えた後の姿をもう一度確かめる
        return t + STABLE


def is_locked():
    try:
        out = subprocess.run(["busctl", "--user", "call", "org.freedesktop.ScreenSaver", "/ScreenSaver", "org.freedesktop.ScreenSaver", "GetActive"], capture_output=True, text=True, timeout=5)
        return out.stdout.strip() != "b false"  # 分からないときはロック中とみなし、触らない
    except (OSError, subprocess.TimeoutExpired):
        return True


def apply_order(order):
    subprocess.run(["kscreen-doctor", *[f"output.{n}.priority.{i}" for i, n in enumerate(order, 1)]], timeout=20, check=False)


def listen(events, args, pick):
    while True:
        p = subprocess.Popen(["gdbus", "monitor", *args], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
        for line in p.stdout:
            name = pick(line)
            if name:
                events.put(name)
        p.wait()
        time.sleep(10)


def main():
    really = "--apply" in sys.argv
    say = lambda text: print(text, flush=True)
    def apply(order):
        if really:
            apply_order(order)
        else:
            say("（変えません。--apply で変えます）")
    w = Watcher(time.monotonic, roles.read_outputs, roles.load_saved, is_locked, apply, say)
    if not really:
        # 変えないので、確かめ直しで同じことを言い続けないように 1 回で眠る
        old = w.apply
        w.apply = lambda order: (old(order), setattr(w, "quiet", True))
    events = queue.Queue()
    if "--once" in sys.argv:
        w.not_before = 0
        end = time.monotonic() + 12
        while time.monotonic() < end and w.pending and not getattr(w, "quiet", False):
            at = w.step()
            if at is None:
                break
            time.sleep(max(0.1, at - time.monotonic()))
        say("終わり")
        return
    for args, pick in (
        (["--session", "--dest", "org.kde.KScreen"], lambda l: "screens" if "configChanged" in l else None),
        (["--session", "--dest", "org.freedesktop.ScreenSaver"], lambda l: "unlock" if "ActiveChanged" in l and "false" in l else None),
        (["--system", "--dest", "org.freedesktop.login1", "--object-path", "/org/freedesktop/login1"], lambda l: "resume" if "PrepareForSleep" in l and "false" in l else None),
    ):
        threading.Thread(target=listen, args=(events, args, pick), daemon=True).start()
    at = w.step()
    while True:
        wait = None if at is None or getattr(w, "quiet", False) else max(0.1, at - time.monotonic())
        try:
            w.event(events.get(timeout=wait))
            w.quiet = False
        except queue.Empty:
            pass
        at = w.step()


if __name__ == "__main__":
    main()
