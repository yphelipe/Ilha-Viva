"""Serões da Ilha. Executar python3 -B tools/partitura_mm48.py.
Partituras e síntese próprias, sem amostras externas. Requer numpy, scipy e
ffmpeg com libvorbis. Notas em graus, uma colcheia por caractere. O ponto
indica pausa, o traço prolonga e letras minúsculas são graus a partir do 10º.
"""
import hashlib
import json
import math
import os
import subprocess
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np
from scipy.signal import butter, fftconvolve, sosfilt

from partitura_mm38 import SR, OUT, MAIOR, DORICO, grau, onda

MENOR = (0, 2, 3, 5, 7, 8, 10)
MIXO = (0, 2, 4, 5, 7, 9, 10)
# Forma: tema, resposta, ponte e reexposição. Intro e coda variam por peça.
# As sequências de acordes registram a fundamental de cada compasso.
ALBUM = {
    "serao_roca": (
        "Terra molhada", 62, MIXO, 94, 4, "iABcCa", ("nylon", "ar", "teclas"),
        "14175451 64713455 47164541",
        "1--.35-6 4-6-8--6 5--.3-2. 4-7-5... .75-2-32 1-46-.54 2--.3-2. 1-----..",
        "6---.865 4---.32. 2-4.7-9. 8--5-3.. 3-5.7-a. 6--.5-4. 5---7-9. 5-3-2-..",
        ".4-68-6. 7--5.42. 3--.2-1. 3-68-.35 .46-8--6 5---3-2. 1-4-6-54 3-2-1-..",
    ),
    "serao_aves": (
        "O último poleiro", 60, MAIOR, 95, 3, "iAbBcCAa", ("madeira", "palheta", "vidro"),
        "15364151 45635125 65142451",
        ".3.58- 7-5-.2 .3.57- 8-6-.. 4-6.54 3.5.8- 7-9-7- 8---..",
        "6--8.6 7--9.7 8-a-8- 7.53.. 5.7.9- 8-53-1 2-6-4- 5---..",
        "8-6.3- 7-5.2- 3-5.8- 6--4-2 .2.46- .4.68- 9-7-5- 3---..",
    ),
    "serao_pesca": (
        "Linha de prata", 57, DORICO, 92, 4, "iAcBCa", ("ar", "teclas", "sino"),
        "17413751 36417541 45631471",
        "5----.68 7---.542 4--.6--8 5---3-.. 3--5.7-- 9---7-4- 5--.3-2. 1-------",
        ".7--5--3 6--.3--1 4-6---.8 a--8-5.. 9---.7-4 5--7.9-- 8-64--.2 3-------",
        "4----6-8 9--.75-- 6---.86- 7-53--.. .3-5---- .4-6---- 7--4-2-- 1-----..",
    ),
    "serao_cozinha": (
        "Fogo baixo", 58, MAIOR, 82, 3, "iABcCAa", ("teclas", "nylon", "palheta"),
        "13452651 64253561 43251451",
        "3---.5 7--5.3 4-2.46 5--.32 4--2.4 3--1.3 2-5-7- 8---..",
        "8-6-3- 4--6.8 9--6.4 5---.. .35.7- .57.9- 8-.65- 3---..",
        ".6--54 .5--32 .4-6-4 2---.. 3-5-8- 6-.4-6 5--3.2 1---..",
    ),
    "serao_pomar": (
        "Doce de sol", 59, MIXO, 110, 4, "iABaCBa", ("palheta", "madeira", "nylon"),
        "14156451 47143675 63174541",
        ".5-3.13. 4-68-6.4 .5-3.15. 7-9-7... 8.6-3.1. 4.6-8.6. 5-2.57.2 3-1-....",
        "6-8.6.43 2-4.7--2 3-5.3.12 4-6.8--6 7.5.3-75 6.3.1-36 7-9.7.42 5-----..",
        ".3-.6-8. .5-.7-a. 8-53-1.3 4-72-4.. 6-8.6-4. 7-9.7-5. 4.6-5.4. 3--2-1..",
    ),
    "serao_vila": (
        "Varanda acesa", 60, MAIOR, 106, 4, "iAbaCBa", ("piano", "ar", "palheta"),
        "16251451 43642515 62514351",
        "3-58--.5 6-38--.6 4-29--.4 5--2--.. 3-58--.3 4-68--.6 7-52--57 8-----..",
        ".68-6-4. .57-5-3. 6--.8--a 8---.64. 2-46-9.6 7-59-7.5 3-8.5-3. 2-----..",
        "8----6-3 4---.246 7---.579 a--8--.. 6-8.6-4. 5-7.5-3. 2-5.3-2. 1-------",
    ),
    "serao_viveiro": (
        "Folha nova", 64, MENOR, 72, 3, "iABcCa", ("sino", "nylon", "ar"),
        "16731451 67413571 43674171",
        "1--3.5 6--3.. 2--4.7 5---.. 3-5.32 4-6.54 2-53-2 1---..",
        "3-.68- 4-.79- 8--6.4 5----. .57-35 .79-57 4--2.. 3---..",
        "4---68 7--53- 6--3.6 7-4-2- .46-8- .35-8- 7--42- 1-----",
    ),
    "serao_mares": (
        "Lanternas no cais", 62, DORICO, 123, 4, "iAbBCcaA", ("nylon", "palheta", "ar"),
        "14713471 41753451 64173541",
        "5--.31.3 6--.42.4 7--.42.7 8-5-3-.. 3-57.5-3 4-68.6-4 2-47.4-2 1-----..",
        "6.8--6-4 5.8--5-3 4.7--4-2 5--2-5.. .57-a-75 .68-b-86 7-9-7.5. 8----...",
        "8---6-36 8---6-46 5.83.51. 2.74.72. 3--.57-a 9--.75-2 4-6-8-6- 5--3-1..",
    ),
}
QUALIDADE = 5.5


def compassos(obra):
    titulo, tom, escala, bpm, m, forma, vozes, baixos, a, b, c = obra
    temas = dict(zip("ABC", (a.split(), b.split(), c.split())))
    acordes = dict(zip("ABC", baixos.split()))
    for letra in temas:
        assert len(temas[letra]) == len(acordes[letra]) == 8
        for frase in temas[letra]:
            assert len(frase) == 2*m, (titulo, frase)
    for etapa, s in enumerate(forma):
        for j in range(8):
            origem = "C" if s == "i" else s.upper()
            if s in "abc" and 4 <= j < 6:
                origem = {"a":"B", "b":"C", "c":"A"}[s]
            f = temas[origem][j]
            r = int(acordes[origem][j])
            if s == "i":
                f = "."*m + f[m:] if j%2 else "."*(2*m)
            if etapa == len(forma)-1 and j == 7:
                f, r = "1" + "-"*(2*m-3) + "..", 1
            yield etapa, s, j, r, f


def instrumento(midi, dur, tipo, rng):
    if tipo not in ("nylon", "sino", "teclas", "palheta"):
        return onda(midi, dur, tipo, rng)
    t = np.arange(round((dur+.62)*SR))/SR
    fase = 2*np.pi*440*2**((midi-69)/12)*t
    fim = np.exp(-np.maximum(0, t-dur)*11)
    if tipo == "teclas":
        # Lâminas elétricas, brilho rapidamente amortecido pela palheta.
        som = np.sin(fase+.59*np.exp(-5*t)*np.sin(2*fase))
        som += .24*np.sin(fase*1.002)+.18*np.sin(2*fase)*np.exp(-3*t)
        return som*(1-np.exp(-135*t))*np.exp(-1.41*t)*fim
    if tipo == "palheta":
        a = fase + .088*np.sin(2*np.pi*5.2*t)*(1-np.exp(-4*t))
        som = np.sin(a)+.22*np.sin(2*a)+.26*np.sin(3*a)+.082*np.sin(5*a)
        som += .28*np.sin(a*.996)
        return som*(1-np.exp(-27*t))*np.exp(-.81*t)*fim
    parciais = ([(1,1,1.76),(2,.43,2.7),(3.0008,.14,5),(5.005,.18,7),(6,.105,14)]
                 if tipo == "nylon" else
                 [(1,1,1.47),(2.003,.102,2.9),(3.51,.155,4.6),(6.11,.084,6.2)])
    som = sum(g*np.sin(fase*h)*np.exp(-d*t) for h,g,d in parciais)
    return som*(1-np.exp(-391*t))*fim


def produzir(nome):
    dados = ALBUM[nome]
    titulo, tom, escala, bpm, m, forma, vozes = dados[:7]
    beat = 60/bpm
    n = round(beat*m*len(forma)*8*SR)
    mix = np.zeros((n, 2))
    rng = np.random.default_rng(4872 + list(ALBUM).index(nome))
    cache = {}
    estilo = nome[6:]
    leve = estilo in ("pesca", "viveiro")
    ritmo = estilo in ("pomar", "mares", "vila")
    swing = {"vila":.081, "aves":.053, "pomar":.041, "roca":.024}.get(estilo, 0.)
    dedilhado = {"roca": "02120212", "pesca": "01231210", "viveiro": "021320",
                 "cozinha": "021212", "mares":"01210231"}.get(estilo,"02101210")

    def som(t, nota, dur, voz, ganho, pan=0.):
        k = (nota,dur,voz)
        if voz in ("folha","aro","pulso"):
            sinal = onda(52, dur*beat, voz, rng)
        else:
            if k not in cache:
                cache[k] = instrumento(grau(nota, escala, tom), dur*beat, voz, rng)
            sinal = cache[k]
        i = round((t*beat + rng.uniform(-.006,.006))*SR) % n
        tamanho = min(n-i,len(sinal))
        ganho *= dinamica*rng.uniform(.926,1.065)
        for canal, bal in enumerate([1-pan,1+pan]):
            amp = ganho*math.sqrt(bal/2)
            mix[i:i+tamanho,canal] += sinal[:tamanho]*amp
            if tamanho < len(sinal):
                mix[:len(sinal)-tamanho,canal] += sinal[tamanho:]*amp

    for etapa, s, j, r, f in compassos(dados):
        p = (etapa*8+j)*m
        final = etapa == len(forma)-1
        pausa = j%4 == 3
        dinamica = (.77 if s == "i" else .85 if s == "C" else 1.02 if s == "B" else .97)
        if final and j>5:
            dinamica *= .89
        baixo = r-14 if grau(r-7, escala, tom)>50 else r-7
        triade = sorted(g-7 if g>5 else g for g in (r,r+2,r+4))
        aberta = [g-7 if tom>=62 else g for g in triade+[triade[0]+7]]
        if p>0:
            som(p, baixo, .94 if ritmo else 1.84, "baixo", .358)
            if not pausa and s not in ("i","C"):
                som(p+(1.5 if estilo in ("aves","mares","roca") else 2),
                    baixo+(4 if baixo<-6 else -3), .92, "baixo", .248)
        if (leve or s in ("i","C","b") or final) and not (final and j==7):
            for u, nota in enumerate(triade):
                som(p+.019*u,nota-7 if nota>=1 else nota,m-.16,"bruma",.072,(u-1)*.58)
        if (estilo in ("vila","aves","pomar") and s != "C") or (estilo=="mares" and s in "Bb"):
            golpes = {"aves":[1,2], "vila":[.5+swing,2,3.5+swing],
                      "pomar":[.5+swing,1.5+swing,2.5+swing,3.5+swing],
                      "mares":[0,1.5,3]}[estilo]
            for off in golpes:
                if pausa and off>=m-1: continue
                for u, nota in enumerate(triade):
                    som(p+off+.017*u, nota, .52, "teclas" if estilo=="vila" else "nylon", .103, -.40)
        else:
            for i, passo in enumerate(dedilhado[:2*m]):
                if pausa and i>=2*m-2: continue
                if (s=="C" and i%2) or (leve and i in (1,4)): continue
                if estilo=="cozinha" and i==3: continue
                som(p+.5*i+(i%2)*swing, aberta[int(passo)], 1.24 if leve else .81,
                    "teclas" if estilo in ("roca","mares") else "nylon", .158 if i%2==0 else .112, -.41)
        if s not in ("i","C") and not leve and not (final and j>=6):
            for z in range(m-int(pausa)):
                if z==0 or (ritmo and z==2): som(p+z,1,.21,"pulso",.186)
                if ritmo and z%2: som(p+z+.023,1,.2,"aro",.115,-.25)
                if ritmo or z%2:
                    som(p+z+.5+swing,1,.17,"folha",.088,.57)
                if estilo in ("roca","mares"):
                    som(p+z,1,.22,"folha",.048,.41)
        timbre = vozes[(j//2)%2] if s in "abc" and not final else vozes[{"i":2,"A":0,"B":1,"C":2}.get(s,0)]
        for i, nota in enumerate(f):
            if nota in ".-": continue
            d = 1
            while i+d<2*m and f[i+d]=="-": d+=1
            grau_n = int(nota, 16)
            pos = p+.5*i+(i%2)*swing
            som(pos,grau_n,.462*d,timbre,.35 if timbre in ("ar","piano","palheta","teclas") else .425,.115)
            if leve and i>=2:
                som(pos+.75,grau_n,.42*d,timbre,.058,-.61)
            if (final or s in "bc") and d>1 and j<7:
                apoio = min([g+o for g in triade for o in (0,7)],key=lambda g: abs(g-(grau_n-2)))
                som(pos+.026,apoio,.427*d,vozes[1],.134,.44)
        if (pausa or (s=="i" and j%2==0)) and not (final and j==7):
            notas = triade[::-1] if j==3 or estilo in ("vila","pesca") else triade
            for z, nota in enumerate(notas):
                som(p+m-1+z/3,nota+7,.55,"sino" if not ritmo else "madeira",.106,.57)
    # Espaço estéreo com reverberação circular, sem intervalo entre voltas.
    for canal in range(2):
        t = np.arange(SR)/SR
        ir = sosfilt(butter(2,5800,fs=SR,output="sos"),rng.standard_normal(SR))
        ir *= np.exp(-t*(4.9 if leve else 6.6))
        ir[:round(.021*SR)] = 0
        ir /= np.linalg.norm(ir)
        eco = fftconvolve(mix[:,canal],ir)
        eco[:len(ir)-1] += eco[n:]
        mix[:,canal] += eco[:n]*(.226 if leve else .18)
    mix -= mix.mean(axis=0)
    mix = np.tanh(mix * (.122/np.sqrt(np.mean(mix*mix))))
    mix *= min(1., .83/np.max(np.abs(mix)))
    path = OUT / (nome+".ogg")
    subprocess.run(["ffmpeg","-v","error","-y","-f","f32le","-ar",str(SR),"-ac","2",
                    "-i","-","-c:a","libvorbis","-q:a",str(QUALIDADE),"-fflags","+bitexact",
                    "-flags:a","+bitexact",str(path)],input=mix.astype("<f4").tobytes(),check=True)
    return dict(titulo=titulo,bpm=bpm,compasso=m,duracao=round(n/SR,3),
                sha256=hashlib.sha256(path.read_bytes()).hexdigest())


if __name__=="__main__":
    for dados in ALBUM.values():
        list(compassos(dados))
    obras = {}
    with ProcessPoolExecutor(max_workers=4) as pool:
        for nome, ficha in zip(ALBUM,pool.map(produzir,ALBUM)):
            obras[nome] = ficha
            print(nome, ficha, flush=True)
    Path(__file__).with_name("seroes_mm48.json").write_text(
        json.dumps(obras,ensure_ascii=False,indent=2)+"\n", encoding="utf-8")
