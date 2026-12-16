# SPDX-License-Identifier: GPL-3.0-or-later
"""Shows what each connected controller sends (buttons and axes), to check the mapping.
Ends when every button, the 4 directions and both sticks (all the way) were used on every controller.
Usage: python3 test-controller.py [seconds]   (default 120)
"""
import glob, os, select, struct, sys, time

NAMES = {0x130: "Cross", 0x131: "Circle", 0x133: "Triangle", 0x134: "Square", 0x136: "L1", 0x137: "R1",
         0x138: "L2", 0x139: "R2", 0x13a: "Share", 0x13b: "Options", 0x13c: "PS", 0x13d: "L3", 0x13e: "R3"}
AXES = {0: "left-X", 1: "left-Y", 2: "L2-analog", 3: "right-X", 4: "right-Y", 5: "R2-analog", 16: "dpad-X", 17: "dpad-Y"}
FMT = "LLHHi"
SIZE = struct.calcsize(FMT)

def device_name(ev):
    return open(f"/sys/class/input/{os.path.basename(ev)}/device/name").read().strip()

def uniq(ev):
    try:
        return open(f"/sys/class/input/{os.path.basename(ev)}/device/uniq").read().strip()
    except OSError:
        return ""

limit = float(sys.argv[1]) if len(sys.argv) > 1 else 120
devs = {}
for ev in sorted(glob.glob("/dev/input/event*")):
    n = device_name(ev)
    if n.endswith("Motion Sensors") or n.endswith("Touchpad"):
        continue
    if "controller" in n.lower() or "gamepad" in n.lower():
        devs[os.open(ev, os.O_RDONLY | os.O_NONBLOCK)] = (ev, n, uniq(ev))
if not devs:
    sys.exit("no controller connected")
for fd, (ev, n, u) in devs.items():
    print(f"{ev}: {n} {u}", flush=True)
seen = {fd: set() for fd in devs}
span = {fd: {} for fd in devs}
end = time.time() + limit
def complete(fd):
    f = span[fd]
    return (len(seen[fd]) == len(NAMES) and f.get(16) == (-1, 1) and f.get(17) == (-1, 1)
            and all(c in f and f[c][0] < 30 and f[c][1] > 225 for c in (0, 1, 3, 4)))

while time.time() < end and not all(complete(fd) for fd in devs):
    ready, _, _ = select.select(list(devs), [], [], 1)
    for fd in ready:
        try:
            data = os.read(fd, SIZE * 64)
        except OSError:
            continue
        for i in range(0, len(data) - SIZE + 1, SIZE):
            _, _, kind, code, val = struct.unpack_from(FMT, data, i)
            if kind == 1 and val == 1:
                name = NAMES.get(code, hex(code))
                if name not in seen[fd]:
                    seen[fd].add(name)
                    print(f"  controller {devs[fd][2][-5:]}: button {name}", flush=True)
            elif kind == 3:
                lo, hi = span[fd].get(code, (val, val))
                span[fd][code] = (min(lo, val), max(hi, val))
for fd, (ev, n, u) in devs.items():
    print(f"\n{n} {u}")
    print("  buttons:", ", ".join(sorted(seen[fd])) or "none")
    missing = [v for v in NAMES.values() if v not in seen[fd]]
    print("  not pressed:", ", ".join(missing) or "none")
    for code, (lo, hi) in sorted(span[fd].items()):
        print(f"  axis {AXES.get(code, code)}: {lo} .. {hi}")
