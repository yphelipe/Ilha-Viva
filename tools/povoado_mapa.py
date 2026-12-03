#!/usr/bin/env python3
"""M16 região 2 (Povoado): planta do território em coordenadas LOCAIS (0..1535 x 0..783; no mundo a região começa em x=1536) e piso composto pelo mesmo compositor
PixelLab (tilesets de caminho e de água; paisagem_ground.compose) a partir de uma base de máscaras: grama, estrada de terra (continuação da estrada da propriedade), praça,
ruas de acesso e LAGOA. Saída: godot/data/ground2_s<N>.png (4 estações) + godot/design/povoado_planta_m16.json (planta: lotes, portas, praça, lagoa, trilhas).
A planta é desenhada ANTES de posicionar ativos; ver Ilha_Viva_Obsidian/docs/PLANTA_TERRITORIAL_M16.md."""
import json, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
sys.path.insert(0, str(Path(__file__).resolve().parent))
import paisagem_ground as G
ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "godot/data"
W, H = 1536, 784
GRASS = (135, 149, 88, 255); PATH = (189, 168, 118, 255); WATER = (83, 127, 131, 255)
PLAN = {
 "schema": 1, "regiao": "povoado", "origem_mundo": [1536, 0], "tamanho": [W, H],
 "estrada": [[0, 392], [140, 396], [300, 386], [470, 392], [620, 400], [820, 396], [1010, 390], [1190, 386], [1360, 388], [1536, 380]],
 "praca": {"centro": [560, 400], "raio": 62},
 "ruas": [  # acessos às portas
   [[560, 392], [560, 356]],             # venda de Helena (porta ao norte da praça)
   [[330, 388], [330, 354]],             # consultório/casa de Clara
   [[890, 394], [890, 360]],             # oficina de Tobias
   [[1196, 388], [1196, 354]],           # mercado/estábulo comunitário
   [[640, 400], [640, 434]],             # poço da praça
   [[700, 398], [760, 520], [900, 600]], # trilha para a lagoa
   [[450, 392], [440, 230], [500, 120]], # trilha da mata ao norte
 ],
 "lagoa": {"centro": [1100, 610], "rx": 150, "ry": 64},
 "lotes": {   # base do prédio (pé central) e porta, em coordenadas locais; arte PixelLab (m15/build) na régua
   "consultorio_clara": {"arte": "casa_vizinha", "pe": [330, 392], "porta": [330, 358], "funcao": "atendimento veterinário e moradia de Clara"},
   "venda_helena": {"arte": "comercio_helena", "pe": [560, 392], "porta": [560, 358], "funcao": "comércio e moradia de Helena"},
   "oficina_tobias": {"arte": "oficina_tobias", "pe": [890, 396], "porta": [890, 362], "funcao": "oficina e moradia de Tobias"},
   "mercado_comunitario": {"arte": "mercado_comunitario", "pe": [1196, 390], "porta": [1196, 356], "funcao": "mercado e abrigo comunitário (feiras, festas)"},
 },
 "pocos": [[640, 440]], "bancos": [[470, 440], [650, 360]],
 "tamanho_mundo": [3072, 784],
}
def base():
    im = Image.new("RGBA", (W, H), GRASS); d = ImageDraw.Draw(im)
    def road(pts, w):
        for a, b in zip(pts, pts[1:]): d.line([tuple(a), tuple(b)], fill=PATH, width=w)
        for p in pts: d.ellipse([p[0] - w // 2, p[1] - w // 2, p[0] + w // 2, p[1] + w // 2], fill=PATH)
    road(PLAN["estrada"], 40)
    c = PLAN["praca"]["centro"]; r = PLAN["praca"]["raio"]
    d.ellipse([c[0] - r, c[1] - r * 0.7, c[0] + r, c[1] + r * 0.7], fill=PATH)
    for rua in PLAN["ruas"]: road(rua, 28 if rua[-1][1] < 500 else 20)
    l = PLAN["lagoa"]; cx, cy = l["centro"]
    d.ellipse([cx - l["rx"], cy - l["ry"], cx + l["rx"], cy + l["ry"]], fill=WATER)
    return im
def build():
    im = base()
    for s in range(4): im.save(DATA / f"ground_orig2_s{s}.png")
    (ROOT / "godot/design/povoado_planta_m16.json").write_text(json.dumps(PLAN, indent=1, ensure_ascii=False))
    G.build(seasons=(0, 1, 2, 3), prefix="ground2", keep_regions=False)
if __name__ == "__main__":
    build()
