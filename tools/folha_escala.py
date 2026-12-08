"""Folha de escala: protagonista ao lado de cada ativo, 1 px de grade = 1 px de arte (x4). python tools/folha_escala.py <saida.png>"""
import json, sys
from pathlib import Path
from PIL import Image, ImageDraw
R = json.loads(Path("godot/data/regua_escala.json").read_text()); man = json.loads(Path("godot/art/MANIFEST.json").read_text())["assets"]
prot = Image.open("godot/art/characters/fazendeira_b/Idle_rotations_south.png").convert("RGBA")
nomes = [k for k in R["ativos"] if not k.startswith(("ui/", "sprites/interior", "sprites/casa", "sprites/galinheiro"))] + ["sprites/galinheiro_b", "sprites/casa_d"]
E = 4; H = 120; x = 4
W = Image.new("RGBA", (1400, H * E), (110, 150, 80, 255)); d = ImageDraw.Draw(W)
base = (H - 6) * E
W.paste(prot.resize((32 * E, 32 * E), Image.NEAREST), (x * E, base - 30 * E), prot.resize((32 * E, 32 * E), Image.NEAREST)); d.text((x * E, base + 6), "PROT 28px", fill=(255, 255, 255, 255)); x += 36
for k in nomes:
    im = Image.open(man[k]["file"]).convert("RGBA"); im = im.resize((im.width * E, im.height * E), Image.NEAREST)
    if x * E + im.width > W.width: break
    W.paste(im, (x * E, base - im.height), im); d.text((x * E, base + 6), k.split("/")[-1] + f" {im.width // E}x{im.height // E}", fill=(255, 255, 255, 255)); x += im.width // E + 6
d.line([(0, base), (W.width, base)], fill=(255, 255, 255, 120))
for m in range(0, 5): d.line([(0, base - m * 16 * E), (20, base - m * 16 * E)], fill=(255, 255, 0, 255))
W.crop((0, 0, min(x * E + 20, W.width), H * E)).save(sys.argv[1])
