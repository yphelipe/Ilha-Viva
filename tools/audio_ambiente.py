#!/usr/bin/env python3
"""Ambiente sonoro procedural (sem serviços pagos): vento suave + passarinhos de manhã, laço de 10 s sem emenda audível.
Saída: godot/audio/vento_vale.wav (mono, 16 kHz, 16 bits). Determinístico (seed fixa)."""
import wave, numpy as np
from pathlib import Path
SR = 16000
DUR = 10.0
rng = np.random.default_rng(7)
n = int(SR * DUR)
t = np.arange(n) / SR
# vento: ruído branco filtrado (média móvel longa) modulado por rajadas lentas periódicas (período divide 10 s => laço)
w = rng.normal(0, 1, n)
k = 220
wind = np.convolve(w, np.ones(k) / k, mode="same")
wind = wind / (np.abs(wind).max() + 1e-9)
gust = 0.55 + 0.35 * np.sin(2 * np.pi * t / 10.0 + 1.0) + 0.1 * np.sin(2 * np.pi * t / 2.5)
wind = wind * gust * 0.55
# passarinhos: gorjeios curtos (varredura de seno) em instantes fixos
bird = np.zeros(n)
for start, f0, f1, dur in [(1.2, 3200, 4300, 0.16), (1.45, 3500, 4600, 0.14), (3.9, 2900, 3900, 0.2), (4.2, 3300, 4200, 0.12), (6.8, 3600, 4700, 0.15), (7.05, 3100, 4400, 0.18), (8.6, 2800, 3700, 0.22)]:
    m = int(dur * SR)
    tt = np.arange(m) / SR
    f = np.linspace(f0, f1, m)
    env = np.sin(np.pi * np.arange(m) / m) ** 2
    s = np.sin(2 * np.pi * np.cumsum(f) / SR) * env * 0.16
    i = int(start * SR)
    bird[i:i + m] += s
mix = wind + bird
# fade circular de 0,3 s nas pontas para o laço não estalar
f = int(0.3 * SR)
ramp = np.linspace(0, 1, f)
mix[:f] = mix[:f] * ramp + mix[-f:][::-1] * 0 * (1 - ramp)
mix[-f:] = mix[-f:] * ramp[::-1]
mix = np.clip(mix, -1, 1)
out = Path(__file__).resolve().parents[1] / "godot" / "audio"
out.mkdir(exist_ok=True)
with wave.open(str(out / "vento_vale.wav"), "wb") as wf:
    wf.setnchannels(1)
    wf.setsampwidth(2)
    wf.setframerate(SR)
    wf.writeframes((mix * 32000).astype("<i2").tobytes())
print("audio:", out / "vento_vale.wav")
