"""Pre-visualizacao das mascaras de material por corpo (M18): base S/E/N com a mascara colorida ao lado (pele laranja, cabelo marrom, jaqueta vermelho, camisa branco, calca azul, botas roxo).
Uso: python3 tools/mask_preview_m18.py <corpo_id> <pasta_base> [saida.png]"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0, str(Path(__file__).parent))
import appearance_masks as am
COL = {0: (0, 0, 0), 1: (255, 160, 60), 2: (110, 60, 20), 3: (230, 40, 40), 4: (250, 250, 250), 5: (50, 90, 230), 6: (150, 50, 200)}
corpo, pasta = sys.argv[1], Path(sys.argv[2])
out = Path(sys.argv[3]) if len(sys.argv) > 3 else Path(f"/tmp/mask_{corpo}.png")
tiles = []
for d in ("south", "east", "north"):
    im = Image.open(pasta / f"{d}.png").convert("RGBA")
    m = am.mask_for(im, corpo)
    vis = np.zeros(m.shape + (4,), dtype="uint8")
    for k, c in COL.items():
        vis[m == k] = (*c, 255)
    vis[np.array(im)[..., 3] <= 127] = (111, 138, 74, 255)
    t = Image.new("RGBA", (im.width * 2, im.height), (111, 138, 74, 255))
    bg = Image.new("RGBA", im.size, (111, 138, 74, 255)); bg.alpha_composite(im)
    t.paste(bg, (0, 0)); t.paste(Image.fromarray(vis, "RGBA"), (im.width, 0)); tiles.append(t)
W = Image.new("RGBA", (sum(t.width for t in tiles), tiles[0].height))
x = 0
for t in tiles:
    W.paste(t, (x, 0)); x += t.width
W.resize((W.width * 4, W.height * 4), Image.NEAREST).save(out)
print(out)
