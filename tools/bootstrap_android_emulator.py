"""Install isolated Android QA tools from Google's stable SDK repositories.

No global PATH, firmware, Windows features, drivers or user AVDs are changed.
Archives are HTTPS downloads verified against the repository size/SHA-1.
"""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import hashlib
import json
import shutil
import urllib.request
import xml.etree.ElementTree as ET
import zipfile

ROOT = Path(__file__).resolve().parents[1]
SDK = ROOT / '.tools/android-sdk'
CACHE = ROOT / '.tools/android-downloads'
SOURCES = [
    ('https://dl.google.com/android/repository/repository2-1.xml',
     {'emulator': 'emulator', 'cmdline-tools;latest': 'cmdline-tools/latest'}),
    ('https://dl.google.com/android/repository/sys-img/android/sys-img2-1.xml',
     {'system-images;android-35;default;x86_64': 'system-images/android-35/default/x86_64'}),
]


def find_packages():
    packages = []
    for index_url, wanted in SOURCES:
        with urllib.request.urlopen(index_url, timeout=60) as response:
            index = ET.fromstring(response.read())
        for package in index.findall('remotePackage'):
            name = package.attrib['path']
            if name not in wanted:
                continue
            channel = package.find('channelRef')
            if channel is not None and channel.attrib['ref'] != 'channel-0':
                continue
            for archive in package.findall('archives/archive'):
                if archive.findtext('host-os') not in (None, 'windows'):
                    continue
                complete = archive.find('complete')
                checksum = complete.find('checksum')
                if checksum.attrib.get('type', 'sha1') != 'sha1':
                    raise ValueError('Unexpected SDK checksum algorithm')
                packages.append({
                    'id': name, 'target': wanted[name],
                    'revision': '.'.join(package.find('revision').findtext(key, '0') for key in ('major', 'minor', 'micro')),
                    'url': index_url.rsplit('/', 1)[0] + '/' + complete.findtext('url'),
                    'bytes': int(complete.findtext('size')), 'sha1': checksum.text,
                })
                break
    if len(packages) != 3:
        raise RuntimeError('Expected three stable Windows-compatible packages')
    return packages


def install(record):
    destination = SDK / record['target']
    if not destination.resolve().is_relative_to(ROOT) or not CACHE.resolve().is_relative_to(ROOT):
        raise RuntimeError('SDK/cache target escapes the intended workspace')
    if destination.exists():
        properties = dict(line.split('=', 1) for line in (destination / 'source.properties').read_text(encoding='utf-8').splitlines() if '=' in line)
        actual = tuple(int(part) for part in properties['Pkg.Revision'].strip().split('.'))
        expected = tuple(int(part) for part in record['revision'].split('.'))
        if actual + (0,) * (3-len(actual)) != expected:
            raise RuntimeError('Existing SDK revision differs from repository; use SDK Manager explicitly: ' + record['id'])
        print('Already present:', record['id'], flush=True)
        return
    archive_path = CACHE / record['url'].rsplit('/', 1)[-1]
    CACHE.mkdir(parents=True, exist_ok=True)
    if not archive_path.exists():
        partial = archive_path.with_suffix('.partial')
        print('Downloading:', record['id'], record['bytes'], 'bytes', flush=True)
        with urllib.request.urlopen(record['url'], timeout=120) as response, partial.open('wb') as output:
            shutil.copyfileobj(response, output, 1024 * 1024)
        partial.rename(archive_path)
    digest = hashlib.sha1()
    with archive_path.open('rb') as source:
        for block in iter(lambda: source.read(1024 * 1024), b''):
            digest.update(block)
    if archive_path.stat().st_size != record['bytes'] or digest.hexdigest() != record['sha1']:
        raise RuntimeError('SDK archive integrity mismatch: ' + record['id'])
    staging = CACHE / ('unpack-' + record['id'].replace(';', '-'))
    staging.mkdir(exist_ok=False)
    with zipfile.ZipFile(archive_path) as archive:
        for member in archive.infolist():
            if not (staging / member.filename).resolve().is_relative_to(staging.resolve()):
                raise RuntimeError('Unsafe SDK archive member: ' + member.filename)
        archive.extractall(staging)
    directories = [path for path in staging.iterdir() if path.is_dir()]
    if len(directories) != 1:
        raise RuntimeError('Unexpected archive root: ' + record['id'])
    destination.parent.mkdir(parents=True, exist_ok=True)
    if not directories[0].resolve().is_relative_to(CACHE.resolve()):
        raise RuntimeError('SDK staging source escapes the task cache')
    directories[0].rename(destination)
    staging.rmdir()
    print('Installed:', destination.relative_to(ROOT), flush=True)


if __name__ == '__main__':
    records = find_packages()
    print(json.dumps(records, indent=2), flush=True)
    with ThreadPoolExecutor(max_workers=3) as executor:
        list(executor.map(install, records))
    (CACHE / 'installed-packages.json').write_text(json.dumps(records, indent=2) + '\n', encoding='utf-8')
    if not (SDK / 'emulator/package.xml').exists():
        print('Before avdmanager, register emulator package metadata with:')
        print('  .tools/android-sdk/cmdline-tools/latest/bin/sdkmanager.bat --sdk_root=.tools/android-sdk emulator')
