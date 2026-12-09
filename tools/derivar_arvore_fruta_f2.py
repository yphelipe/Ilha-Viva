#!/usr/bin/env python3
"""MM13: estado 'sem fruta' da arvore frutifera, derivado localmente (custo 0) de arvore_fruta_f1.
Pixels de fruta (laranja 237,147,44) viram o tom de folha vizinho mais comum; determinístico.
Uso: python3 tools/derivar_arvore_fruta_f2.py [--manifesto]"""
import hashlib, json, sys
from collections import Counter
from pathlib import Path
from PIL import Image

RAIZ = Path(__file__).resolve().parent.parent
FRUTA = (237, 147, 44)
FOLHAS = [(49, 83, 72), (101, 116, 46)]

def derivar() -> Image.Image:
    im = Image.open(RAIZ / "godot/art/sprites/arvore_fruta_f1.png").convert("RGBA")
    px = im.load()
    w, h = im.size
    # 1a passagem: cada pixel de fruta recebe a folha mais comum numa janela 5x5 (cria massa de copa continua)
    novos = {}
    for y in range(h):
        for x in range(w):
            if px[x, y][:3] == FRUTA:
                c = Counter()
                for dy in range(-2, 3):
                    for dx in range(-2, 3):
                        xx, yy = x + dx, y + dy
                        if 0 <= xx < w and 0 <= yy < h and px[xx, yy][3] and px[xx, yy][:3] in FOLHAS:
                            c[px[xx, yy][:3]] += 1
                novos[(x, y)] = (c.most_common(1)[0][0] if c else FOLHAS[0]) + (255,)
    for k, v in novos.items():
        px[k] = v
    # sombras/pedunculos avermelhados da fruta (so na copa, acima do tronco) viram folha escura
    for y in range(min(h, 36)):
        for x in range(w):
            if px[x, y][3] and px[x, y][:3] in [(150, 74, 60), (173, 102, 72), (189, 111, 87), (143, 99, 54)]:
                px[x, y] = (44, 35, 39, 255)
    return im

def main() -> None:
    im = derivar()
    dst = RAIZ / "godot/art/sprites/arvore_fruta_f2.png"
    im.save(dst)
    sha = hashlib.sha256(dst.read_bytes()).hexdigest()
    print("arvore_fruta_f2", im.size, sha)
    if "--manifesto" in sys.argv:
        mp = RAIZ / "godot/art/MANIFEST.json"
        d = json.load(open(mp))
        o = d["assets"]["sprites/arvore_fruta_f1"]
        d["assets"]["sprites/arvore_fruta_f2"] = {
            "file": "godot/art/sprites/arvore_fruta_f2.png", "w": im.width, "h": im.height, "sha256": sha,
            "pixellab_job": o["pixellab_job"], "ledger_id": o["ledger_id"], "cost": 0.0,
            "source": "derivado localmente de sprites/arvore_fruta_f1 (custo ja registrado na origem; tools/derivar_arvore_fruta_f2.py)",
            "status": "candidato",
            "note": "MM13 estado sem fruta (fora de safra / apos colheita): pixels laranja substituidos por folhagem; nao aprovado"}
        open(mp, "w").write(json.dumps(d, indent=1, ensure_ascii=False) + "\n")

if __name__ == "__main__":
    main()
