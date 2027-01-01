"""Apply make_scenes.big_trees (big trees, one per block, none on the map's outer row) to saved scenes no builder rewrites.
Hand-edited scenes are left alone unless --force. Run: python tools/scenes/big_trees_file.py <scene.tscn>..."""
import os
import re
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
import make_scenes as M  # noqa: E402

EXT = re.compile(r'\[ext_resource type="PackedScene" path="([^"]+)" id="([^"]+)"\]')
NODE = re.compile(r'\[node name="([^"]+)" parent="\." instance=ExtResource\("([^"]+)"\)\]\ntransform = Transform3D\(([^)]*)\)')


def apply(path, force=False):
    text = open(path, encoding="utf-8").read()
    if "metadata/hand_edited = true" in text and not force:
        return "skip (hand edited)"
    res_of = {i: r for r, i in EXT.findall(text)}
    nodes = [(m.group(0), m.group(1), m.group(2), None, m.group(3)) for m in NODE.finditer(text)]
    pos = lambda t: tuple(int(round(float(v))) for v in (t.split(",")[9], t.split(",")[11]))
    class S: pass
    s = S()
    cells = [pos(n[4]) for n in nodes]
    if not cells:
        return "no props"
    s.w, s.d = max(c[0] for c in cells) + 1, max(c[1] for c in cells) + 1
    s.props = [(res_of.get(n[2], ""), pos(n[4]), 0, n[1]) for n in nodes]
    before = [p[0] for p in s.props]
    M.big_trees(s)
    ids = {r: i for i, r in res_of.items()}
    n_ext = len(res_of) + 1
    changed = 0
    for node, old, new in zip(nodes, before, (p[0] for p in s.props)):
        if old == new:
            continue
        if new not in ids:
            n_ext += 1
            ids[new] = "%d_bt" % n_ext
            text = text.replace("\n[node ", '\n[ext_resource type="PackedScene" path="%s" id="%s"]\n[node ' % (new, ids[new]), 1)
        text = text.replace(node[0], node[0].replace('instance=ExtResource("%s")' % node[2], 'instance=ExtResource("%s")' % ids[new]), 1)
        changed += 1
    text = re.sub(r"load_steps=\d+", "load_steps=%d" % (text.count("[ext_resource") + 1), text, 1)
    import time
    for attempt in range(8):                       # an open editor or scanner can hold a scene for a moment on Windows
        try:
            with open(path, "w", encoding="utf-8", newline="\n") as f:
                f.write(text)
            break
        except OSError:
            time.sleep(1)
    else:
        return "could not write"
    return "%d trees changed" % changed


if __name__ == "__main__":
    force = "--force" in sys.argv                  # owner 2027-01-01: hand-edited rooms too
    for p in [a for a in sys.argv[1:] if a != "--force"]:
        print(p, apply(p, force))
