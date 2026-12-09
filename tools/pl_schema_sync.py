"""Baixa o OpenAPI oficial do PixelLab (GET gratuito) e grava so o necessario em tools/pixellab_schema.json: os corpos de requisicao dos endpoints que usamos,
com todos os $ref resolvidos (enums de contorno/sombreamento/detalhe incluidos). Validar cada corpo ANTES de qualquer chamada paga (pl_metodo.validar).
python tools/pl_schema_sync.py"""
import json, sys, urllib.request
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
ENDPOINTS = ["/create-character-v3", "/create-character-state", "/create-character-pro-flash", "/animate-character", "/create-image-pixen", "/create-image-bitforge",
             "/create-image-pixflux", "/generate-8-rotations-v3", "/animate-with-text-v3", "/create-image-pro-flash", "/edit-image-pro-flash", "/create-character-with-8-directions", "/create-tileset"]
req = urllib.request.Request("https://api.pixellab.ai/v2/openapi.json", headers={"Authorization": "Bearer proxy"})
spec = json.loads(urllib.request.urlopen(req, timeout=120).read())
S = spec["components"]["schemas"]
need = {}
def collect(o):
    if isinstance(o, dict):
        r = o.get("$ref")
        if r:
            n = r.split("/")[-1]
            if n not in need:
                need[n] = S[n]; collect(S[n])
        for v in o.values(): collect(v)
    elif isinstance(o, list):
        for v in o: collect(v)
out = {"fonte": "https://api.pixellab.ai/v2/openapi.json", "versao_api": spec["info"].get("version"), "endpoints": {}, "defs": {}}
for p in ENDPOINTS:
    op = spec["paths"][p]["post"]
    sch = op["requestBody"]["content"]["application/json"]["schema"]
    out["endpoints"][p] = sch
    collect(sch)
out["defs"] = need
txt = json.dumps(out, ensure_ascii=False, separators=(",", ":"))
# $ref apontam para #/components/schemas/<n>: reescreve para #/defs/<n>
txt = txt.replace("#/components/schemas/", "#/defs/")
(ROOT / "tools/pixellab_schema.json").write_text(txt)
print("schema gravado:", len(txt), "bytes;", len(out["endpoints"]), "endpoints;", len(need), "defs; api", out["versao_api"])
