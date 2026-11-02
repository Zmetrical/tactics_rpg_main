"""Rebuilds the combat and UI sounds in audio/sfx/ from Kenney's CC0 packs. Not part of the game.

    pip install numpy soundfile
    python scripts/tools/build_sfx.py <folder holding rpg-audio, impact-sounds, ui-audio, interface-sounds>

Every output is trimmed, faded, mono 44.1 kHz 16-bit, and set to its PEAK below, so running this twice gives the
same files. Whooshes and the bow string are synthesised from a fixed seed: Kenney's packs have none.
"""
import glob
import os
import sys

import numpy as np
import soundfile as sf

RATE = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "audio", "sfx")

# Target peak in dB per cue. The order to keep: swing < weapon + hit < crit < kill.
PEAK = {
    "swing": -14.0, "swing_blade": -12.0, "swing_heavy": -10.0, "swing_spear": -12.0,
    "arrow_release": -10.0, "crossbow_release": -9.0,
    "hit": -5.0, "crit": -3.0, "kill": -4.0,
    "impact_blade": -6.0, "impact_axe": -5.0, "impact_blunt": -5.0, "impact_spear": -6.0, "impact_arrow": -6.0,
    "ui_click": -10.0, "ui_hover": -16.0, "ui_back": -10.0, "ui_error": -9.0, "ui_turn": -9.0,
    "ui_equip": -9.0, "ui_pickup": -11.0, "ui_gold": -8.0,
}

sources = {}


def src(name, seconds=None, gain_db=0.0):
    """A Kenney file as mono floats at RATE, peak 1, leading silence gone."""
    a, sr = sf.read(sources[name], always_2d=True)
    m = a.mean(axis=1)
    if sr != RATE:
        m = np.interp(np.arange(int(m.size * RATE / sr)) * sr / RATE, np.arange(m.size), m)
    m = m / max(np.abs(m).max(), 1e-9)
    start = int(np.argmax(np.abs(m) > 0.01))
    m = m[start:]
    if seconds is not None:
        m = fade_out(m[: int(seconds * RATE)], 0.03)
    return m * 10 ** (gain_db / 20)


def fade_out(m, seconds):
    n = min(int(seconds * RATE), m.size)
    if n > 0:
        m = m.copy()
        m[-n:] *= np.linspace(1, 0, n)
    return m


def mix(*layers):
    """Layers start together unless given as (samples, delay_seconds)."""
    pairs = [(l, 0.0) if isinstance(l, np.ndarray) else l for l in layers]
    out = np.zeros(max(l.size + int(d * RATE) for l, d in pairs))
    for l, d in pairs:
        i = int(d * RATE)
        out[i : i + l.size] += l
    return out


def one_pole_lowpass(x, cutoff):
    """cutoff is an array of Hz per sample."""
    a = 1 - np.exp(-2 * np.pi * cutoff / RATE)
    y = np.zeros_like(x)
    s = 0.0
    for i in range(x.size):
        s += a[i] * (x[i] - s)
        y[i] = s
    return y


def whoosh(seed, seconds, low_hz, high_hz, peak_at=0.45):
    """Noise whose brightness and level rise, then fall, like something passing the ear."""
    rng = np.random.default_rng(seed)
    n = int(seconds * RATE)
    t = np.linspace(0, 1, n)
    shape = np.where(t < peak_at, t / peak_at, (1 - t) / (1 - peak_at)) ** 2
    bright = one_pole_lowpass(rng.standard_normal(n), low_hz + (high_hz - low_hz) * shape)
    dull = one_pole_lowpass(bright, np.full(n, low_hz * 0.5))
    return (bright - dull) * shape


def bow_string(seed, hz=165.0, seconds=0.28):
    """A plucked string (Karplus-Strong), the dry snap of a released bow."""
    rng = np.random.default_rng(seed)
    period = int(RATE / hz)
    n = int(seconds * RATE)
    y = np.zeros(n)
    y[:period] = rng.uniform(-1, 1, period)
    for i in range(period, n):
        y[i] = 0.5 * 0.985 * (y[i - period] + y[i - period - 1 if i > period else i - period])
    return y * np.exp(-np.linspace(0, 6, n))


def write(name, cue, m):
    # Trim the tail, leave no click at either end, set the level.
    above = np.nonzero(np.abs(m) > np.abs(m).max() * 0.004)[0]
    m = m[: above[-1] + 1]
    m = fade_out(m, min(0.03, m.size / RATE / 3))
    m = m / max(np.abs(m).max(), 1e-9) * 10 ** (PEAK[cue] / 20)
    sf.write(os.path.join(OUT, name + ".wav"), m, RATE, subtype="PCM_16")
    print(f"{name:20} {m.size / RATE:5.2f}s peak {PEAK[cue]:6.1f}")


def build():
    for i, seed in enumerate((11, 12), 1):
        write(f"swing_{i}", "swing", whoosh(seed, 0.2, 500, 3500))
    for i, seed in enumerate((21, 22, 23), 1):
        write(f"swing_blade_{i}", "swing_blade", mix(whoosh(seed, 0.24, 1200, 9000), src(f"drawKnife{1 + i % 2}", 0.2, -16)))
    for i, seed in enumerate((31, 32, 33), 1):
        write(f"swing_heavy_{i}", "swing_heavy", whoosh(seed, 0.38, 200, 2200, 0.55))
    for i, seed in enumerate((41, 42), 1):
        write(f"swing_spear_{i}", "swing_spear", whoosh(seed, 0.17, 800, 6000, 0.3))
    for i, seed in enumerate((51, 52), 1):
        write(f"arrow_release_{i}", "arrow_release", mix(bow_string(seed, 150 + 25 * i), (whoosh(seed, 0.16, 1500, 8000, 0.25), 0.015)))
    for i, seed in enumerate((61, 62), 1):
        write(f"crossbow_release_{i}", "crossbow_release", mix(src("metalLatch", 0.15), src(f"impactWood_light_00{i}", 0.2, -3), (whoosh(seed, 0.14, 1500, 8000, 0.25), 0.02)))

    for i in range(5):
        write(f"hit_{i + 1}", "hit", mix(src(f"impactPunch_medium_00{i}"), src(f"impactSoft_medium_00{i}", None, -5)))
    for i in range(3):
        write(f"crit_{i + 1}", "crit", mix(src(f"impactPunch_heavy_00{i}"), src(f"impactSoft_heavy_00{i}", None, -3)))
    write("kill_1", "kill", mix(src("knifeSlice2", 0.4), src("impactPlate_heavy_001", None, -4)))
    write("kill_2", "kill", mix(src("knifeSlice", 0.4), src("impactPlate_heavy_003", None, -4)))

    write("impact_blade_1", "impact_blade", mix(src("knifeSlice2", 0.22), src("impactMetal_light_001", None, -10)))
    write("impact_blade_2", "impact_blade", mix(src("knifeSlice", 0.22), src("impactMetal_light_004", None, -10)))
    write("impact_blade_3", "impact_blade", mix(src("knifeSlice2", 0.18), src("impactMetal_medium_001", None, -10)))
    for i in range(3):
        write(f"impact_axe_{i + 1}", "impact_axe", mix(src("chop"), src(f"impactWood_heavy_00{i}", None, -3), src(f"impactMetal_heavy_00{i}", None, -10)))
    for i in range(3):
        write(f"impact_blunt_{i + 1}", "impact_blunt", mix(src(f"impactMetal_heavy_00{i + 2}"), src(f"impactWood_heavy_00{i + 2}", None, -2)))
    for i in range(3):
        write(f"impact_spear_{i + 1}", "impact_spear", mix(src(f"impactMetal_medium_00{i * 2}", 0.15), src("knifeSlice", 0.1, -6)))
    for i in range(3):
        write(f"impact_arrow_{i + 1}", "impact_arrow", mix(src(f"impactWood_medium_00{i}", 0.2), src(f"impactTin_medium_00{i}", 0.08, -12)))

    write("ui_click_1", "ui_click", src("click2"))
    write("ui_click_2", "ui_click", src("click1"))
    write("ui_hover", "ui_hover", src("rollover2"))
    write("ui_back", "ui_back", src("back_002"))
    write("ui_error", "ui_error", src("error_008"))
    write("ui_turn", "ui_turn", src("bong_001"))
    write("ui_equip_1", "ui_equip", mix(src("metalClick", 0.25), src("beltHandle1", None, -8)))
    write("ui_equip_2", "ui_equip", mix(src("metalClick", 0.25), src("beltHandle2", 0.3, -8)))
    write("ui_pickup", "ui_pickup", src("handleSmallLeather"))
    write("ui_gold_1", "ui_gold", src("handleCoins", 0.5))
    write("ui_gold_2", "ui_gold", src("handleCoins2"))


if __name__ == "__main__":
    for path in glob.glob(os.path.join(sys.argv[1], "**", "*.ogg"), recursive=True):
        sources.setdefault(os.path.basename(path)[:-4], path)
    build()
