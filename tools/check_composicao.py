"""Procedencia das composicoes locais (CI): reproduz tools/compor_interior.py e exige sha256 identico ao ativo integrado e as origens do manifesto. python tools/check_composicao.py"""
import hashlib, json, subprocess, sys
from pathlib import Path
R = Path(__file__).resolve().parents[1]
man = json.loads((R / "godot/art/MANIFEST.json").read_text())["assets"]
e = man["sprites/interior_oficina_f1"]
subprocess.run([sys.executable, "tools/compor_interior.py"], cwd=R, check=True, stdout=subprocess.DEVNULL)
h = lambda f: hashlib.sha256((R / f).read_bytes()).hexdigest()
erros = []
# a peca integrada pode ser uma edicao posterior (lote 20) da composicao: a cadeia anterior segue reproduzivel e a peca atual confere com o manifesto
cad = e.get("cadeia_anterior") or {"sha256_composicao": e["sha256"], "origens": e["origens"]}
if h("art_candidatos/povoado/interior_oficina_comp.png") != cad["sha256_composicao"]:
    erros.append("composicao nao reproduz o ativo (ou a cadeia anterior) registrado")
if h(e["file"]) != e["sha256"]:
    erros.append("ativo integrado difere do manifesto")
if e.get("cadeia_anterior") and not e.get("ledger_id", "").startswith("H3_p20_"):
    erros.append("cadeia anterior sem ledger da edicao posterior")
for k, o in cad["origens"].items():
    if h(o["file"]) != o["sha256"]:
        erros.append(f"origem {k} difere do manifesto")
print("COMPOSICAO_OK" if not erros else "COMPOSICAO_FALHA " + "; ".join(erros))
sys.exit(1 if erros else 0)
