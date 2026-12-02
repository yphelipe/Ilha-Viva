#!/usr/bin/env python3
"""M14 passos sazonais (procedural, sem serviços pagos, seed própria para não alterar os sons existentes de audio_producao.py):
passo_neve (crocante abafado) e passo_folhas (folhas secas do outono). Acrescenta ao MANIFESTO_AUDIO.json. Áudio provisório sem revisão humana."""
import json, wave
from pathlib import Path
import numpy as np
SR = 22050
OUT = Path(__file__).resolve().parents[1] / "godot" / "audio"
rng = np.random.default_rng(1414)
def noise(d): return rng.normal(0, 1, int(round(SR * d)))
def nz(n): return rng.normal(0, 1, n)
def lp(x, k): return np.convolve(x, np.ones(k) / k, mode="same")
def hp(x, k): return x - lp(x, k)
def env(n, a=0.004, r=0.1):
    t = np.arange(n) / SR; return np.minimum(1, t / a) * np.exp(-t / r)
def save(name, x, peak):
    x = x / (np.abs(x).max() + 1e-9) * peak
    with wave.open(str(OUT / f"{name}.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32000).astype("<i2").tobytes())
    return round(len(x) / SR, 2)
man_p = OUT / "MANIFESTO_AUDIO.json"
man = json.loads(man_p.read_text())
# neve: compressão grave e abafada + estalinhos agudos esparsos (cristais)
n = int(SR * 0.16)
body = lp(noise(0.16), 22) * env(n, 0.006, 0.05)
crackle = np.zeros(n)
for k in rng.integers(int(0.01 * SR), int(0.12 * SR), 9):
    m = min(30, n - k)
    crackle[k:k + m] += hp(nz(30), 4)[:m] * rng.uniform(0.1, 0.4) * np.exp(-np.arange(m) / 9.0)
neve = body * 0.8 + crackle * 0.5
man["faixas"]["passo_neve"] = {"duracao_s": save("passo_neve", neve, 0.5)}
# folhas secas: ruído médio-agudo, mais seco e farfalhante, com 2 estalos
n2 = int(SR * 0.2)
ru = hp(noise(0.2), 6) * env(n2, 0.003, 0.07)
ru = lp(ru, 2)
for k in (int(0.02 * SR), int(0.07 * SR)):
    ru[k:k + 60] += hp(nz(60), 3)[:60] * 0.7 * np.exp(-np.arange(60) / 14.0)
man["faixas"]["passo_folhas"] = {"duracao_s": save("passo_folhas", ru, 0.5)}
man_p.write_text(json.dumps(man, indent=1, ensure_ascii=False))
print("ok", man["faixas"]["passo_neve"], man["faixas"]["passo_folhas"])
