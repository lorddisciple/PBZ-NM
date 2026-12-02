"""Publishes a new version of a mod so players get it through the in-game updater.

    python tools/publish.py Inkbind

1. builds dist/<Mod>-<version>.zip (tools/build.py)
2. creates the GitHub release <Mod>-v<version> with that zip (needs the GitHub CLI, gh, logged in)
3. writes updates/<Mod>.txt: version, download URL, SHA-256 and file list, read by the mods' updater
4. commits and pushes updates/<Mod>.txt

Release notes are the version's section of <Mod>/CHANGELOG.md. Run it only when the version is final:
a published version must never be replaced, bump the version instead.
"""
import hashlib
import pathlib
import re
import subprocess
import sys
import zipfile

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import build  # noqa: E402

REPO = "lorddisciple/PBZ-NM"
ROOT = build.ROOT


def run(*args, check=True):
    return subprocess.run(args, cwd=ROOT, check=check, capture_output=True, text=True, encoding="utf-8")


def notes(name, version):
    log = (ROOT / name / "CHANGELOG.md").read_text(encoding="utf-8")
    found = re.search(r"^## " + re.escape(version) + r"\s*\n(.*?)(?=^## |\Z)", log, re.S | re.M)
    return found.group(1).strip() if found else f"{name} {version}"


def manifest(name, version, archive):
    sha = hashlib.sha256(archive.read_bytes()).hexdigest()
    prefix = f"platform/steam/ue4ss/Mods/{name}/"
    with zipfile.ZipFile(archive) as z:
        files = [n[len(prefix):] for n in z.namelist() if n.startswith(prefix) and not n.endswith("/")]
    # enabled.txt is left alone: a player who turned the mod off keeps it off.
    files = [f for f in files if f != "enabled.txt"]
    tag = f"{name}-v{version}"
    return "\n".join([
        f"mod={name}",
        f"version={version}",
        f"url=https://github.com/{REPO}/releases/download/{tag}/{archive.name}",
        f"sha256={sha}",
        "files=" + ",".join(files),
        "",
    ])


def main():
    if len(sys.argv) != 2:
        raise SystemExit(__doc__)
    name = sys.argv[1]
    version = build.version_of(ROOT / name)
    tag = f"{name}-v{version}"
    if run("git", "status", "--porcelain").stdout.strip():
        raise SystemExit("Commit (and push) the mod's changes first: the release must match the published code.")
    if run("gh", "release", "view", tag, "--repo", REPO, check=False).returncode == 0:
        raise SystemExit(f"{tag} is already published. Bump VERSION in {name}/mod/Scripts/main.lua first.")

    build.build(name)
    archive = build.DIST / f"{name}-{version}.zip"
    run("gh", "release", "create", tag, str(archive), "--repo", REPO,
        "--title", f"{name} {version}", "--notes", notes(name, version))
    print(f"release {tag} created")

    updates = ROOT / "updates"
    updates.mkdir(exist_ok=True)
    target = updates / f"{name}.txt"
    target.write_text(manifest(name, version, archive), encoding="utf-8", newline="\n")
    run("git", "add", str(target.relative_to(ROOT)))
    run("git", "commit", "-m", f"Publish {name} {version}")
    run("git", "push")
    print(f"{target.relative_to(ROOT)} pushed: players with the updater will see {name} {version}")


if __name__ == "__main__":
    main()
