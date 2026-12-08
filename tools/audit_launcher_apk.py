"""Audit exported launcher resources; extract highest-density pixels for Godot QA."""
from pathlib import Path
from zipfile import ZipFile
import argparse
import re
import struct
import subprocess

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('apk', type=Path)
parser.add_argument('--aapt', type=Path, default=Path('.tools/android-sdk/build-tools/35.0.0/aapt.exe'))
parser.add_argument('--output', type=Path, required=True)
args = parser.parse_args()

def dump(*parts):
    return subprocess.check_output([str(args.aapt), 'dump', *parts], text=True, encoding='utf-8')

resources = dump('resources', str(args.apk))
xml = dump('xmltree', str(args.apk), 'res/mipmap-anydpi-v26/icon.xml')
assert 'E: adaptive-icon ' in xml
for layer in ['background', 'foreground', 'monochrome']:
    resource_id = re.search(r'spec resource (0x[0-9a-f]+) \S+:mipmap/icon_' + layer + ':', resources)[1]
    assert re.search(r'E: ' + layer + r' [^\n]*\n\s+A: android:drawable[^\n]*=@' + resource_id, xml), layer
manifest = dump('xmltree', str(args.apk), 'AndroidManifest.xml')
icon_id = re.search(r'spec resource (0x[0-9a-f]+) \S+:mipmap/icon:', resources)[1]
assert re.search(r'android:icon[^\n]*=@' + icon_id, manifest)

density = {'xxxhdpi': (192,432), 'xxhdpi': (144,324), 'xhdpi': (96,216), 'hdpi': (72,162), 'mdpi': (48,108)}
args.output.mkdir(parents=True, exist_ok=True)
checked = 0
with ZipFile(args.apk) as archive:
    for qualifier, (legacy, adaptive) in density.items():
        for name in ['icon', 'icon_foreground', 'icon_background', 'icon_monochrome']:
            entry = f'res/mipmap-{qualifier}-v4/{name}.png'
            png = archive.read(entry)
            size = legacy if name == 'icon' else adaptive
            assert png[:8] == b'\x89PNG\r\n\x1a\n'
            assert struct.unpack('>II', png[16:24]) == (size,size), entry
            if qualifier == 'xxxhdpi':
                (args.output / (name+'.png')).write_bytes(png)
            checked += 1
print(f'APK LAUNCHER: {checked} density PNGs, application icon and three adaptive XML references verified: {args.apk}')
