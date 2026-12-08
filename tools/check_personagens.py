"""Barreira geométrica de personagens. Não certifica linguagem visual ou anatomia.
As faixas já definidas para o adulto da régua aplicam-se às poses idle e walk.
Todas as ações são inspecionadas, mas seu envelope inclui ferramenta: a caixa do corpo
precisa de revisão visual separada. Reprovação exige correção, não relaxar limites.
"""
import json
import sys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
regua = json.loads((ROOT / "godot/data/regua_escala.json").read_text())
assets = json.loads((ROOT / "godot/art/MANIFEST.json").read_text())["assets"]
limites = regua["classes"]["protagonista"]
erros = []
contagem = {"idle": 0, "walk": 0, "acao": 0}
familias = {}

def caixa(im):
    # Ignora apenas alpha quase invisível, mantendo pixels de alpha > 0,1.
    return im.convert("RGBA").getchannel("A").point(lambda a: 255 if a > 25 else 0).getbbox()

for k, asset in sorted(assets.items()):
    if not k.startswith("characters/") or asset.get("status") == "rejeitado":
        continue
    partes = k.split("/")
    if len(partes) < 3:
        erros.append(f"{k}: caminho sem classificação")
        continue
    personagem = partes[1]
    if partes[-1].startswith("Idle_rotations_"):
        tipo = "idle"
    elif len(partes) == 4 and partes[2] == "anim_walk":
        tipo = "walk"
    elif len(partes) == 4 and partes[2].startswith("anim_"):
        tipo = "acao"
    else:
        erros.append(f"{k}: categoria desconhecida; classificar (retratos em portraits/, não como corpo)")
        continue
    contagem[tipo] += 1
    familias.setdefault(personagem, set()).add(tipo)
    try:
        with Image.open(ROOT / asset["file"]) as im:
            bb = caixa(im)
    except (OSError, KeyError) as exc:
        erros.append(f"{k}: leitura: {exc}")
        continue
    if bb is None:
        erros.append(f"{k}: quadro vazio")
        continue
    w, h = bb[2]-bb[0], bb[3]-bb[1]
    if tipo in ("idle", "walk"):
        ok = limites["h"][0] <= h <= limites["h"][1] and limites["w"][0] <= w <= limites["w"][1]
        print(f"{'OK' if ok else 'FORA'} {k} corpo={w}x{h} bbox={bb}")
        if not ok:
            erros.append(f"{k}: corpo {w}x{h} fora de w={limites['w']} h={limites['h']}")
    else:
        print(f"REVISAR_CORPO {k} envelope={w}x{h} bbox={bb} (inclui ferramenta)")
        # O envelope não deve ser vazio nem menor que a altura mínima humana.
        if h < limites["h"][0] - 4:
            erros.append(f"{k}: envelope de ação anormalmente baixo ({h}px); revisar corpo e ferramenta")
for id in sorted(familias):
    if not {"idle", "walk"}.issubset(familias[id]):
        erros.append(f"{id}: faltam poses idle ou walk")
if not familias or not contagem["idle"] or not contagem["walk"]:
    erros.append("nenhum conjunto de personagens completo")
print("PERSONAGENS_MEDIDOS", json.dumps(contagem, sort_keys=True))
for e in erros:
    print("DEFEITO", e)
print("PERSONAGENS_ESCALA_OK" if not erros else f"PERSONAGENS_ESCALA_FALHA {len(erros)}")
sys.exit(1 if erros else 0)
