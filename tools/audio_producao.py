#!/usr/bin/env python3
"""Áudio original procedural do Ilha Viva (M08): 3 temas curtos em laço (violão sintetizado por Karplus-Strong + piano suave, composição própria),
efeitos de ferramentas/passos/porta/UI e ambientes (grilos, chuva, rio). Sem serviços pagos, sem samples de terceiros, sem melodias de jogos de referência.
É áudio PROVISÓRIO de produção (sem revisão humana). Saída: godot/audio/*.ogg|wav + godot/audio/MANIFESTO_AUDIO.json. Determinístico (seed fixa)."""
import json, subprocess, wave, shutil
from pathlib import Path
import numpy as np
SR = 22050
OUT = Path(__file__).resolve().parents[1] / "godot" / "audio"
OUT.mkdir(exist_ok=True)
rng = np.random.default_rng(11)
man = {"schema": 1, "nota": "Áudio original procedural provisório; revisão humana pendente.", "faixas": {}}

def mid2f(m): return 440.0 * 2 ** ((m - 69) / 12)
def pluck(freq, dur, decay=0.996):
    n = int(SR * dur); N = max(2, int(SR / freq))
    buf = rng.uniform(-1, 1, N); out = np.zeros(n)
    for i in range(n):
        out[i] = buf[i % N]
        buf[i % N] = decay * 0.5 * (buf[i % N] + buf[(i + 1) % N])
    return out
def piano(freq, dur):
    t = np.arange(int(SR * dur)) / SR
    s = sum(a * np.sin(2 * np.pi * freq * k * t) * np.exp(-t * (1.6 + k * 1.1)) for k, a in ((1, 1.0), (2, 0.42), (3, 0.2), (4, 0.1)))
    return s * np.minimum(1, t * 200)
def add(buf, snd, start, gain):
    i = int(start * SR); e = min(len(buf), i + len(snd))
    if i < len(buf): buf[i:e] += snd[:e - i] * gain
def reverb(x, mix=0.22):
    out = x.copy()
    for d, g in ((0.037, 0.45), (0.071, 0.32), (0.113, 0.22)):
        k = int(d * SR); out[k:] += x[:-k] * g * mix * 2
    return out
def save(name, x, ogg=True, peak=0.8):
    x = x / (np.abs(x).max() + 1e-9) * peak
    pcm = (x * 32000).astype("<i2")
    wav = OUT / f"{name}.wav"
    with wave.open(str(wav), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
    if ogg and shutil.which("ffmpeg"):
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(wav), "-c:a", "libvorbis", "-q:a", "3", str(OUT / f"{name}.ogg")], check=True)
        wav.unlink()
    man["faixas"][name] = {"duracao_s": round(len(x) / SR, 1)}

# ---------------------------------------------------------------- música
CH = {"G": [43, 50, 55, 59], "Em": [40, 47, 52, 55], "C": [48, 55, 60, 64], "D": [50, 57, 62, 66], "Am": [45, 52, 57, 60], "F": [41, 48, 53, 57], "E": [40, 47, 52, 56]}
def tema(name, bpm, prog, melody, guitar_gain=0.55, piano_gain=0.5, swing=0.0, melody_inst="piano"):
    beat = 60.0 / bpm; bar = 4 * beat
    total = bar * len(prog)
    buf = np.zeros(int(SR * (total + 2.5)))
    pat = [0, 1, 2, 3, 2, 1, 2, 3]
    for b, ch in enumerate(prog):
        notes = CH[ch]
        for i, p in enumerate(pat):
            t0 = b * bar + i * beat / 2 + (swing * beat / 4 if i % 2 else 0)
            f = mid2f(notes[p] + (12 if p == 0 and i == 0 else 0))
            add(buf, pluck(f, 1.1), t0, guitar_gain * (0.9 if i % 4 else 1.15))
        add(buf, piano(mid2f(notes[0] - 12), 2.6), b * bar, piano_gain * 0.5)     # baixo suave
    for (bar_i, beat_i, m, d) in melody:
        t0 = bar_i * bar + beat_i * beat
        add(buf, piano(mid2f(m), d * beat + 0.8) if melody_inst == "piano" else pluck(mid2f(m), 1.4), t0, piano_gain)
    # laço: a cauda (reverberação) soma-se ao início
    tail = buf[int(SR * total):]; buf = buf[:int(SR * total)]
    buf[:len(tail)] += tail
    return reverb(buf)
# melodia própria (pentatônica de Sol com notas de acorde): (compasso, tempo, nota MIDI, duração em tempos)
MEL_A = [(0, 0, 71, 1.5), (0, 1.5, 69, 0.5), (0, 2, 67, 2), (1, 0, 67, 1), (1, 1, 71, 1), (1, 2, 76, 2), (2, 0, 76, 1.5), (2, 1.5, 74, 0.5), (2, 2, 72, 2), (3, 0, 74, 1), (3, 1, 69, 1), (3, 2, 66, 2),
         (4, 0, 71, 1), (4, 1, 74, 1), (4, 2, 79, 2), (5, 0, 76, 1.5), (5, 1.5, 74, 0.5), (5, 2, 71, 2), (6, 0, 72, 1), (6, 1, 76, 1), (6, 2, 79, 1), (6, 3, 76, 1), (7, 0, 74, 4)]
MEL_B = [(i + 8, b, m, d) for (i, b, m, d) in MEL_A[:12]] + [(12, 0, 76, 2), (12, 2, 74, 1), (12, 3, 72, 1), (13, 0, 71, 2), (13, 2, 67, 2), (14, 0, 74, 2), (14, 2, 69, 2), (15, 0, 67, 4)]
save("tema_vale", tema("tema_vale", 84, ["G", "Em", "C", "D", "G", "Em", "C", "D", "C", "G", "Am", "D", "C", "G", "D", "G"], MEL_A + MEL_B))
MEL_N = [(0, 0, 69, 3), (0, 3, 67, 1), (1, 0, 65, 4), (2, 0, 72, 3), (2, 3, 71, 1), (3, 0, 68, 4), (4, 0, 69, 2), (4, 2, 72, 2), (5, 0, 77, 3), (5, 3, 76, 1), (6, 0, 72, 2), (6, 2, 71, 2), (7, 0, 69, 4)]
save("tema_noite", tema("tema_noite", 58, ["Am", "F", "C", "E", "Am", "F", "C", "E"], MEL_N, guitar_gain=0.18, piano_gain=0.7))
MEL_T = [(0, 0, 67, 2), (0, 2, 71, 2), (1, 0, 76, 3), (1, 3, 74, 1), (2, 0, 72, 2), (2, 2, 69, 2), (3, 0, 74, 4), (4, 0, 67, 2), (4, 2, 71, 2), (5, 0, 79, 3), (5, 3, 76, 1), (6, 0, 72, 2), (6, 2, 74, 2), (7, 0, 71, 4)]
save("tema_titulo", tema("tema_titulo", 72, ["G", "Em", "C", "D", "G", "Em", "C", "D"], MEL_T, guitar_gain=0.5, piano_gain=0.6))

# ---------------------------------------------------------------- efeitos
def noise(d): return rng.normal(0, 1, int(SR * d))
def lp(x, k): return np.convolve(x, np.ones(k) / k, mode="same")
def env(n, a=0.005, r=0.1):
    t = np.arange(n) / SR; return np.minimum(1, t / a) * np.exp(-t / r)
def sfx(name, x, peak=0.7): save(name, x, ogg=False, peak=peak)
n = noise(0.12); sfx("passo_grama", lp(n, 14) * env(len(n), 0.004, 0.035), 0.5)
n = noise(0.14); sfx("passo_terra", (lp(n, 6) * 0.7 + 0.3 * lp(noise(0.14), 30)) * env(len(n), 0.003, 0.04), 0.55)
t = np.arange(int(SR * 0.35)) / SR
sfx("enxada_impacto", (np.sin(2 * np.pi * 70 * t) * np.exp(-t * 18) + 0.6 * lp(noise(0.35), 8) * np.exp(-t * 28)), 0.8)
sfx("machado_impacto", (np.sin(2 * np.pi * 180 * t) * np.exp(-t * 30) + 0.8 * lp(noise(0.35), 3) * np.exp(-t * 55) + 0.4 * np.sin(2 * np.pi * 95 * t) * np.exp(-t * 14)), 0.85)
t2 = np.arange(int(SR * 0.4)) / SR; sw = lp(noise(0.4), 4) * np.sin(np.pi * np.minimum(1, t2 / 0.4)) ** 2
sfx("foice_corte", sw * (1 - lp(noise(0.4), 40) * 0.0), 0.6)
t3 = np.arange(int(SR * 1.0)) / SR; wat = lp(noise(1.0), 3) * np.minimum(1, t3 / 0.1) * np.exp(-t3 * 1.4) * (0.7 + 0.3 * np.sin(2 * np.pi * 9 * t3))
sfx("regador_agua", wat, 0.55)
t4 = np.arange(int(SR * 0.7)) / SR; f = 90 + 40 * np.sin(2 * np.pi * 2 * t4) + 120 * (t4 / 0.7); door = np.sign(np.sin(np.cumsum(2 * np.pi * f / SR))) * 0.25 + lp(noise(0.7), 5) * 0.3
sfx("porta_rangendo", door * np.sin(np.pi * t4 / 0.7) ** 0.6, 0.5)
def blip(fs, d=0.09, a=0.002):
    t = np.arange(int(SR * d)) / SR; return sum(np.sin(2 * np.pi * f * t) for f in fs) * env(len(t), a, d / 3)
sfx("ui_click", blip([880], 0.05), 0.5); sfx("ui_confirmar", np.concatenate([blip([660], 0.08), blip([990], 0.12)]), 0.55); sfx("ui_cancelar", np.concatenate([blip([520], 0.07), blip([390], 0.12)]), 0.5)
sfx("moeda", np.concatenate([blip([1319, 2637], 0.07), blip([1760, 3520], 0.2)]), 0.5)
sfx("coletar", blip([392, 784], 0.12), 0.5)
def cluck():
    t = np.arange(int(SR * 0.09)) / SR; f = 700 + 500 * t / 0.09; return np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(t), 0.004, 0.03)
sfx("galinha", np.concatenate([cluck(), np.zeros(int(SR * 0.05)), cluck() * 0.8, np.zeros(int(SR * 0.04)), cluck() * 0.6]), 0.45)
# ambientes em laço (10 s, ponta com fade cruzado)
def loopfix(x, f=0.4):
    k = int(f * SR); r = np.linspace(0, 1, k); x = x.copy(); x[:k] = x[:k] * r + x[-k:] * (1 - r); return x[:-k]
n = noise(10.0 + 0.4); chuva = lp(n, 2) * (0.7 + 0.3 * lp(noise(10.4), 900)); save("ambiente_chuva", loopfix(chuva), ogg=False, peak=0.5)
t = np.arange(int(SR * 10.4)) / SR; gr = np.zeros_like(t)
for c0 in np.arange(0.1, 10.2, 0.31):
    seg = int(SR * 0.05); tt = np.arange(seg) / SR; gr[int(c0 * SR):int(c0 * SR) + seg] += np.sin(2 * np.pi * 4300 * tt) * np.sin(np.pi * tt / 0.05) * 0.6
save("ambiente_grilos", loopfix(gr + lp(noise(10.4), 60) * 0.05), ogg=False, peak=0.35)
rio = lp(noise(10.4), 5) * (0.55 + 0.45 * lp(noise(10.4), 1200)); save("ambiente_rio", loopfix(rio), ogg=False, peak=0.4)

# ---------------------------------------------------------------- M12: temas por estação e festa (composição própria, laços curtos)
CH.update({"Dm": [38, 45, 50, 53], "Bb": [46, 53, 58, 62]})
MEL_O = [(0, 0, 76, 2), (0, 2, 79, 1), (0, 3, 76, 1), (1, 0, 74, 3), (1, 3, 71, 1), (2, 0, 72, 2), (2, 2, 74, 2), (3, 0, 71, 4),
         (4, 0, 76, 1), (4, 1, 79, 1), (4, 2, 83, 2), (5, 0, 81, 2), (5, 2, 79, 2), (6, 0, 74, 2), (6, 2, 76, 1), (6, 3, 74, 1), (7, 0, 76, 4)]
save("tema_outono", tema("tema_outono", 66, ["Em", "C", "G", "D", "Em", "C", "G", "D"], MEL_O, guitar_gain=0.6, piano_gain=0.42, melody_inst="pluck"))
MEL_I = [(0, 0, 74, 4), (1, 0, 72, 2), (1, 2, 69, 2), (2, 0, 77, 4), (3, 0, 76, 2), (3, 2, 72, 2), (4, 0, 74, 3), (4, 3, 77, 1), (5, 0, 72, 4), (6, 0, 74, 2), (6, 2, 69, 2), (7, 0, 69, 4)]
save("tema_inverno", tema("tema_inverno", 50, ["Dm", "Bb", "F", "C", "Dm", "Bb", "F", "C"], MEL_I, guitar_gain=0.12, piano_gain=0.75))
MEL_F = [(0, 0, 79, 1), (0, 1, 83, 1), (0, 2, 86, 1), (0, 3, 83, 1), (1, 0, 84, 2), (1, 2, 81, 1), (1, 3, 84, 1), (2, 0, 83, 1), (2, 1, 79, 1), (2, 2, 74, 2), (3, 0, 79, 3), (3, 3, 74, 1),
         (4, 0, 79, 1), (4, 1, 83, 1), (4, 2, 86, 1), (4, 3, 88, 1), (5, 0, 84, 2), (5, 2, 88, 1), (5, 3, 84, 1), (6, 0, 83, 1), (6, 1, 81, 1), (6, 2, 79, 2), (7, 0, 79, 4)]
save("tema_festa", tema("tema_festa", 112, ["G", "C", "G", "D", "G", "C", "D", "G"], MEL_F, guitar_gain=0.62, piano_gain=0.45, swing=0.35, melody_inst="pluck"))
# ---------------------------------------------------------------- M12: passos por superfície, respingo, ordenha, galo, sino
n = noise(0.18); sfx("passo_lama", (lp(n, 22) * 0.9 + 0.35 * lp(noise(0.18), 80)) * env(len(n), 0.006, 0.06) * (0.8 + 0.2 * np.sin(2 * np.pi * 30 * np.arange(len(n)) / SR)), 0.55)
n = noise(0.14); sfx("passo_areia", lp(n, 4) * env(len(n), 0.002, 0.03) * 0.8 + 0.25 * lp(noise(0.14), 2) * env(len(n), 0.002, 0.05), 0.5)
t5 = np.arange(int(SR * 0.45)) / SR; sfx("respingo", (lp(noise(0.45), 3) * np.exp(-t5 * 9) + 0.5 * lp(noise(0.45), 18) * np.exp(-t5 * 5)) * np.minimum(1, t5 / 0.01), 0.6)
t6 = np.arange(int(SR * 0.9)) / SR; ord_ = np.zeros_like(t6)
for k, c0 in enumerate([0.0, 0.22, 0.44, 0.66]):
    seg = int(SR * 0.16); tt = np.arange(seg) / SR
    ord_[int(c0 * SR):int(c0 * SR) + seg] += (lp(noise(0.16), 5) * np.exp(-tt * 22) + 0.4 * np.sin(2 * np.pi * (260 + 90 * k) * tt) * np.exp(-tt * 30)) * (0.8 - 0.1 * k)
sfx("ordenha", ord_, 0.55)
def crow():
    t = np.arange(int(SR * 1.1)) / SR; f = np.interp(t, [0, 0.12, 0.3, 0.55, 0.8, 1.1], [520, 900, 760, 940, 620, 380]); g = np.sin(2 * np.pi * np.cumsum(f) / SR) + 0.4 * np.sin(4 * np.pi * np.cumsum(f) / SR)
    return g * np.sin(np.pi * np.minimum(1, t / 1.1)) ** 0.7 * (0.8 + 0.2 * np.sin(2 * np.pi * 14 * t))
sfx("galo", crow(), 0.5)
t7 = np.arange(int(SR * 1.6)) / SR; sino = (np.sin(2 * np.pi * 880 * t7) + 0.5 * np.sin(2 * np.pi * 1320 * t7) + 0.3 * np.sin(2 * np.pi * 2350 * t7)) * np.exp(-t7 * 2.6) * np.minimum(1, t7 / 0.003)
sfx("sino", sino, 0.5)
(OUT / "MANIFESTO_AUDIO.json").write_text(json.dumps(man, indent=1, ensure_ascii=False))
print(len(man["faixas"]), "faixas", sum(p.stat().st_size for p in OUT.iterdir()) // 1024, "KB")
