"""Original procedural music sketch. No external samples, services or packages."""
from pathlib import Path
from array import array
import math
import wave

RATE = 22050
DURATION = 32
notes = [62, 69, 74, 77, 70, 65, 69, 74, 65, 72, 77, 81, 67, 74, 79, 81]
samples = array("h")
for i in range(RATE * DURATION):
    t = i / RATE
    segment = int(t // 2)
    amplitude = 0.0
    for voice in range(max(0, segment - 2), min(segment + 1, len(notes))):
        age = t - voice * 2
        frequency = 440 * 2 ** ((notes[voice] - 69) / 12)
        attack = min(1.0, age / 0.04)
        envelope = attack * math.exp(-age * 1.25)
        amplitude += 0.12 * envelope * (math.sin(2 * math.pi * frequency * age) + 0.20 * math.sin(4 * math.pi * frequency * age))
    root = [50, 46, 53, 48][int(t // 8)]
    local = t % 8
    pad_envelope = math.sin(math.pi * local / 8) ** 2
    for interval in [0, 7, 12]:
        frequency = 440 * 2 ** ((root + interval - 69) / 12)
        amplitude += 0.018 * pad_envelope * math.sin(2 * math.pi * frequency * t)
    amplitude *= min(1.0, t / 0.3, (DURATION - t) / 0.6)
    samples.append(max(-32767, min(32767, int(amplitude * 32767))))
path = Path("assets/audio/music/moonlit_refuge.wav")
path.parent.mkdir(parents=True, exist_ok=True)
with wave.open(str(path), "wb") as output:
    output.setnchannels(1)
    output.setsampwidth(2)
    output.setframerate(RATE)
    output.writeframes(samples.tobytes())
print(f"Wrote original 32-second loop sketch: {path}")
