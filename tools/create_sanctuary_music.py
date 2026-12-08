"""Render Moonburrow's original 80-second sanctuary waltz candidate.

No external samples, composition models, packages or services. Note pitches are
MIDI numbers. Circular accumulation carries releases/delays across the loop;
there is no whole-track fade or silent gap. The v1 sketch is kept unchanged.
"""
from array import array
from pathlib import Path
import hashlib
import json
import math
import sys
import wave

ROOT = Path(__file__).resolve().parents[1]
RATE = 22050
BPM = 72
BEAT = 60 / BPM
BAR = 3 * BEAT
BARS = 32
FRAMES = round(BARS * BAR * RATE)
OUTPUT = ROOT / 'assets/audio/music/moonlit-refuge-v2.wav'

# Close, low voicings; the dominant gently returns to D minor at the loop.
CHORDS = {
    'Dm': (50, 57, 62, 65), 'Bb': (46, 53, 58, 62),
    'F': (48, 53, 57, 60), 'C': (48, 55, 60, 64),
    'Gm': (43, 50, 58, 62), 'A7': (45, 52, 55, 61),
}
HARMONY = ['Dm','Bb','F','C','Gm','Dm','Bb','A7'] * 2 + [
    'Gm','Bb','Dm','F','Gm','Dm','Bb','A7',
    'Dm','Bb','F','C','Gm','Dm','Bb','A7',
]
# Each bar contains (beat offset, MIDI pitch, length in beats). A / A' / B / A''.
THEME = [
    [(0,74,1.5),(1.5,77,.5),(2,76,1)],
    [(0,74,1),(1,70,1),(2,69,1)],
    [(0,72,1.5),(1.5,69,.5),(2,65,1)],
    [(0,67,1),(1,72,1),(2,76,1)],
    [(0,74,1),(1,70,1),(2,67,1)],
    [(0,69,1),(1,77,1),(2,74,1)],
    [(0,77,1.5),(1.5,74,.5),(2,72,1)],
    [(0,73,1),(1,76,1),(2,69,.75)],
]
BRIDGE = [
    [(0,79,1.5),(1.5,77,.5),(2,74,1)],
    [(0,77,1),(1,74,1),(2,70,1)],
    [(0,69,1),(1,74,1),(2,77,1)],
    [(0,81,2),(2,79,1)],
    [(0,79,1),(1,77,1),(2,74,1)],
    [(0,77,1.5),(1.5,76,.5),(2,74,1)],
    [(0,74,1),(1,70,1),(2,65,1)],
    [(0,69,1.5),(1.5,73,.5),(2,76,.75)],
]


def compose():
    notes = []
    for bar, chord in enumerate(HARMONY):
        pitches = CHORDS[chord]
        # Breath-like organ chords under the entire bar, with soft releases.
        for pitch in pitches[1:]:
            notes.append((bar*BAR, pitch, BAR, .014, 'organ'))
        notes.append((bar*BAR, pitches[0], 1.25*BEAT, .026, 'bass'))
        for beat, pitch in [(1,pitches[1]+12),(2,pitches[2]+12)]:
            notes.append((bar*BAR+beat*BEAT, pitch, BEAT*.8, .018, 'pluck'))
        melody = BRIDGE[bar-16] if 16 <= bar < 24 else THEME[bar % 8]
        for offset, pitch, duration in melody:
            # Repeated A phrases leave breathing space and change their ending.
            if bar in (11,27) and offset == 2:
                continue
            if bar == 15 and offset == 2:
                pitch = 73
            if bar == 31 and offset == 2:
                pitch = 73
            strength = .065 if bar < 16 or bar >= 24 else .058
            notes.append((bar*BAR+offset*BEAT, pitch, duration*BEAT, strength, 'box'))
    return notes


def render_note(buffer, start, pitch, length, gain, instrument):
    frequency = 440 * 2 ** ((pitch-69)/12)
    release = .9 if instrument == 'organ' else 1.4
    duration = length + release
    onset = round(start*RATE)
    attack = .32 if instrument == 'organ' else .016
    for frame in range(round(duration*RATE)):
        age = frame/RATE
        fade_in = min(1.0, age/attack)
        fade_in = fade_in*fade_in*(3-2*fade_in)
        tail = max(0.0, min(1.0, (duration-age)/release))
        tail = tail*tail*(3-2*tail)
        phase = math.tau*frequency*age
        if instrument == 'organ':
            tone = math.sin(phase) + .14*math.sin(phase*2) + .035*math.sin(phase*3)
            envelope = fade_in*tail
        elif instrument == 'box':
            tone = math.sin(phase) + .24*math.exp(-age*3)*math.sin(phase*2) + .055*math.exp(-age*6)*math.sin(phase*3)
            envelope = fade_in*tail*math.exp(-age*1.65)
        elif instrument == 'pluck':
            tone = math.sin(phase) + .12*math.sin(phase*2)
            envelope = fade_in*tail*math.exp(-age*3.6)
        else:
            tone = math.sin(phase) + .06*math.sin(phase*2)
            envelope = fade_in*tail*math.exp(-age*2.6)
        buffer[(onset+frame) % FRAMES] += gain*tone*envelope


def main():
    notes = compose()
    mix = array('f',[0.0])*FRAMES
    for index, event in enumerate(notes):
        render_note(mix,*event)
        if index % 80 == 0:
            print(f'Rendered {index}/{len(notes)} original note events',flush=True)
    dry = array('f',mix)
    for delay, gain in [(.113,.12),(.227,.065),(.347,.03)]:
        offset = round(delay*RATE)
        for index in range(FRAMES):
            mix[(index+offset) % FRAMES] += dry[index]*gain
    mean = sum(mix)/FRAMES
    peak = max(abs(value-mean) for value in mix)
    gain = .22/peak
    pcm = array('h',(round((value-mean)*gain*32767) for value in mix))
    # Begin near a zero crossing for gentle startup; the circular join remains
    # two naturally adjacent frames of the original continuous render.
    rotation = min(range(round(.01*RATE)), key=lambda i:abs(pcm[i]))
    pcm = pcm[rotation:]+pcm[:rotation]
    if sys.byteorder != 'little':
        pcm.byteswap()
    OUTPUT.parent.mkdir(parents=True,exist_ok=True)
    with wave.open(str(OUTPUT),'wb') as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes(pcm.tobytes())
    print(json.dumps({'path':str(OUTPUT),'frames':FRAMES,'seconds':FRAMES/RATE,
        'tempo_bpm':BPM,'meter':'3/4','bars':BARS,'note_events':len(notes),
        'sha256':hashlib.sha256(OUTPUT.read_bytes()).hexdigest(),
        'approval':'Candidate; listening review pending'},indent=2))


if __name__ == '__main__':
    main()
