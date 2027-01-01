"""Take every beehive out of saved scenes (owner: hives read as non-medieval). Run: python tools/scenes/no_hives_file.py <scene.tscn>..."""
import re
import sys

HIVE = re.compile(r'\[ext_resource type="PackedScene" path="[^"]*map_c_(?:gs_|vb_)?hives_[^"]*" id="([^"]+)"\]\n')


def strip(path):
    text = open(path, encoding="utf-8").read()
    ids = HIVE.findall(text)
    n = 0
    for i in ids:
        text, k = re.subn(r'\[node name="[^"]+" parent="\." instance=ExtResource\("%s"\)\]\ntransform = Transform3D\([^)]*\)\n\n?' % re.escape(i), "", text)
        n += k
    text = HIVE.sub("", text)
    text = re.sub(r"load_steps=\d+", "load_steps=%d" % (text.count("[ext_resource") + 1), text, 1)
    open(path, "w", encoding="utf-8", newline="\n").write(text)
    return n


if __name__ == "__main__":
    for p in sys.argv[1:]:
        print(p, strip(p), "hives removed")
