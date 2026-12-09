"""Prancha tecnica de planta (MM17-H1): arte da sala + grade de 16 px + colisao medida + zonas funcionais do contrato.
Gera Obsidian/evidencias/mm17/h1/plantas/<sala>.png. Nao chama API, nao altera dados. Ferramenta de revisao (nao aprova arte)."""
import json, sys
from pathlib import Path
from PIL import Image, ImageDraw
ROOT = Path(__file__).resolve().parents[1]
K = 4

def prancha(id, s, contrato, saida):
    arte = s.get("arte") or "sprites/interior_casa_d"
    im = Image.open(ROOT / "godot/art" / (arte + ".png")).convert("RGBA")
    fundo = Image.new("RGBA", (s["w"] * 16, s["h"] * 16), (40, 30, 26, 255))
    fundo.alpha_composite(im)
    fundo = fundo.resize((fundo.width * K, fundo.height * K), Image.NEAREST)
    cam = Image.new("RGBA", fundo.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(cam)
    for y, r in enumerate(s["rows"]):
        for x, t in enumerate(r):
            if t == "#":
                d.rectangle([x * 16 * K, y * 16 * K, (x + 1) * 16 * K - 1, (y + 1) * 16 * K - 1], fill=(20, 20, 80, 90))
    for o in s["objetos"]:
        for dx, dy in o["bloqueia"]:
            x, y = o["x"] + dx, o["y"] + dy
            d.rectangle([x * 16 * K, y * 16 * K, (x + 1) * 16 * K - 1, (y + 1) * 16 * K - 1], fill=(220, 40, 40, 90))
    for x in range(s["w"] + 1):
        d.line([(x * 16 * K, 0), (x * 16 * K, s["h"] * 16 * K)], fill=(255, 255, 255, 60))
    for y in range(s["h"] + 1):
        d.line([(0, y * 16 * K), (s["w"] * 16 * K, y * 16 * K)], fill=(255, 255, 255, 60))
    cores = [(255, 220, 0), (0, 230, 120), (0, 200, 255), (255, 130, 255), (255, 150, 60), (180, 255, 60), (255, 255, 255)]
    for i, z in enumerate((contrato or {}).get("zonas", [])):
        c = cores[i % len(cores)] + (255,)
        for px, py in z["acessos"]:
            cx, cy = px * 16 * K + 8 * K, py * 16 * K + 8 * K
            d.ellipse([cx - 9, cy - 9, cx + 9, cy + 9], outline=c, width=3)
            d.text((cx - 18, cy + 10), z["id"][:10], fill=c)
    sx, sy = s["spawn"]
    d.text((sx * 16 * K + 4, sy * 16 * K + 4), "SPAWN", fill=(255, 255, 0, 255))
    for ex, ey in s["saida"]:
        d.rectangle([ex * 16 * K, ey * 16 * K, (ex + 1) * 16 * K - 1, (ey + 1) * 16 * K - 1], outline=(0, 255, 0, 255), width=2)
    fundo.alpha_composite(cam)
    saida.parent.mkdir(parents=True, exist_ok=True)
    fundo.convert("RGB").save(saida)

def main():
    mapa = json.loads((ROOT / "godot/data/farm_layout.json").read_text())
    dados = json.loads((ROOT / "godot/data/contratos_arquitetura.json").read_text())
    salas = {"casa": mapa["interior"], **mapa.get("salas", {})}
    alvo = sys.argv[1:] or list(salas)
    for id in alvo:
        p = ROOT / "Obsidian/evidencias/mm17/h1/plantas" / (id + ".png")
        prancha(id, salas[id], dados["contratos"].get(id), p)
        print("prancha", p.relative_to(ROOT))

if __name__ == "__main__":
    main()
