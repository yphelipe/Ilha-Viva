"""Auditoria offline da paleta candidata MM10-A. Não registra nem autoriza fontes para a API."""
import hashlib
import json
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
DOC = ROOT / "Obsidian/paleta_objetos_vegetacao_proposta.json"


def main():
    spec = json.loads(DOC.read_text(encoding="utf-8"))
    presentes = set()
    for fonte in spec["fontes"]:
        p = ROOT / fonte["path"]
        b = p.read_bytes()
        sha = hashlib.sha1(b"blob " + str(len(b)).encode() + b"\0" + b).hexdigest()
        assert sha == fonte["git_blob"], f"Fonte mudou: {p}"
        im = Image.open(p).convert("RGBA")
        presentes.update("#%02x%02x%02x" % (r,g,b) for r,g,b,a in im.getdata() if a >= 200)
    cores = [hx.lower() for r in spec["rampas"] for hx in r["cores"]]
    assert 1 <= len(cores) <= 64 and len(set(cores)) == len(cores)
    assert "#000000" not in cores and all(h in presentes for h in cores), set(cores) - presentes
    im = Image.open(ROOT / spec["arquivo"]).convert("RGB")
    assert im.size == (len(cores), 1)
    assert ["#%02x%02x%02x" % p for p in im.getdata()] == cores
    print(f"PALETA_OBJETOS_PROPOSTA_OK {len(cores)} cores, {len(spec['fontes'])} fontes")


if __name__ == "__main__":
    main()
