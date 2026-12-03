#!/usr/bin/env python3
"""Ruido do piso dos interiores (M18, regua SDV: piso plano, tabuas longas, baixo contraste, objeto sempre se destaca).
Metrica por piso: desvio padrao da luminancia (0-255) e fracao de pixels escuros (< 55% da mediana) FORA da faixa de sombra de parede (primeiros 10 px do topo e 4 px laterais)
e MAIOR contraste local (|dL| entre vizinhos horizontais) medio. Uso: qa_piso_ruido.py [--check] [--selftest]"""
import sys,glob,os
import numpy as np
from PIL import Image
LIM=dict(std=22.0,escuros=0.02,borda=7.0)
LUM_MIN=85.0  # piso de meio-tom: abaixo disso a mobilia escura some contra o piso
def mede(img):
    a=np.asarray(img.convert("RGBA")).astype(float); m=a[...,3]>200
    L=(0.299*a[...,0]+0.587*a[...,1]+0.114*a[...,2])
    h,w=L.shape; core=np.zeros_like(m); core[10:h,4:w-4]=True; core&=m
    v=L[core]; med=np.median(v)
    dx=np.abs(np.diff(L,axis=1)); mk=(core[:,1:]&core[:,:-1])
    return dict(lum=float(v.mean()),std=float(v.std()),escuros=float((v<0.55*med).mean()),borda=float(dx[mk].mean()))
def falhas(r): return [k for k in LIM if r[k]>LIM[k]]+(['lum'] if r['lum']<LUM_MIN else [])
def selftest():
    rng=np.random.default_rng(1)
    liso=np.full((80,140,4),255,np.uint8); liso[...,:3]=(150,110,70)
    liso[::8,:,:3]=(120,88,56)
    ruido=liso.copy(); blocos=rng.random((10,17))<0.25
    for i in range(10):
        for j in range(17):
            if blocos[i,j]: ruido[i*8:(i+1)*8,j*8:(j+1)*8,:3]=(40,28,18)
    escuro=liso.copy(); escuro[...,:3]=(40,28,18)
    assert falhas(mede(Image.fromarray(escuro))),'piso escuro deveria falhar'
    assert not falhas(mede(Image.fromarray(liso))),mede(Image.fromarray(liso))
    assert falhas(mede(Image.fromarray(ruido))),mede(Image.fromarray(ruido))
    print("M18_PISO_RUIDO_SELFTEST_OK (1 positivo + 2 negativos)")
if "--selftest" in sys.argv: selftest(); sys.exit(0)
bad={}
print("piso|lum|std|escuros|borda")
for f in sorted(glob.glob("godot/data/interior/*_piso.png")):
    r=mede(Image.open(f)); n=os.path.basename(f)[:-9]
    print(f"{n}|{r['lum']:.0f}|{r['std']:.1f}|{r['escuros']:.3f}|{r['borda']:.1f}")
    if falhas(r): bad[n]=falhas(r)
if "--check" in sys.argv:
    if bad: print("FALHA",bad); sys.exit(1)
    print("M18_PISO_RUIDO_OK")
