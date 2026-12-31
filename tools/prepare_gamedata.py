#!/usr/bin/env python3
"""Copies the files the port needs from an installed Windows copy of The House of the Dead 2.

usage: python prepare_gamedata.py <folder with Hod2.exe> <hotd2/gamedata folder>

Sound files get the exact upper / lower case names that Hod2.exe asks for. The source folder is only read.
"""
import os, re, shutil, sys

FOLDERS = {"cam": "cam", "coli": "coli", "evt": "evt", "mot": "mot", "pol": "pol", "tex": "tex", "sound": "Sound"}
SOUNDS = {"se": "SE", "voice": "Voice", "bgm": "BGM"}

if len(sys.argv) != 3:
    sys.exit(__doc__)
source, target = sys.argv[1:]
top = {name.lower(): name for name in os.listdir(source)}
missing = [name for name in ["hod2.exe", "hod2.ini", *FOLDERS] if name not in top]
if missing:
    sys.exit("Not found in " + source + ": " + ", ".join(missing))

with open(os.path.join(source, top["hod2.exe"]), "rb") as f:
    names = re.findall(rb"[\x20-\x7e]{3,80}\.(?:wav|WAV)", f.read())
exact = {n.decode().replace("\\", "/").lower(): n.decode().replace("\\", "/") for n in names}

jobs = [(top["hod2.exe"], "Hod2.exe"), (top["hod2.ini"], "Hod2.ini")]
for key, folder in FOLDERS.items():
    base = os.path.join(source, top[key])
    for where, _, files in os.walk(base):
        for name in files:
            path = os.path.join(where, name)
            inner = os.path.relpath(path, base).replace(os.sep, "/")
            if key == "sound" and "/" in inner:
                kind, rest = inner.split("/", 1)
                inner = SOUNDS.get(kind.lower(), kind) + "/" + exact.get(rest.lower(), rest)
            jobs.append((os.path.relpath(path, source), folder + "/" + inner))

for old, new in jobs:
    out = os.path.join(target, *new.split("/"))
    os.makedirs(os.path.dirname(out), exist_ok=True)
    shutil.copyfile(os.path.join(source, old), out)
print(len(jobs), "files copied to", target)
