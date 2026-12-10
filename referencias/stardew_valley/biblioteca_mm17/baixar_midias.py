"""Biblioteca MM17. Download opt-in de duas mídias públicas oficiais.
Não usa API PixelLab, não extrai sprites, não modifica arquivos versionados.
Por padrão só lista os links. Cache fica na pasta local ignorada pelo Git.
"""
from pathlib import Path
import argparse
import hashlib
import json
import urllib.request
import urllib.parse
import zipfile

ROOT = Path(__file__).resolve().parent
CAT = ROOT / "catalogo.json"
OUT = ROOT / "midias_locais"
MAX_BYTES = 64 * 1024 * 1024
NAMES = {"V01": "captura_oficial_4_1.png", "V02": "presskit_imagens.zip"}

def baixar(midia):
    ident = midia["id"]
    url = midia["url"]
    if ident not in NAMES or urllib.parse.urlparse(url).hostname != "www.stardewvalley.net":
        raise ValueError("fonte fora da lista oficial")
    OUT.mkdir(exist_ok=True)
    dst = OUT / NAMES[ident]
    tmp = dst.with_suffix(dst.suffix + ".part")
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "IlhaViva-ReferenceStudy/1.0"})
        total = 0
        sha = hashlib.sha256()
        with urllib.request.urlopen(req, timeout=45) as resp, tmp.open("wb") as fh:
            final = urllib.parse.urlparse(resp.geturl())
            if final.scheme != "https" or final.hostname != "www.stardewvalley.net":
                raise ValueError("redirecionamento fora da origem oficial")
            while True:
                block = resp.read(65536)
                if not block:
                    break
                total += len(block)
                if total > MAX_BYTES:
                    raise ValueError("limite de download excedido")
                sha.update(block)
                fh.write(block)
        if ident == "V01":
            with tmp.open("rb") as fh:
                if fh.read(8) != bytes.fromhex("89504e470d0a1a0a"):
                    raise ValueError("não é PNG")
        if ident == "V02" and not zipfile.is_zipfile(tmp):
            raise ValueError("não é ZIP")
        tmp.replace(dst)
        print(f"{ident}: {dst.name} {total} bytes SHA256={sha.hexdigest()}")
    finally:
        tmp.unlink(missing_ok=True)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--baixar", action="store_true", help="baixar para estudo local; sem extrair ZIP")
    args = parser.parse_args()
    midias = json.loads(CAT.read_text(encoding="utf-8"))["midias"]
    falhas = 0
    for m in midias:
        print(m["id"], m["titulo"], m["url"])
        if args.baixar:
            try:
                baixar(m)
            except Exception as exc:
                falhas += 1
                print("NÃO BAIXADO:", exc)
    return 1 if falhas else 0

if __name__ == "__main__":
    raise SystemExit(main())
