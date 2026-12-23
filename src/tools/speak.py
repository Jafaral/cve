# speak.py model.onnx voices-dir lines.txt out-dir : runs the speech model Kokoro-82M.
# Reads lines "name<TAB>voice<TAB>speed<TAB>text"; writes name.raw, 16-bit samples, 24000 a second.
import sys, numpy as np
from kokoro_onnx import Kokoro
model, voices, lines, out = sys.argv[1:]
rows = [l.rstrip("\n").split("\t") for l in open(lines, encoding="utf-8") if l.strip()]
names = sorted({r[1] for r in rows})
np.savez(out + "/voices.npz", **{v: np.fromfile(f"{voices}/{v}.bin", dtype=np.float32).reshape(-1, 1, 256) for v in names})
k = Kokoro(model, out + "/voices.npz")
for name, voice, speed, text in rows:
    s, rate = k.create(text, voice=voice, speed=float(speed), lang="en-gb" if voice[0] == "b" else "en-us")
    assert rate == 24000
    (s.clip(-1, 1) * 32767).astype("<i2").tofile(f"{out}/{name}.raw")
