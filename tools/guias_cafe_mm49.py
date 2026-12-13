"""Volumes de init_image da banca. Não usar como sprite ou textura no jogo."""
import hashlib
import json
from pathlib import Path

from PIL import Image, ImageDraw

RAIZ = Path(__file__).resolve().parents[1]
PALETA = RAIZ / "Obsidian/paleta_objetos_vegetacao_proposta.json"
CORES = {r["nome"]: r["cores"] for r in json.loads(PALETA.read_text())["rampas"]}


def guia():
    # Dois planos independentes de 28 × 24. Mesma linha de apoio nos dois.
    folha = Image.new("RGBA", (56, 24))
    d = ImageDraw.Draw(folha)
    papel = CORES["palha_luz"]
    metal = CORES["agua_metal_frio"]
    fruta = CORES["acentos"]
    # Pires elíptico em perspectiva frontal. Fatia e massa de geleia.
    d.ellipse((7, 11, 20, 17), fill=metal[3])
    d.rectangle((10, 8, 17, 14), fill=CORES["madeira"][-1])
    d.rectangle((11, 9, 16, 12), fill=fruta[2])
    # Papel dobrado com selo no canto inferior e dois volumes de ovos.
    d.rectangle((35, 6, 48, 15), fill=papel[3])
    d.polygon([(35, 6), (48, 6), (42, 12)], fill=papel[5])
    d.rectangle((42, 12, 48, 17), fill=fruta[4])
    for x in (43, 46):
        d.ellipse((x, 13, x + 1, 16), fill=papel[4])
    return folha


if __name__ == "__main__":
    im = guia()
    assert im.crop((0, 0, 28, 24)).getbbox() == (7, 8, 21, 18)
    assert im.crop((28, 0, 56, 24)).getbbox() == (7, 6, 21, 18)
    assert im.crop((21, 0, 35, 24)).getbbox() is None
    arquivo = RAIZ / "tools/guias/servico_cafe_mm49.png"
    im.save(arquivo)
    print(arquivo.name, im.size, hashlib.sha256(arquivo.read_bytes()).hexdigest())
