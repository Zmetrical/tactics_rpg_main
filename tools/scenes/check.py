"""Checks exploration scenes and photographs them from four sides.

    python tools/scenes/check.py watch_1 watch_2            # showcase rooms by name, or any res:// scene path
    python tools/scenes/check.py watch_2 --vs watch_1       # also: is it a reskin of its sibling?

Godot runs with an empty user folder, so the owner's run_save.dat cannot be touched. Set GODOT to the executable if it
is not on PATH. Pictures go to --out (default: a temp folder, printed). Exit code 1 when a scene is broken."""
import argparse
import glob
import hashlib
import os
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))


def godot():
    for found in (os.environ.get("GODOT"), shutil.which("godot"),
                  *glob.glob("D:/Programs/Godot/Godot_*_console.exe")):
        if found and os.path.exists(found):
            return found
    sys.exit("Godot not found: set GODOT to the console executable")


def res(name):
    return name if name.startswith("res://") else "res://scenes/explore/showcase/%s.tscn" % name


def saves():
    """Checksums of the owner's saves, to prove none changed."""
    pattern = os.path.join(os.environ.get("APPDATA", ""), "Godot", "app_userdata", "*", "run_save.dat")
    out = {}
    for path in glob.glob(pattern):
        with open(path, "rb") as f:
            out[path] = hashlib.sha256(f.read()).hexdigest()
    return out


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("scenes", nargs="+")
    ap.add_argument("--vs", help="sibling scene to compare the landform with")
    ap.add_argument("--out", help="folder for the pictures")
    ap.add_argument("--no-import", action="store_true", help="skip re-importing assets first")
    args = ap.parse_args()
    exe = godot()
    out = os.path.abspath(args.out or tempfile.mkdtemp(prefix="scene_check_"))
    os.makedirs(out, exist_ok=True)
    before = saves()
    broken = 0
    with tempfile.TemporaryDirectory() as empty:
        env = dict(os.environ, APPDATA=empty, XDG_DATA_HOME=empty, OUT=out.replace("\\", "/"), VS=res(args.vs) if args.vs else "")
        if not args.no_import:
            subprocess.run([exe, "--headless", "--path", ROOT, "--import"], env=env, capture_output=True, timeout=600)
        for name in args.scenes:
            run = subprocess.run([exe, "--windowed", "--path", ROOT, "-s", "res://scripts/tools/scene_check.gd"],  # windowed: no fullscreen flash for the owner
                                 env=dict(env, SCENE=res(name)), capture_output=True, text=True, errors="replace", timeout=300)
            lines = [line for line in run.stdout.splitlines()
                     if line.startswith(("FAIL", "LOOK", "reach:", "trees:", "sibling:", "picture", "scene_check:"))]
            print("== %s" % name)
            print("\n".join(lines))
            if not any(line.startswith("scene_check:") for line in lines):
                print("FAIL the check did not finish:\n" + "\n".join((run.stdout + run.stderr).splitlines()[-12:]))
                broken += 1
            broken += int(run.returncode != 0)
    assert saves() == before, "a run_save.dat changed while checking"
    print("pictures: %s" % out)
    sys.exit(1 if broken else 0)


if __name__ == "__main__":
    main()
