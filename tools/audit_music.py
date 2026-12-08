"""Inspect PCM source headroom, signal coverage and loop join; no listening claims."""
from array import array
from pathlib import Path
import argparse
import hashlib
import json
import math
import sys
import wave

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('path',type=Path)
args = parser.parse_args()
with wave.open(str(args.path),'rb') as source:
    assert source.getsampwidth() == 2 and source.getnchannels() == 1
    rate = source.getframerate()
    samples = array('h',source.readframes(source.getnframes()))
    if sys.byteorder != 'little': samples.byteswap()
assert len(samples) > rate
peak = max(abs(x) for x in samples)
rms = math.sqrt(sum(x*x for x in samples)/len(samples))
mean = sum(samples)/len(samples)
steps = [samples[i]-samples[i-1] for i in range(1,len(samples))]
step_rms = math.sqrt(sum(x*x for x in steps)/len(steps))
join = abs(samples[0]-samples[-1])
windows = [math.sqrt(sum(x*x for x in samples[i:i+rate])/len(samples[i:i+rate])) for i in range(0,len(samples),rate)]
assert 0 < peak <= 16384, 'Keep at least 6dB PCM headroom'
assert abs(mean) < 32, 'Avoid a DC offset'
assert min(windows) > 32, 'Unexpected silent second in the loop'
assert join <= max(32,4*step_rms), 'Loop boundary exceeds ordinary waveform slope'
assert abs(samples[0]) < 64, 'Startup is not near zero'
print(json.dumps({'path':str(args.path),'sha256':hashlib.sha256(args.path.read_bytes()).hexdigest(),
 'seconds':len(samples)/rate,'sample_rate':rate,'frames':len(samples),
 'peak_dbfs':round(20*math.log10(peak/32768),3),'rms_dbfs':round(20*math.log10(rms/32768),3),
 'mean_pcm':round(mean,3),'loop_join_delta_pcm':join,'ordinary_step_rms_pcm':round(step_rms,3),
 'minimum_one_second_rms_dbfs':round(20*math.log10(min(windows)/32768),3),
 'result':'Numerical source checks pass; listening/device review pending'},indent=2))
