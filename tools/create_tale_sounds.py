"""Original sounds for Hex's stone, made from nothing but sine waves.

    python tools/create_tale_sounds.py

Seven short files in assets/audio/tales: the stone's own note and the six
things it does (docs/tales/HEX_A_MOST_REMARKABLE_ACCIDENT.md, "Phenomena").
No samples, recordings or third-party material. The same input always gives
the same files.
"""
import math
from pathlib import Path
import struct
import wave

RATE = 32000
OUT = Path(__file__).resolve().parents[1] / "assets/audio/tales"

# How a note is made: (multiple of its pitch, how loud, how quickly it goes).
BELL = [(1.0, 0.78, 1.0), (2.0, 0.14, 2.4), (3.01, 0.06, 4.5)]
HOLLOW = [(1.0, 0.70, 1.0), (2.76, 0.16, 1.9), (5.40, 0.05, 3.6), (0.5, 0.18, 0.8)]
GLASS = [(1.0, 0.72, 1.0), (2.32, 0.15, 1.7), (4.25, 0.07, 3.2)]
WARM = [(1.0, 0.72, 1.0), (2.0, 0.26, 1.2), (3.0, 0.08, 1.8), (1.004, 0.30, 1.0)]
WATER = [(1.0, 0.86, 1.0), (2.0, 0.06, 2.6)]


def note(semitones, base=440.0):
    return base * 2 ** (semitones / 12)


# name: length, peak, [(when, pitch, how long it rings, how loud, how it is
# made, how slowly it begins, how much the pitch leans at the start)]
SOUNDS = {
    "stone": (1.9, 0.14, [(0.0, note(14), 0.62, 1.0, GLASS, 0.004, 0.0)]),
    "lantern_bell": (2.4, 0.15, [(0.0, note(-5), 0.85, 1.0, HOLLOW, 0.018, 0.0)]),
    "spark_chimes": (2.0, 0.14, [(0.0, note(15), 0.36, 1.0, GLASS, 0.003, 0.0), (0.13, note(22), 0.34, 0.8, GLASS, 0.003, 0.0), (0.29, note(19), 0.34, 0.9, GLASS, 0.003, 0.0),
                                 (0.41, note(27), 0.30, 0.6, GLASS, 0.003, 0.0), (0.66, note(24), 0.42, 0.7, GLASS, 0.003, 0.0)]),
    "hearth_note": (2.6, 0.17, [(0.0, note(-17), 1.0, 1.0, WARM, 0.16, 0.0), (0.05, note(-10), 0.9, 0.42, WARM, 0.22, 0.0)]),
    "moon_echo": (3.0, 0.14, [(0.0, note(10), 0.55, 1.0, BELL, 0.005, 0.0), (0.62, note(10), 0.60, 0.40, BELL, 0.03, 0.0), (1.24, note(10), 0.65, 0.16, BELL, 0.06, 0.0)]),
    "water_trill": (1.9, 0.14, [(0.00, note(7), 0.20, 0.8, WATER, 0.012, -1.2), (0.11, note(9), 0.20, 0.85, WATER, 0.012, -1.2), (0.22, note(7), 0.20, 0.9, WATER, 0.012, -1.2),
                                (0.33, note(9), 0.22, 0.95, WATER, 0.012, -1.2), (0.46, note(12), 0.34, 1.0, WATER, 0.012, -1.6), (0.70, note(9), 0.45, 0.55, WATER, 0.02, -1.0)]),
    "meadow_notes": (3.0, 0.14, [(0.00, note(3), 0.52, 0.9, GLASS, 0.006, 0.0), (0.34, note(10), 0.50, 0.8, GLASS, 0.006, 0.0), (0.52, note(7), 0.48, 0.75, GLASS, 0.006, 0.0),
                                 (1.02, note(15), 0.52, 0.9, GLASS, 0.006, 0.0), (1.30, note(12), 0.50, 0.65, GLASS, 0.006, 0.0), (1.78, note(19), 0.55, 0.6, GLASS, 0.006, 0.0)]),
}


def render(length, peak, notes):
    total = int(length * RATE)
    mixed = [0.0] * total
    for when, pitch, ring, loud, parts, swell, lean in notes:
        start = int(when * RATE)
        for multiple, level, haste in parts:
            phase = 0.0
            for index in range(start, total):
                time = (index - start) / RATE
                fade = math.exp(-time * haste / ring * 1.6)
                if fade < 0.0004:
                    break
                bend = 2 ** (lean * math.exp(-time * 28) / 12) if lean else 1.0
                phase += math.tau * pitch * multiple * bend / RATE
                rise = min(time / swell, 1.0)
                mixed[index] += math.sin(phase) * level * loud * fade * rise * rise * (3 - 2 * rise)
    # Ends in silence, never in a click.
    tail = int(0.25 * RATE)
    for index in range(tail):
        mixed[total - 1 - index] *= index / tail
    most = max(abs(value) for value in mixed)
    return [value * peak / most for value in mixed]


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name, (length, peak, notes) in SOUNDS.items():
        samples = render(length, peak, notes)
        with wave.open(str(OUT / f"{name}.wav"), "wb") as out:
            out.setnchannels(1)
            out.setsampwidth(2)
            out.setframerate(RATE)
            out.writeframes(b"".join(struct.pack("<h", round(value * 32767)) for value in samples))
        print(f"{name}.wav  {length:.1f} s")


if __name__ == "__main__":
    main()
