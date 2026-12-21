"""Distincao por contorno (diretriz do Yan 15/12/2026): cada construcao deve ser reconhecivel so pela silhueta.
Mede, entre todas as fachadas de predios do jogo, (a) a diferenca media do perfil de altura da linha de telhado (48 colunas, alturas relativas) e
(b) a diferenca de proporcao. Informativo por padrao; com --exigir NOME... falha se a fachada tiver vizinho com perfil < LIMIAR (0,06) E proporcao < 0,10.
  python tools/check_contorno.py [--exigir mercearia casa_teo oficina]"""
import itertools, json, sys, re
import numpy as np
from PIL import Image
from pathlib import Path
R = Path(__file__).resolve().parents[1]
F = {"casa_d": "casa_d", "mercearia": "venda_verde_1712", "casa_teo": "fachada_casa_teo_p21_chao", "oficina": "fachada_oficina_p21", "galinheiro": "galinheiro_casa_poedeiras",
     "celeiro": "celeiro_m10", "estufa": "estufa_f3", "ruina": "ruina_f2", "cabana": "r92_beneficio", "secagem": "r92_brisa", "trancado": "r92_varanda_bako", "tinturaria": "r92_indigo", "padaria": "padaria_1812", "moinho": "moinho_1812",
     "entreposto": "oficio_rota_alfandega", "cura": "oficio_encosta_varanda", "apiario": "apiario_1812", "estufim": "oficio_rota_orquidario"}
LIMIAR = 0.06
# Comparar o perfil efetivamente montado no jogo. --originais audita o
# contorno do PNG bruto. Só a matriz de ocupação é lida, sem editar PNGs.
encaixes = {} if "--originais" in sys.argv else json.loads((R / "godot/data/encaixes_fachadas.json").read_text())
# A cena compõe as lâminas sem escala, no canto (0,0) do sprite.
# Ler a mesma lista que o Godot usa. --originais mantém a análise sem montagem.
mundo = (R / "godot/scripts/world/world_view.gd").read_text()
mapa = re.search(r"const REVESTIMENTOS := (\{[^}]+\})", mundo).group(1)
planos = {} if "--originais" in sys.argv else json.loads(re.sub(r",\s*}", "}", mapa))
P, A = {}, {}
for k, v in F.items():
    a = np.array(Image.open(R / f"godot/art/sprites/{v}.png").convert("RGBA"))[..., 3] > 25
    if k in encaixes:
        x, y, w, h = encaixes[k]["fonte"]
        dx, dy = encaixes[k]["destino"]
        a[dy:dy+h, dx:dx+w] = a[y:y+h, x:x+w].copy()
    if k in planos:
        detalhe = np.array(Image.open(R / ("godot/art/" + planos[k] + ".png")).convert("RGBA"))[..., 3] > 25
        if detalhe.shape != a.shape:
            raise ValueError("Desencaixe na fachada de " + k)
        a |= detalhe
    ys, xs = np.where(a); a = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]; h, w = a.shape
    top = np.array([(np.argmax(a[:, x]) if a[:, x].any() else h) for x in range(w)], float)
    P[k] = np.interp(np.linspace(0, w - 1, 48), np.arange(w), (h - top) / h); A[k] = w / h
par = {(a, b): (float(np.abs(P[a] - P[b]).mean()), abs(A[a] - A[b])) for a, b in itertools.combinations(P, 2)}
# Um vizinho de outra proporção não pode mascarar uma colisão com o segundo.
def viz(n):
    return min(((par[(a, b)][0], par[(a, b)][1], b if a == n else a) for (a, b) in par if n in (a, b)), key=lambda t: (not (t[0] < LIMIAR and t[1] < 0.10), t[0]))
exig = sys.argv[sys.argv.index("--exigir") + 1:] if "--exigir" in sys.argv else []
falhas = []
for n in F:
    d, asp, o = viz(n)
    marca = "!!" if (d < LIMIAR and asp < 0.10) else "ok"
    print(f"{marca} {n:11s} vizinho mais parecido {o:11s} perfil {d:.3f} proporcao {asp:.2f}")
    if n in exig and marca == "!!":
        falhas.append(n)
print("CONTORNO_OK" if not falhas else "CONTORNO_FALHA " + ",".join(falhas))
sys.exit(1 if falhas else 0)
