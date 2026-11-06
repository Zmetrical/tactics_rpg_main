#!/usr/bin/env python3
"""Deploys a feature_patch.zip sent back by an AI that read the light zip (tools/make_zip.py, docs/make_zip.md).
Run:  python tools/apply_patch.py [path/to/feature_patch.zip]        default: zip/feature_patch.zip
      python tools/apply_patch.py feature_patch.zip --dry-run         show what would change, touch nothing
      add --force to apply over uncommitted changes in the files it touches

The patch holds whole files at their project paths, plus _PATCH/NOTES.md and an optional _PATCH/DELETED.txt.
Every path is checked before anything is written: no absolute paths, no "..", nothing under .git/ or .godot/.
Deletes only files git tracks, so every change can be undone with git.
"""
import os
import subprocess
import sys
import zipfile

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
BLOCKED_PREFIXES = (".git/", ".godot/", ".claude/", ".superpowers/", "_ZIP/")
BLOCKED_NAMES = {"run_save.dat"}


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True, encoding="utf-8")


def check_path(path):
    """Returns the reason a patch path is unsafe, or None."""
    if not path or path.startswith(("/", "\\")) or ":" in path or "\\" in path:
        return "not a plain relative path"
    parts = path.split("/")
    if ".." in parts or "." in parts or "" in parts:
        return "has '..', '.' or an empty part"
    if path.startswith(BLOCKED_PREFIXES) or parts[-1] in BLOCKED_NAMES:
        return "protected path"
    return None


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    dry, force = "--dry-run" in sys.argv, "--force" in sys.argv
    zip_path = os.path.abspath(args[0]) if args else os.path.join(ROOT, "zip", "feature_patch.zip")
    if not os.path.isfile(zip_path):
        sys.exit("No patch at %s" % zip_path)

    with zipfile.ZipFile(zip_path) as z:
        entries = [n for n in z.namelist() if not n.endswith("/")]
        notes = z.read("_PATCH/NOTES.md").decode("utf-8", "replace") if "_PATCH/NOTES.md" in entries else ""
        deleted = []
        if "_PATCH/DELETED.txt" in entries:
            deleted = [l.strip().replace("\\", "/") for l in z.read("_PATCH/DELETED.txt").decode("utf-8").splitlines()]
            deleted = [l for l in deleted if l and not l.startswith("#")]
        files = [n for n in entries if not n.startswith("_PATCH/")]

        problems = ["%s: %s" % (p, r) for p in files + deleted for r in [check_path(p)] if r]
        tracked = set(git("ls-files").splitlines())
        problems += ["%s: delete asked, but git does not track it" % p for p in deleted if p not in tracked]
        if problems:
            sys.exit("Patch refused, nothing written:\n  " + "\n  ".join(problems))

        touched = files + deleted
        dirty = [l[3:] for l in git("status", "--porcelain", "--", *touched).splitlines()] if touched else []
        if dirty and not force:
            sys.exit("Uncommitted changes in files the patch touches (commit them, or add --force):\n  "
                     + "\n  ".join(dirty))

        added = [p for p in files if not os.path.exists(os.path.join(ROOT, p))]
        changed = [p for p in files if p not in added]
        for label, paths in (("add", added), ("change", changed), ("delete", deleted)):
            for p in paths:
                print("%-7s %s" % (label, p))
        if dry:
            print("\nDry run: nothing written.")
        else:
            for p in files:
                target = os.path.join(ROOT, *p.split("/"))
                os.makedirs(os.path.dirname(target), exist_ok=True)
                with open(target, "wb") as f:
                    f.write(z.read(p))
            for p in deleted:
                target = os.path.join(ROOT, *p.split("/"))
                if os.path.exists(target):
                    os.remove(target)
            print("\nApplied: %d added, %d changed, %d deleted. Undo with git." % (len(added), len(changed), len(deleted)))
    if notes:
        print("\n--- _PATCH/NOTES.md ---\n" + notes)


if __name__ == "__main__":
    main()
