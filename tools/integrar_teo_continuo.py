"""MM15-A | Integra a residencia continua do Teo (PixelLab pixflux, lote F) em godot/art/sprites/teo_int_*.png.
Somente RECORTE e COLAGEM de pixels reais (sem escalar, sem redesenhar, sem recolorir):
  - casca F_teo_casca_f2 (112x144): piso 112x112 = linhas 32..144; parede de fundo 112x48 = linhas 0..48;
    parede da frente = faixa do rodape do fundo (8 px) sobre 8 px escuros da lateral, com vao da porta no tile x=2.
  - folha F_teo_moveis_folha_f1 (145x52): fogao, cesto, cama e mesa recortados pela caixa de alfa de cada peca.
python tools/integrar_teo_continuo.py"""
import json, hashlib
from pathlib import Path
from PIL import Image
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / "art_candidatos/teo_continuo"
DST = ROOT / "godot/art/sprites"
led = {e["id"]: e for e in json.loads((ROOT / "ledger/pixellab_ledger.json").read_text())["entries"]}
man_p = ROOT / "godot/art/MANIFEST.json"
man = json.loads(man_p.read_text())

def reg(nome, im, lid, nota):
    p = DST / f"{nome}.png"
    im.save(p)
    e = led[lid]
    man["assets"][f"sprites/{nome}"] = {"file": str(p.relative_to(ROOT)), "w": im.width, "h": im.height,
        "sha256": hashlib.sha256(p.read_bytes()).hexdigest(), "pixellab_job": e["job_id"], "ledger_id": lid, "cost": 0.0,
        "source": "derivado localmente por recorte/colagem de " + lid + " (custo ja registrado na origem; tools/integrar_teo_continuo.py)",
        "status": "candidato", "note": nota}
    return im

casca = Image.open(SRC / "teo_casca_f2.png").convert("RGBA")
folha = Image.open(SRC / "teo_moveis_folha_f1.png").convert("RGBA")
assert casca.size == (112, 144) and folha.size == (145, 52)

reg("teo_int_piso", casca.crop((0, 32, 112, 144)), "F_teo_casca_f2", "piso+laterais do interior do Teo (planta 7x7, 112x112)")
reg("teo_int_parede_fundo", casca.crop((0, 0, 112, 48)), "F_teo_casca_f2", "parede de fundo com janela e rede (112x48; 32 px acima da caixa 7x7)")
# parede da frente: rodape (8 px) + base escura (8 px) da lateral; vao da porta em x 32..48
frente = Image.new("RGBA", (112, 16))
frente.paste(casca.crop((0, 128, 16, 144)), (0, 0))
frente.paste(casca.crop((96, 128, 112, 144)), (96, 0))
escuro = casca.crop((0, 136, 16, 144))
for x in range(16, 96, 16):
    frente.paste(escuro, (x, 8))
frente.paste(casca.crop((16, 40, 96, 48)), (16, 0))
reg("teo_int_parede_frente_esq", frente.crop((0, 0, 32, 16)), "F_teo_casca_f2", "parede da frente, trecho esquerdo (32x16)")
reg("teo_int_parede_frente_dir", frente.crop((48, 0, 112, 16)), "F_teo_casca_f2", "parede da frente, trecho direito (64x16)")

a = np.array(folha)[..., 3]
cols = np.where(a.max(0) > 0)[0]
runs, st, pr = [], cols[0], cols[0]
for c in cols[1:]:
    if c != pr + 1:
        runs.append((st, pr + 1)); st = c
    pr = c
runs.append((st, pr + 1))
assert len(runs) == 4, runs
for nome, (x0, x1) in zip(("fogao", "cesto", "cama", "mesa"), runs):
    ys = np.where(a[:, x0:x1].max(1) > 0)[0]
    reg(f"teo_int_{nome}", folha.crop((int(x0), int(ys.min()), int(x1), int(ys.max()) + 1)), "F_teo_moveis_folha_f1", f"{nome} do Teo recortado da folha de moveis")
man_p.write_text(json.dumps(man, indent=1, ensure_ascii=False) + "\n")
print("ok", [(r) for r in runs])
