#!/usr/bin/env python3
"""Contraste WCAG do texto do HUD superior esquerdo em uma captura real (1170x540 ou escala igual). Uso: qa_hud_contraste.py captura.png [--min 4.5]
Fundo = mediana dos pixels abaixo da mediana de luminancia; texto = mediana dos pixels no topo 40% da faixa de luminancia. Retorna 1 se < minimo."""
import sys, numpy as np
from PIL import Image
def lin(c):
    c=np.array(c,float)/255.0; return np.where(c<=0.04045,c/12.92,((c+0.055)/1.055)**2.4)
def Y(rgb): r,g,b=lin(rgb); return 0.2126*r+0.7152*g+0.0722*b
def contraste(a,b):
    la,lb=Y(a),Y(b); return (max(la,lb)+0.05)/(min(la,lb)+0.05)
def mede(path):
    im=np.asarray(Image.open(path).convert("RGB")).astype(int); s=im.shape[1]/1170
    reg=im[int(8*s):int(70*s),int(14*s):int(325*s)].reshape(-1,3)
    L=0.299*reg[:,0]+0.587*reg[:,1]+0.114*reg[:,2]
    fundo=np.median(reg[L<np.median(L)],axis=0); t=reg[L>L.min()+0.6*(L.max()-L.min())]
    return contraste(fundo,np.median(t,axis=0)) if len(t) else 1.0
if __name__=="__main__":
    mn=float(sys.argv[sys.argv.index("--min")+1]) if "--min" in sys.argv else 4.5
    c=mede(sys.argv[1]); print(f"M18_HUD_CONTRASTE {c:.2f}:1 (min {mn})"); sys.exit(0 if c>=mn else 1)
