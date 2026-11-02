#!/usr/bin/env python3
"""Copies the scenery models picked in tools/synty_manifest.txt from the owner's Unity projects into res://art/explore/synty/<pack>/ and
works out their real textures. Unity materials do not survive in an FBX (names like MAT_01A5, lambert1), so each model's Unity prefab is
read: mesh node -> material (.mat) -> colour texture. Writes tools/synty_resolved.json:
  models:   kind -> {model, atlas, block, height, clear, family, surfaces: {node name: [[texture, alpha], ...]}}
  families: family -> [kinds]
Extra LOD meshes are dropped at run time by scripts/explore/synty_prop.gd. Unity-only files are never copied.

A manifest line may name a whole family with a * in the file name: `bush semi 0.9 1 PolygonFantasyKingdom/SM_Env_Bush_0*.fbx` gives
kinds bush_01, bush_02... Run from the project root, with every Unity project's Assets folder:
    python tools/import_synty.py "D:/Workshop/Asset_Models/My Model Fantasy/My Landscape/Assets" "D:/Workshop/Asset_Models/My Model Fantasy/My project/Assets"
Idempotent: files already copied and unchanged are skipped; models no longer picked are removed from art/explore/synty/.
"""
import fnmatch
import json
import os
import re
import shutil
import sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
MANIFEST = os.path.join(ROOT, "tools", "synty_manifest.txt")
RESOLVED = os.path.join(ROOT, "tools", "synty_resolved.json")
OUT = os.path.join(ROOT, "art", "explore", "synty")
TEX_EXT = (".png", ".tga", ".psd", ".jpg")
SKIP = re.compile(r"collision|convex|_lod[1-9]|_snow|_lite|_alt\b", re.I)
# Shader properties that hold the colour texture, best first (URP, built-in, Synty's nature shaders).
COLOUR_PROPS = ["_BaseMap", "_MainTex", "_Albedo", "_LeafTex", "_Albedo_Map", "_Texture"]
FOLIAGE = re.compile(r"leaf|leaves|grass|fern|branch|undergrowth|flower|card|plant|vine|ivy|reed|lil", re.I)


def manifest():
    """[(family, block, height, clear, fragment, file pattern)]."""
    out = []
    with open(MANIFEST, encoding="utf-8") as f:
        for line in f:
            line = line.split("#", 1)[0].strip()
            if line:
                fam, block, height, clear, ref = line.split(None, 4)
                fragment, pattern = ref.strip().rsplit("/", 1)
                # `x0.42` instead of a height: one scale for pieces that must fit together (tiles per metre).
                out.append((fam, block, height, int(clear), fragment, pattern))
    return out


class Library:
    """Every file under the Unity Assets roots, with guid lookup."""

    def __init__(self, roots):
        self.files = {}     # basename lower -> [paths]
        self.guid = {}      # guid -> path
        self._mats = {}
        for root in roots:
            for d, _, fs in os.walk(root):
                for fn in fs:
                    full = os.path.join(d, fn).replace("\\", "/")
                    if fn.endswith(".meta"):
                        with open(full, encoding="utf-8", errors="ignore") as f:
                            m = re.search(r"^guid: ([0-9a-f]+)", f.read(300), re.M)
                        if m:
                            self.guid[m.group(1)] = full[:-5]
                    else:
                        self.files.setdefault(fn.lower(), []).append(full)

    def find(self, fragment, pattern):
        pat = pattern.lower()
        hits = []
        for name, paths in self.files.items():
            if name.endswith(".fbx") and fnmatch.fnmatch(name, pat) and not SKIP.search(name):
                hits += [p for p in paths if fragment.lower() in p.lower() and "/models/" in p.lower() and "collision" not in p.lower()]
        return sorted(hits, key=lambda p: os.path.basename(p).lower())

    def material(self, guid):
        """(colour texture path or None, alpha mode) of a Unity material."""
        if guid in self._mats:
            return self._mats[guid]
        path = self.guid.get(guid, "")
        tex, alpha = None, "none"
        if path.endswith(".mat"):
            with open(path, encoding="utf-8", errors="ignore") as f:
                text = f.read()
            props = dict(re.findall(r"- (_\w+):\s*\n\s*m_Texture: \{fileID: \d+, guid: ([0-9a-f]+)", text))
            for p in COLOUR_PROPS:
                t = self.guid.get(props.get(p, ""), "")
                if t.lower().endswith(TEX_EXT):
                    tex = t
                    break
            name = os.path.basename(path)
            if "glass" in name.lower():
                alpha = "blend"
            elif FOLIAGE.search(name) or "/plants/" in path.lower() or (tex and FOLIAGE.search(os.path.basename(tex))):
                alpha = "scissor"
        self._mats[guid] = (tex, alpha)
        return self._mats[guid]

    def prefab_surfaces(self, fbx):
        """{mesh node name: [(texture, alpha)]} from the model's Unity prefab, {} when it has none or only inherits the FBX."""
        name = os.path.basename(fbx)[:-4].lower() + ".prefab"
        home = pack_dir(fbx)
        paths = [p for p in self.files.get(name, []) if p.startswith(home)]
        if not paths:
            return {}
        with open(paths[0], encoding="utf-8", errors="ignore") as f:
            text = f.read()
        names, out = {}, {}
        for doc in re.split(r"^--- ", text, flags=re.M):
            head = re.match(r"!u!(\d+) &(-?\d+)", doc)
            if not head:
                continue
            if head.group(1) == "1":
                m = re.search(r"m_Name: (.*)", doc)
                if m:
                    names[head.group(2)] = m.group(1).strip()
        for doc in re.split(r"^--- ", text, flags=re.M):
            head = re.match(r"!u!(\d+) &(-?\d+)", doc)
            if not head or head.group(1) not in ("23", "137"):
                continue
            owner = re.search(r"m_GameObject: \{fileID: (-?\d+)\}", doc)
            block = re.search(r"m_Materials:\s*\n((?:\s*- \{fileID: \d+(?:, guid: [0-9a-f]+, type: \d+)?\}\n)+)", doc)
            if not owner or not block or owner.group(1) not in names:
                continue
            out[names[owner.group(1)]] = [self.material(g) for g in re.findall(r"guid: ([0-9a-f]+)", block.group(1))]
        # A prefab variant keeps its material swaps in m_Modifications: they apply to the model's surfaces by index ("*").
        mods = re.findall(r"propertyPath: m_Materials\.Array\.data\[(\d+)\]\s*\n\s*value:[^\n]*\n\s*objectReference: \{fileID: \d+, guid: ([0-9a-f]+)", text)
        if mods:
            row = {}
            for i, g in mods:
                row[int(i)] = self.material(g)
            out["*"] = [row[i] for i in sorted(row)]
        if not out:
            # Last resort: the pack's plant material named after the model (SM_Env_Grass_Short_Clump_01 -> Grass_Short_Mat_01).
            stem = re.sub(r"^SM_(Env|Prop)_", "", os.path.basename(fbx)[:-4])
            stem = re.sub(r"(_Clump|_Patch|_Plane)?(_\d+)?[A-Za-z]?$", "", stem)
            for key, paths_ in self.files.items():
                if key.startswith(stem.lower() + "_mat") and key.endswith(".mat"):
                    hit = [p for p in paths_ if p.startswith(home)]
                    if hit:
                        for g, p in self.guid.items():
                            if p == hit[0]:
                                out["*"] = [self.material(g)]
                                break
                        break
        return out


def pack_key(path):
    parts = path.split("/")
    for p in parts:
        if p.startswith("PNB_"):
            return p.lower()
    for p in parts:
        if p.startswith("Polygon"):
            return p[len("Polygon"):].lower()
    return "misc"


def pack_dir(path):
    parts = path.split("/")
    for marker in ("PNB_", "Polygon"):
        for i, p in enumerate(parts):
            if p.startswith(marker):
                return "/".join(parts[:i + 1])
    return os.path.dirname(path)


def copy(src, dst):
    if os.path.exists(dst) and os.path.getsize(dst) == os.path.getsize(src):
        return 0
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shutil.copy2(src, dst)
    return 1


def res_path(p):
    return "res://" + os.path.relpath(p, ROOT).replace("\\", "/")


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    lib = Library(sys.argv[1:])
    print("library: %d guids" % len(lib.guid))
    copied = 0
    models, families, problems, keep = {}, {}, [], set()

    def bring(tex, dst_dir):
        nonlocal copied
        dst = os.path.join(dst_dir, os.path.basename(tex))
        copied += copy(tex, dst)
        keep.add(os.path.abspath(dst))
        return res_path(dst)

    for fam, block, height, clear, fragment, pattern in manifest():
        hits = lib.find(fragment, pattern)
        if not hits:
            problems.append("no model for %s: %s/%s" % (fam, fragment, pattern))
            continue
        for n, src in enumerate(hits):
            kind = fam if len(hits) == 1 and "*" not in pattern else "%s_%02d" % (fam, n + 1)
            dst_dir = os.path.join(OUT, pack_key(src))
            dst = os.path.join(dst_dir, os.path.basename(src))
            copied += copy(src, dst)
            keep.add(os.path.abspath(dst))
            surfaces = {}
            atlas = None
            for node, mats in lib.prefab_surfaces(src).items():
                if re.search(r"_LOD[1-9]", node):
                    continue
                row = []
                for tex, alpha in mats:
                    row.append([bring(tex, dst_dir) if tex else "", alpha])
                    if tex and alpha == "none" and atlas is None:
                        atlas = row[-1][0]
                surfaces[node] = row
            if atlas is None:
                for d, _, fs in os.walk(pack_dir(src)):
                    for fn in sorted(fs):
                        if re.match(r"(Polygon.*Texture_01(_A)?|Texture_01_Swap_Snow_To_Grass)\.png$", fn, re.I):
                            atlas = bring(os.path.join(d, fn).replace("\\", "/"), dst_dir)
                            break
                    if atlas:
                        break
            models[kind] = {"model": res_path(dst), "atlas": atlas or "", "block": block, "clear": clear, "family": fam, "surfaces": surfaces}
            if height.startswith("x"):
                models[kind]["scale"] = float(height[1:])
            else:
                models[kind]["height"] = float(height)
            families.setdefault(fam, []).append(kind)
    # Models and textures no longer picked leave the project.
    removed = 0
    for d, _, fs in os.walk(OUT):
        for fn in fs:
            full = os.path.abspath(os.path.join(d, fn))
            base = full[:-7] if full.endswith(".import") else full
            if base not in keep:
                os.remove(full)
                removed += 1
    with open(RESOLVED, "w", encoding="utf-8", newline="\n") as f:
        json.dump({"models": models, "families": families}, f, indent=1, sort_keys=True)
    print("synty import: %d models in %d families, %d files copied, %d removed" % (len(models), len(families), copied, removed))
    for p in problems:
        print("  " + p)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
