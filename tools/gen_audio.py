#!/usr/bin/env python3
"""Gera o audio do jogo proceduralmente (numpy, determinista, custo zero). WAV 16 bit mono 22050 Hz em godot/audio/.
Tudo aqui e SINTETICO e conta como audio provisorio de producao propria (sem asset de terceiros); o manifesto registra a origem.
Uso: python3 tools/gen_audio.py  (idempotente; rerodar gera os mesmos bytes)"""
import json, os, wave, zlib, hashlib
import numpy as np

SR = 22050
OUT = os.environ.get("AUDIO_OUT") or os.path.join(os.path.dirname(__file__), "..", "godot", "audio")
os.makedirs(OUT, exist_ok=True)
manifest = {}

def rng(nome):
    return np.random.default_rng(zlib.crc32(nome.encode()))

def t_(dur):
    return np.arange(int(SR * dur)) / SR

def env(n, a=0.005, d=0.1, curva=3.0):
    """ataque linear curto + decaimento exponencial"""
    e = np.exp(-curva * np.arange(n) / max(1, int(d * SR)))
    na = max(1, int(a * SR))
    e[:na] *= np.linspace(0, 1, na)
    return e

def banda(x, lo, hi):
    X = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / SR)
    m = ((f >= lo) & (f <= hi)).astype(float)
    # bordas suaves
    k = max(3, int(len(f) * 0.002))
    m = np.convolve(m, np.hanning(2 * k + 1) / np.hanning(2 * k + 1).sum(), mode="same")
    return np.fft.irfft(X * m, len(x))

def norm(x, pico=0.8):
    m = np.max(np.abs(x))
    return x * (pico / m) if m > 0 else x

def salvar(nome, x, loop=False, categoria="efeito", descricao=""):
    x = np.clip(x, -1, 1)
    pcm = (x * 32767).astype("<i2")
    with wave.open(os.path.join(OUT, nome + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(pcm.tobytes())
    manifest[nome + ".wav"] = {"categoria": categoria, "loop": loop, "duracao_s": round(len(x) / SR, 2), "origem": "sintese procedural (tools/gen_audio.py)", "provisorio": True, "descricao": descricao,
                              "sha256": hashlib.sha256(pcm.tobytes()).hexdigest()[:16]}

def loop_perfeito(x, cross=0.5):
    """cruza o final com o inicio para o loop nao estalar"""
    n = int(SR * cross)
    y = x[:-n].copy()
    fade = np.linspace(0, 1, n)
    y[:n] = y[:n] * fade + x[-n:] * (1 - fade)
    return y

def sino(f, dur, vol=1.0, parciais=(1, 2.76, 5.4), amp=(1, 0.35, 0.12), d=0.25):
    tt = t_(dur)
    x = sum(a * np.sin(2 * np.pi * f * p * tt) for p, a in zip(parciais, amp))
    return vol * x * env(len(tt), 0.002, d, 5.0)

# ----------------------------------------------------------------- passos
for i in range(3):
    r = rng("passo_grama%d" % i)
    n = int(SR * 0.10)
    x = banda(r.standard_normal(n), 500 + 120 * i, 3200) * env(n, 0.004, 0.045, 4)
    salvar("passo_grama_%d" % i, norm(x, 0.35), descricao="passo em grama (ruido de folhas)")
    x = banda(r.standard_normal(n), 250, 1800 + 150 * i) * env(n, 0.003, 0.05, 4) + 0.25 * np.sin(2 * np.pi * (110 + 10 * i) * t_(0.10)) * env(n, 0.002, 0.04, 5)
    salvar("passo_terra_%d" % i, norm(x, 0.38), descricao="passo em terra batida")
    tt = t_(0.12)
    x = np.sin(2 * np.pi * (160 + 15 * i) * tt) * env(len(tt), 0.001, 0.05, 6) + 0.4 * banda(r.standard_normal(len(tt)), 900, 4000) * env(len(tt), 0.001, 0.015, 8)
    salvar("passo_madeira_%d" % i, norm(x, 0.4), descricao="passo no piso de madeira da casa")

# ----------------------------------------------------------------- ferramentas e acoes
r = rng("enxada"); tt = t_(0.28)
x = np.sin(2 * np.pi * (130 - 60 * tt / 0.28) * tt) * env(len(tt), 0.002, 0.09, 5) + 0.7 * banda(r.standard_normal(len(tt)), 300, 2500) * env(len(tt), 0.003, 0.14, 4)
salvar("enxada", norm(x, 0.7), descricao="enxada batendo e revirando a terra")
r = rng("regador"); tt = t_(0.55)
x = banda(r.standard_normal(len(tt)), 1200, 5500) * (0.6 + 0.4 * np.sin(2 * np.pi * 11 * tt)) * np.minimum(1, tt / 0.05) * np.exp(-2.0 * np.maximum(0, tt - 0.3))
salvar("regador", norm(x, 0.5), descricao="agua saindo do regador")
r = rng("encher"); tt = t_(0.6)
x = banda(r.standard_normal(len(tt)), 400, 2500) * (0.5 + 0.5 * np.sin(2 * np.pi * 5 * tt + 1)) * np.minimum(1, tt / 0.1) * np.exp(-1.5 * np.maximum(0, tt - 0.35))
x += 0.3 * np.sin(2 * np.pi * (500 + 700 * tt / 0.6) * tt) * env(len(tt), 0.02, 0.5, 3)
salvar("encher", norm(x, 0.5), descricao="regador enchendo na lagoa (borbulhas subindo)")
r = rng("plantar"); tt = t_(0.18)
x = np.sin(2 * np.pi * 95 * tt) * env(len(tt), 0.002, 0.06, 5) + 0.5 * banda(r.standard_normal(len(tt)), 200, 1200) * env(len(tt), 0.002, 0.07, 5)
salvar("plantar", norm(x, 0.5), descricao="semente e terra (toque macio)")
r = rng("colher"); tt = t_(0.3)
x = np.sin(2 * np.pi * (500 + 500 * np.minimum(1, tt / 0.1)) * tt) * env(len(tt), 0.002, 0.08, 6) * 0.6 + 0.5 * banda(r.standard_normal(len(tt)), 1500, 6000) * env(len(tt), 0.002, 0.12, 5)
salvar("colher", norm(x, 0.55), descricao="colheita: estalo e folhas")
r = rng("flor"); tt = t_(0.22)
x = sino(1175, 0.22, 0.6, (1, 2.0, 3.0), (1, 0.3, 0.1), 0.12) + 0.2 * banda(r.standard_normal(len(tt)), 2000, 7000) * env(len(tt), 0.002, 0.05, 6)
salvar("flor", norm(x, 0.4), descricao="colher flor silvestre (brilho curto)")
r = rng("ovo"); tt = t_(0.2)
x = sino(880, 0.2, 0.5, (1, 1.5), (1, 0.4), 0.08) + 0.4 * banda(r.standard_normal(len(tt)), 600, 2500) * env(len(tt), 0.001, 0.03, 8)
salvar("ovo", norm(x, 0.4), descricao="ovos na cesta")
r = rng("racao"); tt = t_(0.35)
x = np.zeros(len(tt))
for k in range(9):
    p = int(r.uniform(0, 0.28) * SR); m = int(0.025 * SR)
    x[p:p + m] += banda(r.standard_normal(m), 1800, 7000) * env(m, 0.001, 0.01, 5)
salvar("racao", norm(x, 0.5), descricao="grãos de ração caindo no cocho")
salvar("moeda", norm(sino(1318, 0.35, 1, (1, 2.01), (1, 0.4), 0.18)[: int(SR * 0.35)] + np.concatenate([np.zeros(int(0.07 * SR)), sino(1760, 0.28, 0.8, (1, 2.01), (1, 0.4), 0.2)])[: int(SR * 0.35)], 0.5), descricao="moedas (compra/venda)")
r = rng("comer"); tt = t_(0.45)
x = np.zeros(len(tt))
for p0 in (0.0, 0.14, 0.27):
    p = int(p0 * SR); m = int(0.09 * SR)
    x[p:p + m] += banda(r.standard_normal(m), 400, 3500) * env(m, 0.002, 0.04, 5)
salvar("comer", norm(x, 0.5), descricao="mordidas")
r = rng("fogao"); tt = t_(0.9)
x = banda(r.standard_normal(len(tt)), 3000, 9500) * (0.5 + 0.5 * r.random(len(tt)) ** 4) * np.minimum(1, tt / 0.05) * np.exp(-1.6 * np.maximum(0, tt - 0.4))
salvar("cozinhar", norm(x, 0.5), descricao="fritura/chiado no fogão")
r = rng("lancar"); tt = t_(0.5)
x = banda(r.standard_normal(len(tt)), 800, 5000) * np.sin(np.pi * np.minimum(1, tt / 0.25)) * (tt < 0.25) * 0.6
p = int(0.28 * SR); m = len(tt) - p; t2 = np.arange(m) / SR
x[p:] += (np.sin(2 * np.pi * (700 - 1500 * t2) * t2) * env(m, 0.002, 0.07, 6) + 0.5 * banda(r.standard_normal(m), 500, 3000) * env(m, 0.002, 0.09, 5))
salvar("pesca_lancar", norm(x, 0.55), descricao="linha cortando o ar e boia caindo na água")
tt = t_(0.18)
salvar("pesca_mordida", norm(np.sin(2 * np.pi * (420 - 600 * tt) * tt) * env(len(tt), 0.001, 0.06, 6), 0.7), descricao="peixe belisca a isca (plop)")
notas = [523.25, 659.25, 783.99, 1046.5]
x = np.zeros(int(SR * 0.9))
for i, f in enumerate(notas):
    s = sino(f, 0.5, 0.7, (1, 2.0, 3.0), (1, 0.25, 0.1), 0.25); p = int(i * 0.1 * SR); x[p:p + len(s)] += s[: len(x) - p]
salvar("pesca_pegou", norm(x, 0.5), descricao="peixe fisgado (arpejo alegre)")
x = np.zeros(int(SR * 0.6))
for i, f in enumerate([392.0, 311.13]):
    s = sino(f, 0.4, 0.6, (1, 2.0), (1, 0.3), 0.2); p = int(i * 0.15 * SR); x[p:p + len(s)] += s[: len(x) - p]
salvar("pesca_escapou", norm(x, 0.45), descricao="peixe escapou (duas notas descendo)")
x = np.zeros(int(SR * 1.1))
for i, f in enumerate([523.25, 659.25, 783.99, 1046.5, 1318.5]):
    s = sino(f, 0.6, 0.7, (1, 2.0, 4.0), (1, 0.3, 0.1), 0.3); p = int(i * 0.09 * SR); x[p:p + len(s)] += s[: len(x) - p]
salvar("nivel", norm(x, 0.55), descricao="subiu de nivel de pericia")
r = rng("clique"); tt = t_(0.05)
salvar("clique", norm(np.sin(2 * np.pi * 1000 * tt) * env(len(tt), 0.001, 0.02, 6), 0.4), categoria="ui", descricao="clique de botao")
tt = t_(0.07)
salvar("fala", norm(np.sin(2 * np.pi * 380 * tt) * env(len(tt), 0.003, 0.04, 4) + 0.3 * np.sin(2 * np.pi * 760 * tt) * env(len(tt), 0.003, 0.04, 4), 0.35), categoria="ui", descricao="bip curto de dialogo")
r = rng("porta"); tt = t_(0.35)
x = np.sin(2 * np.pi * 90 * tt) * env(len(tt), 0.002, 0.12, 5) + 0.6 * banda(r.standard_normal(len(tt)), 200, 1500) * env(len(tt), 0.002, 0.06, 6)
x[int(0.2 * SR):] += (np.sin(2 * np.pi * 70 * tt[: len(tt) - int(0.2 * SR)]) * env(len(tt) - int(0.2 * SR), 0.002, 0.08, 6)) * 0.7
salvar("porta", norm(x, 0.55), descricao="porta da casa")
x = np.zeros(int(SR * 1.4))
for i, f in enumerate([783.99, 659.25, 523.25, 392.0]):
    s = sino(f, 0.8, 0.6, (1, 2.0), (1, 0.2), 0.45); p = int(i * 0.25 * SR); x[p:p + len(s)] += s[: len(x) - p]
salvar("dormir", norm(x, 0.45), descricao="boa noite (notas descendo)")
tt = t_(0.3)
salvar("nao", norm(np.sin(2 * np.pi * 180 * tt) * env(len(tt), 0.003, 0.1, 5), 0.35), categoria="ui", descricao="acao recusada")

# ----------------------------------------------------------------- animais
def cacarejo(nome, base, n_notas, dur_nota, vol=0.6):
    r = rng(nome); x = np.zeros(int(SR * (0.15 + n_notas * 0.11)))
    for i in range(n_notas):
        d = dur_nota * r.uniform(0.8, 1.2); tt = t_(d)
        f = base * r.uniform(0.9, 1.15) * (1 + 0.25 * np.sin(2 * np.pi * 18 * tt))
        ph = 2 * np.pi * np.cumsum(f) / SR
        s = (np.sin(ph) + 0.5 * np.sin(2 * ph) + 0.25 * np.sin(3 * ph)) * env(len(tt), 0.006, d * 0.5, 4)
        p = int((0.02 + i * 0.11) * SR); x[p:p + len(s)] += s[: len(x) - p]
    return norm(x, vol)
for i, (b, n) in enumerate([(750, 3), (900, 2), (650, 4)]):
    salvar("galinha_%d" % i, cacarejo("galinha%d" % i, b, n, 0.1), categoria="animal", descricao="galinha cacarejando")
for i, b in enumerate([2900, 3300]):
    salvar("pinto_%d" % i, cacarejo("pinto%d" % i, b, 2, 0.05, 0.4), categoria="animal", descricao="pintinho piando")
for i, b in enumerate([3400, 4100, 2700]):
    r = rng("ave%d" % i); x = np.zeros(int(SR * 0.7))
    for k in range(3 + i):
        d = 0.09; tt = t_(d); f = b * (1 + 0.35 * np.linspace(0, 1, len(tt)) * (1 if k % 2 == 0 else -1))
        s = np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(tt), 0.004, d * 0.6, 4); p = int((0.04 + k * 0.13) * SR); x[p:p + len(s)] += s[: len(x) - p]
    salvar("passaro_%d" % i, norm(x, 0.35), categoria="ambiente", descricao="canto de passaro")

# ----------------------------------------------------------------- ambientes em loop (8 s)
def amb(nome, f, descricao, dur=8.0):
    x = loop_perfeito(f(t_(dur + 0.5)))
    salvar(nome, norm(x, 0.5), loop=True, categoria="ambiente", descricao=descricao)
r = rng("vento")
amb("vento", lambda tt: banda(r.standard_normal(len(tt)), 120, 900) * (0.55 + 0.45 * np.sin(2 * np.pi * 0.23 * tt + 1)) * (0.8 + 0.2 * np.sin(2 * np.pi * 0.61 * tt)), "vento suave nas folhas")
r = rng("chuva")
amb("chuva", lambda tt: banda(r.standard_normal(len(tt)), 900, 7500) * 0.8 + banda(r.standard_normal(len(tt)), 150, 500) * 0.35 + (r.random(len(tt)) > 0.9985) * banda(r.standard_normal(len(tt)), 3000, 9000) * 2.0, "chuva constante")
r = rng("grilos")
def _grilos(tt):
    x = np.zeros(len(tt))
    for fq, ph, g in [(4300, 0.0, 1.0), (4650, 1.3, 0.7), (3900, 2.1, 0.6)]:
        gate = (np.sin(2 * np.pi * (0.9 + 0.1 * g) * tt + ph) > 0.2).astype(float)
        trem = 0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 38 * tt + ph))
        x += np.sin(2 * np.pi * fq * tt + 4 * np.sin(2 * np.pi * 38 * tt)) * gate * trem * 0.3 * g
    return x
amb("grilos", _grilos, "grilos da noite")
r = rng("lagoa")
amb("lagoa", lambda tt: banda(r.standard_normal(len(tt)), 100, 1100) * (0.5 + 0.5 * np.sin(2 * np.pi * 0.4 * tt)) * 0.7 + 0.25 * banda(r.standard_normal(len(tt)), 1500, 4000) * (np.sin(2 * np.pi * 0.9 * tt) > 0.6), "agua batendo na margem")

# ----------------------------------------------------------------- musica (pluck Karplus-Strong + pad)
def pluck(f, dur, vol=1.0, brilho=0.996):
    n = int(SR * dur); N = max(2, int(SR / f)); r = rng("ks%.1f" % f)
    buf = r.uniform(-1, 1, N); out = np.zeros(n)
    for i in range(n):
        j = i % N; out[i] = buf[j]; buf[j] = brilho * 0.5 * (buf[j] + buf[(j + 1) % N])
    return vol * out * np.minimum(1, np.arange(n) / (0.003 * SR))

def pad(f, dur, vol=0.25):
    tt = t_(dur); a = np.minimum(1, tt / (dur * 0.35)) * np.minimum(1, (dur - tt) / (dur * 0.35))
    return vol * a * sum(np.sin(2 * np.pi * f * d * tt + p) for d, p in [(1.0, 0), (1.003, 1.2), (0.997, 2.1), (2.0, 0.5)]) / 4

def musica(nome, bpm, raiz, escala, melodia, acordes, compassos, descricao):
    beat = 60.0 / bpm; total = compassos * 4 * beat; n = int(SR * total)
    x = np.zeros(n + int(SR * 3))
    for (b, grau, dur) in melodia:
        f = raiz * 2 ** (escala[grau % len(escala)] / 12 + grau // len(escala))
        s = pluck(f, dur * beat * 2.2, 0.55); p = int(b * beat * SR); x[p:p + len(s)] += s[: len(x) - p]
    for c, grupo in enumerate(acordes):
        for g in grupo:
            f = raiz * 0.5 * 2 ** (g / 12); s = pad(f, 4 * beat * 1.1); p = int(c * 4 * beat * SR); x[p:p + len(s)] += s[: len(x) - p]
    x[:n] += x[n:n + len(x) - n][:n] if len(x) - n >= n else np.pad(x[n:], (0, n - (len(x) - n)))
    x = x[:n]
    salvar(nome, norm(x, 0.5), loop=True, categoria="musica", descricao=descricao)
PENT = [0, 2, 4, 7, 9]; MENOR = [0, 3, 5, 7, 10]
musica("musica_dia", 88, 261.63, PENT,
       [(0, 2, 1), (1, 3, 1), (2, 4, 1.5), (4, 3, 1), (5, 2, 1), (6, 0, 2), (8, 1, 1), (9, 2, 1), (10, 3, 1.5), (12, 2, 1), (13, 1, 1), (14, 0, 2),
        (16, 4, 1), (17, 5, 1), (18, 4, 1.5), (20, 3, 1), (21, 2, 1), (22, 3, 2), (24, 2, 1), (25, 1, 1), (26, 0, 1.5), (28, 1, 1), (29, 2, 1), (30, 0, 2)],
       [[0, 7, 16], [5, 9, 12], [7, 11, 14], [0, 7, 16]], 8, "tema diurno de fazenda (pluck pentatonico + pad)")
musica("musica_noite", 66, 220.0, MENOR,
       [(0, 2, 2), (3, 1, 1.5), (6, 0, 3), (9, 3, 1), (11, 2, 1.5), (14, 1, 2), (16, 0, 2), (19, 2, 1.5), (22, 3, 3), (25, 2, 1), (27, 1, 1.5), (30, 0, 2)],
       [[0, 7, 15], [-2, 5, 12], [-4, 3, 10], [0, 7, 15]], 8, "tema noturno calmo")

with open(os.path.join(OUT, "MANIFEST.json"), "w") as f:
    json.dump({"aviso": "Audio SINTETICO provisorio gerado por tools/gen_audio.py (numpy, sem terceiros, custo zero). Nao e audio final de estudio; trilha/foley definitivos dependem de aprovacao.", "arquivos": manifest}, f, indent=1, sort_keys=True)
print("audio:", len(manifest), "arquivos,", round(sum(m["duracao_s"] for m in manifest.values()), 1), "s")
