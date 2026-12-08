"""Issue #3: integra a arte nova dos anexos: recorta TODOS os estados do predio pela MESMA caixa (uniao dos pixels opacos dos estados usados) para manter o alinhamento
(pe da fachada na quina sul), grava <estado>.png no lugar da arte pequena e registra origem_m18.json. Nao redimensiona nada (sem ampliar/reduzir pixel art).
  python tools/predios_integra_m18.py galinheiro ruina=ruina_a reparado=reparado_a
  python tools/predios_integra_m18.py deposito parcial=parcial_a reparado=reparado_a"""
import sys, json
from pathlib import Path
from PIL import Image
ROOT = Path(__file__).resolve().parents[1]
bid = sys.argv[1]
mapa = dict(a.split("=") for a in sys.argv[2:])
d = ROOT / "godot/art_pixellab/construcoes" / bid
ims = {est: Image.open(d / f"{src}.png").convert("RGBA") for est, src in mapa.items()}
box = None
for im in ims.values():
    b = im.getchannel("A").point(lambda v: 255 if v >= 128 else 0).getbbox()
    box = b if box is None else (min(box[0], b[0]), min(box[1], b[1]), max(box[2], b[2]), max(box[3], b[3]))
for est, im in ims.items():
    im.crop(box).save(d / f"{est}.png")
    print("integrado", bid, est, im.crop(box).size)
(d / "origem_m18.json").write_text(json.dumps({"caixa_recorte": list(box), "tamanho": [box[2] - box[0], box[3] - box[1]], "fontes": mapa,
                                                "nota": "issue #3: arte PixelLab pixen (create base + edit por estado), recorte pela caixa uniao dos estados; sem reescala"}, indent=1))
print("caixa", box, "tamanho", box[2] - box[0], box[3] - box[1])
