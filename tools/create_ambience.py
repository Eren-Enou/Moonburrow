"""Original quiet Astral Air ambience; deterministic periodic filtered noise.

No external samples/packages. The repeated filter pass settles the circular
boundary; slow integer-period envelopes keep the 24s loop free of a fade gap.
"""
from array import array
from pathlib import Path
import hashlib
import math
import random
import sys
import wave

ROOT = Path(__file__).resolve().parents[1]
RATE = 22050
SECONDS = 24
SEED = 25122026
FRAMES = RATE*SECONDS
LOW_HZ = 85
HIGH_HZ = 1100


def periodic_lowpass(source, cutoff):
    decay = math.exp(-math.tau*cutoff/RATE)
    previous = 0.0
    # At this length, exp(-TAU*cutoff*SECONDS) underflows to zero. The
    # second pass therefore starts at the periodic filter's settled tail.
    for value in source:
        previous = decay*previous+(1-decay)*value
    output = array('f')
    for value in source:
        previous = decay*previous+(1-decay)*value
        output.append(previous)
    return output


def main():
    rng = random.Random(SEED)
    noise = array('f',(rng.uniform(-1,1) for _ in range(FRAMES)))
    low = periodic_lowpass(noise,LOW_HZ)
    high = periodic_lowpass(noise,HIGH_HZ)
    mix = array('f')
    for frame in range(FRAMES):
        phase = math.tau*frame/FRAMES
        breeze = .76+.14*math.sin(phase)+.10*math.sin(3*phase+.7)
        # Warm low air plus a quieter broad rustle; no tonal chimes or pops.
        mix.append((low[frame]*.75+(high[frame]-low[frame])*.25)*breeze)
    mean = sum(mix)/FRAMES
    gain = .13/max(abs(value-mean) for value in mix)
    pcm = array('h',(round((value-mean)*gain*32767) for value in mix))
    rotation = min(range(round(.01*RATE)),key=lambda i:abs(pcm[i]))
    pcm = pcm[rotation:]+pcm[:rotation]
    if sys.byteorder != 'little': pcm.byteswap()
    output = ROOT/'assets/audio/ambience/astral-air-v1.wav'
    output.parent.mkdir(parents=True,exist_ok=True)
    with wave.open(str(output),'wb') as track:
        track.setnchannels(1)
        track.setsampwidth(2)
        track.setframerate(RATE)
        track.writeframes(pcm.tobytes())
    print(f'Original Astral Air: {SECONDS}s, seed {SEED}, {LOW_HZ}/{HIGH_HZ}Hz filters')
    print('SHA256:',hashlib.sha256(output.read_bytes()).hexdigest())


if __name__ == '__main__':
    main()
