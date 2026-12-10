"""Validação offline do catálogo MM17, sem rede."""
from pathlib import Path
import json
from urllib.parse import urlparse

root = Path(__file__).resolve().parent
d = json.loads((root / "catalogo.json").read_text(encoding="utf-8"))
ids = set()
for item in d["fontes"] + d["midias"]:
    assert item["id"] not in ids, item["id"]
    ids.add(item["id"])
    u = urlparse(item["url"])
    assert u.scheme == "https" and u.hostname, item["url"]
    assert item["titulo"] and item["estudar"]
for item in d["fontes"]:
    assert (root / (item["categoria"] + ".md")).is_file(), item["categoria"]
    assert item["uso"] == "referencia_humana_de_estudo; proibido_uso_em_assets_ou_geracao"
assert len(d["fontes"]) >= 70
print(f"CATALOGO_OK fontes={len(d['fontes'])} midias={len(d['midias'])} ids={len(ids)}")
