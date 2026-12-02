"""Builds the release archives of the mods in this repository.

    python tools/build.py            build every mod
    python tools/build.py Inkbind    build one mod

A mod is a top-level folder with a mod/ subfolder. mod/ holds exactly what goes into the game's
platform/steam/ue4ss/Mods/<ModName>/ folder. The version is read from mod/Scripts/main.lua (VERSION = "x.y.z").
Archives go to dist/<ModName>-<version>.zip, laid out to be extracted straight into the game folder.
Player files (settings.lua) and temporary files are never packed.
"""
import pathlib
import re
import sys
import zipfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
DIST = ROOT / "dist"
SKIP = {"settings.lua"}
SKIP_SUFFIXES = {".tmp"}


def mods():
    return sorted(p.name for p in ROOT.iterdir() if (p / "mod").is_dir())


def version_of(mod_dir):
    main = mod_dir / "mod" / "Scripts" / "main.lua"
    found = re.search(r'VERSION\s*=\s*"([^"]+)"', main.read_text(encoding="utf-8")) if main.exists() else None
    return found.group(1) if found else "dev"


def build(name):
    mod_dir = ROOT / name
    source = mod_dir / "mod"
    if not source.is_dir():
        raise SystemExit(f"{name}: no mod/ folder")
    out = DIST / f"{name}-{version_of(mod_dir)}.zip"
    DIST.mkdir(exist_ok=True)
    base = f"platform/steam/ue4ss/Mods/{name}/"
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as archive:
        for path in sorted(source.rglob("*")):
            if path.is_file() and path.name not in SKIP and path.suffix not in SKIP_SUFFIXES:
                archive.write(path, base + path.relative_to(source).as_posix())
    print(out.relative_to(ROOT))
    with zipfile.ZipFile(out) as archive:
        for entry in archive.namelist():
            print("   ", entry)


if __name__ == "__main__":
    for mod_name in sys.argv[1:] or mods():
        build(mod_name)
