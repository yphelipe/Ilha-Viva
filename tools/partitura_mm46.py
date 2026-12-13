"""Seis canções de lugar. Gerar com python3 -B tools/partitura_mm46.py.
Instrumentos da ilha, sem gravações externas. Tonalidade, vozes, pulso e três
períodos por local. Cada grau ocupa uma colcheia, '-' prolonga e '.' respira.
"""
import hashlib
import json
import math
import subprocess
from concurrent.futures import ProcessPoolExecutor

import numpy as np
from scipy.signal import butter, fftconvolve, sosfilt

from partitura_mm38 import OUT, SR, MAIOR, DORICO, grau, onda

MENOR = (0, 2, 3, 5, 7, 8, 10)
MIXOLIDIO = (0, 2, 4, 5, 7, 9, 10)
CANTOS = {
    "canto_pomar": (
        "Casca de sol", 62, MAIOR, 108, 4, ("corda", "ar", "madeira"),
        "14652541 63415225 42613541",
        "3.51-.35 6-64-3.. .35-8-6. 7--.5.32 4-2.4-6. 5-72-.35 6-.54-2. 3--21-..",
        ".38-6-53 7-5.3--2 1.4-6.8- 5---.123 2.5-7-.. .46-4-32 6.46-.89 7---5-..",
        "8--.4-6. 4--.2-4. 3--.6-8. 5-32-1.. 7-.35-.3 2-.57-.9 8-.64-.2 1-----..",
    ),
    "canto_lago": (
        "Círculos na água", 60, DORICO, 79, 3, ("piano", "vidro", "ar"),
        "14731471 34725341 57643171",
        "1---35 6--.54 2-4-7- 5---.. .32-1- .46-8- 7-42-- 1-----",
        "8--7-5 6--5-4 2---47 6---.. 5-7-9- 8--7-5 4-68-- 5-----",
        ".2-5-- .4-7-- .3-6-- 4--.65 3--.53 1---23 4-2--- 1---..",
    ),
    "canto_praca": (
        "A volta da feira", 60, MAIOR, 115, 4, ("madeira", "corda", "piano"),
        "15251451 43251625 62514351",
        ".35.8-53 2.52-.57 6-4.2.46 5--2..32 .35.8-53 4.68-.64 5.27-5.2 1-3-1...",
        "6-68.6.4 5-57.5.3 4-46.4.2 5-7-9-.. 8.5-3.58 6.3-1.36 4.29-6.4 5---.57.",
        "3.6.8--6 4.6.9--6 7.5.2-75 3--5-3.1 .46-4.1. .35-3.7. 2-5.7.9- 8-5-3-..",
    ),
    "canto_nascente": (
        "Entre raízes", 64, MENOR, 81, 3, ("ar", "corda", "piano"),
        "16374531 41734561 61753451",
        ".3-2-- 1-6-3- 5---37 4-2-.. .41-4- 5--2.7 5-32-- 1---..",
        "6---48 5--32- 4---27 5---.. 4-.68- 7-.59- 8--36- 3-----",
        ".1-36- 8-53-- .2-47- 5-2--- .3-57- 6-41-- 2--.32 1-----",
    ),
    "canto_enseada": (
        "Sal na canoa", 59, MIXOLIDIO, 102, 4, ("ar", "madeira", "corda"),
        "17415471 43516475 67143471",
        "5--31-.3 4.7--4.2 6--54-.1 3--5-8.. 7-.57--9 8-.64--1 2.47-.42 1-----..",
        ".46.8-6- 7--5.3-2 .25.7-9- 8----... .63.6-8- 6.4--1.4 7--42-.4 5---.2..",
        "3---1.36 4---2.47 5---3.58 6-4-1-.. 7-53--.5 6-41--.6 7-42--.4 3-2-1-..",
    ),
    "canto_clareira": (
        "Vaga-lumes", 61, MAIOR, 77, 3, ("vidro", "piano", "ar"),
        "13642541 46253345 41635241",
        "3-.5.8 7--5.. 6-.3.1 4---.. .24.6- .57.9- 8-6-4- 3---..",
        "1---46 8--.63 2---46 7-5-.. .35-7- 9-7-5- 6--.84 5-----",
        ".6.8-4 .5.8-3 .6.8-3 7---.. 2-.7-5 4-.6-2 1-46-- 8-----",
    ),
}


def frases(dados):
    titulo, tom, escala, bpm, m, instrumentos, acordes, a, b, c = dados
    a, b, c = a.split(), b.split(), c.split()
    x, y, z = acordes.split()
    assert all(len(s) == 8 for s in (a, b, c, x, y, z))
    # Prelúdio com fragmentos, exposição, resposta, ponte, dueto e despedida.
    intro = [frase[:m] + "." * m if j % 2 else "." * (2*m) for j, frase in enumerate(c)]
    dueto = b[:4] + a[4:6] + c[6:]
    volta = a[:4] + c[4:6] + a[6:7] + ["1" + "-" * (m+1) + "." * (m-2)]
    for i, (f, r) in enumerate(zip(intro + a + b + c + dueto + volta,
                                   z + x + y + z + y[:4]+x[4:6]+z[6:] + x[:4]+z[4:6]+x[6:7]+"1")):
        assert len(f) == 2*m, (titulo, i, f)
        yield i, f, int(r)


def compor(nome):
    dados = CANTOS[nome]
    titulo, tom, escala, bpm, m, vozes = dados[:6]
    beat = 60 / bpm
    rng = np.random.default_rng(8420 + bpm)
    n = round(48*m*beat*SR)
    mix = np.zeros((n, 2), dtype=np.float64)
    cache = {}
    pomar, lago, praca, nascente, enseada, clareira = [nome == key for key in CANTOS]
    swing = .068 if praca else .035 if pomar else .0
    def som(pos, nota, dur, voz, v, pan=0.):
        if voz in ('aro', 'folha', 'pulso'):
            onda_nota = onda(52, dur*beat, voz, rng)
        else:
            chave = (nota, dur, voz)
            if chave not in cache:
                cache[chave] = onda(grau(nota, escala, tom), dur*beat, voz, rng)
            onda_nota = cache[chave]
        v *= rng.uniform(.92, 1.07) * intensidade
        pos = round((pos*beat + rng.uniform(-.007, .007))*SR) % n
        tamanho = min(n-pos, len(onda_nota))
        for canal, amp in enumerate([math.sqrt((1-pan)/2), math.sqrt((1+pan)/2)]):
            mix[pos:pos+tamanho, canal] += v * amp * onda_nota[:tamanho]
            if tamanho < len(onda_nota):
                mix[:len(onda_nota)-tamanho, canal] += v * amp * onda_nota[tamanho:]

    for k, frase, r in frases(dados):
        p, sec, j = k*m, k//8, k%8
        fim = j % 4 == 3
        intensidade = (.80, .97, 1., .86, 1.02, .95)[sec]
        triade = sorted(g-7 if g > 5 else g for g in (r, r+2, r+4))
        grave = r-14 if grau(r-7, escala, tom) > 49 else r-7
        if k > 1:
            som(p, grave, .87 if praca else 1.86, "baixo", .35)
            if not fim and sec not in (0, 3):
                som(p + (1.5 if enseada else m-1 if m == 3 else 2), grave + (4 if grave < -7 else -3),
                    .89, "baixo", .24)
        if (not praca and sec in (0, 2, 4)) or lago or nascente:
            for t, g in enumerate(triade):
                som(p+.022*t, g-7 if g > 2 else g, m-.1, "bruma", .073, (t-1)*.54)
        # Cada lugar tem um gesto de acompanhamento.
        if praca or (enseada and sec in (2, 4)):
            for off in ([.5+swing, 1.5+swing, 2.5+swing, 3.5+swing] if praca else [0., 1.5, 2.5]):
                if fim and off >= 2: continue
                for t, g in enumerate(triade):
                    som(p+off+.018*t, g, .34, "corda", .115, -.36)
        else:
            passos = ([0, 2, 1, 2, 0, 1, 2, 1] if pomar else [0, 1, 2, 0, 2, 1, 0, 2]
                      if enseada else [0, 2, 1, 2, 0, 1] if nascente else [0, 1, 2, 1, 2, 0])
            for i, passo in enumerate(passos):
                if (fim and i >= len(passos)-2) or (sec == 3 and i % 2): continue
                if lago and i in (1, 5) or clareira and i in (2, 4): continue
                g = triade[passo] - (7 if tom >= 62 else 0)
                if i == 0 and lago: g -= 7
                som(p + i*.5 + (i%2)*swing, g, 1.12 if lago else .78,
                    "piano" if pomar or nascente else "corda", .152 if i % 2 == 0 else .116, -.42)
        if sec in (1, 2, 4, 5) and k < 46 and m == 4:
            for i in range(m):
                if fim and i >= 3: continue
                if i%2 == 0: som(p+i, 1, .25, 'pulso', .2)
                if i%2 and not pomar: som(p+i+.013, 1, .25, 'aro', .125, -.24)
                som(p+i+.5+swing, 1, .19, 'folha', .088, .46)
                if praca or enseada: som(p+i, 1, .2, 'folha', .052, .43)
        if nascente and sec in (2, 4):
            som(p, 1, .25, 'pulso', .18)
            som(p+1.5, 1, .2, 'folha', .084, .43)
        voz = vozes[(2, 0, 1, 2, (j//2)%2, 0)[sec]]
        for i, letra in enumerate(frase):
            if not letra.isdigit(): continue
            d = 1
            while i+d < 2*m and frase[i+d] == "-": d += 1
            pos = p + i*.5 + (i%2)*swing
            nota = int(letra)
            som(pos, nota, d*.462, voz, .33 if voz in ("piano", "ar") else .425, .1)
            if sec in (4, 5) and d >= 2 and k < 46:
                g = min([t+o for t in triade for o in (0, 7)], key=lambda a: abs(a-(nota-2)))
                som(pos+.034, g, d*.43, vozes[2], .128, .44)
        if fim or (sec == 0 and j%2 == 0):
            for i, g in enumerate(triade if j != 3 else triade[::-1]):
                som(p + m-1 + i/3, g+7, .4, 'madeira' if clareira or praca else 'vidro', .113, .58)
        if lago or clareira:
            # Éco do último ataque, à outra margem.
            for i, letra in enumerate(frase):
                if letra.isdigit() and i > 0:
                    som(p + i*.5 + .75, int(letra), .76, voz, .059, -.58)

    # Reverberação circular para preservar as caudas na fronteira do loop.
    for c in range(2):
        t = np.arange(SR)/SR
        ir = sosfilt(butter(2, 5300, fs=SR, output='sos'), rng.standard_normal(len(t)))
        ir *= np.exp(-t*(5 if lago or clareira else 7))
        ir[:round(.023*SR)] = 0
        ir /= np.linalg.norm(ir)
        room = fftconvolve(mix[:, c], ir)
        room[:len(ir)-1] += room[n:]
        mix[:, c] += room[:n]*(.246 if m == 3 else .174)
    mix -= mix.mean(axis=0)
    mix = np.tanh(mix * (.121/np.sqrt(np.mean(mix*mix))))
    mix *= min(1., .83/np.max(np.abs(mix)))
    path = OUT / (nome+'.ogg')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '2',
                    '-i', '-', '-c:a', 'libvorbis', '-q:a', '4', '-fflags', '+bitexact',
                    '-flags:a', '+bitexact', str(path)], input=mix.astype('<f4').tobytes(), check=True)
    return dict(titulo=titulo, bpm=bpm, compasso=m, duracao=round(n/SR, 3),
                sha256=hashlib.sha256(path.read_bytes()).hexdigest())


if __name__ == '__main__':
    for obra in CANTOS.values():
        assert len(list(frases(obra))) == 48
    manifesto = OUT / "partituras.json"
    obras = json.loads(manifesto.read_text())
    with ProcessPoolExecutor(max_workers=3) as pool:
        for nome, ficha in zip(CANTOS, pool.map(compor, CANTOS)):
            obras[nome] = ficha
            print(nome, ficha, flush=True)
    manifesto.write_text(json.dumps(obras, ensure_ascii=False, indent=2)+'\n')
