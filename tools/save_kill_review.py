#!/usr/bin/env python3
"""Really kill the game while it is saving, many times, and look what is left.

A headless Godot saves a large sanctuary as fast as it can, announcing each
save once it is done, and is killed without warning at a random moment. A new
start must then find at least the last announced save, whole and writable.

Run: python tools/agent_session.py run --agent claude -- python tools/save_kill_review.py [rounds]
Desktop only; tools/android_playtest.py's force-stop is the phone's equivalent.
Uses its own file in user://, never a player's save.
"""
import pathlib
import random
import re
import subprocess
import sys
import threading
import time

ROOT = pathlib.Path(__file__).resolve().parents[1]
GODOT = ROOT / ".tools/godot/Godot_v4.5.2-stable_win64.exe"


def start(mode):
    return subprocess.Popen([str(GODOT), "--headless", "--path", str(ROOT), "--script", "tests/save_kill_worker.gd", "--", mode],
                            cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, encoding="utf8", errors="replace")


def main():
    rounds = int(sys.argv[1]) if len(sys.argv) > 1 else 30
    dice = random.Random(7)
    start("clean").communicate(timeout=60)
    announced, recovered, bad = 0, 0, []
    for turn in range(rounds):
        worker = start("write")
        lines = []
        reader = threading.Thread(target=lambda: lines.extend(worker.stdout), daemon=True)
        reader.start()
        began = time.time()
        while not any(line.startswith("SAVED") for line in list(lines)) and time.time() - began < 60:
            time.sleep(0.02)
        time.sleep(dice.uniform(0.0, 0.35))
        worker.kill()
        worker.wait(timeout=30)
        reader.join(timeout=10)
        saved = [int(match.group(1)) for match in (re.match(r"SAVED (\d+)", line) for line in lines) if match]
        if saved:
            announced = saved[-1]
        output, _ = start("read").communicate(timeout=60)
        found = re.search(r"FOUND (\d+) (\w+) (\d+)", output)
        if not found or found.group(2) != "ok" or found.group(3) != "60" or not announced <= int(found.group(1)) <= announced + 1:
            bad.append((turn, announced, found.group(0) if found else output[-400:]))
        elif "recovered" in output:
            recovered += 1
    start("clean").communicate(timeout=60)
    print(f"SAVE KILL REVIEW: {rounds} kills while saving, {announced} saves announced; {len(bad)} lost or damaged")
    for item in bad:
        print("  ", item)
    raise SystemExit(1 if bad else 0)


if __name__ == "__main__":
    main()
