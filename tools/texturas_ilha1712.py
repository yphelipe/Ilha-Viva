"""Verifica os originais da ilha nos remaps e texturas de um APK exportado nesta cópia."""
import json
import sys
from hashlib import sha256
from pathlib import Path
from zipfile import ZipFile

from texturas_m10 import PROJETO, importar


def auditar(apk, projeto=PROJETO):
    manifesto = json.loads((projeto / "art/MANIFEST.json").read_text())["assets"]
    recibos = json.loads((projeto.parent / "ledger/verificacao/ilha1712.json").read_text())
    arte = sorted((projeto / "art/sprites").glob("*_1712.png"))
    originais = {Path(e["original"]).name: e for e in recibos if e.get("original")}
    if set(originais) != {p.name for p in arte} | {"mercearia_1712.png"} or len(arte) != 19:
        raise ValueError("O inventário do lote não confere")
    linhas = []
    with ZipFile(apk) as z:
        if any(f"/{id_}.png" in n for id_ in ("mercearia_1712","fachada_mercearia_p21") for n in z.namelist()):
            raise ValueError("Fachada descartada ou substituída no APK")
        for png in arte:
            e = originais[png.name]
            if (e["status"] != "settled" or not e["job_id"] or
                    sha256(png.read_bytes()).hexdigest() != e["sha256"] or
                    png.read_bytes() != (projeto.parent / e["original"]).read_bytes()):
                raise ValueError(f"Origem divergente de {png.name}")
            linha = importar(z, "res://art/sprites/" + png.name, projeto, manifesto)
            linhas.append(dict(linha, job_id=e["job_id"]))
    if len({t["ctex_sha256"] for t in linhas}) != len(linhas):
        raise ValueError("Textura duplicada")
    return dict(bytes=apk.stat().st_size, sha256=sha256(apk.read_bytes()).hexdigest(),
                bytes_ctex_distintos=sum(t["bytes_zip"] for t in linhas), recursos=linhas)


if __name__ == "__main__":
    d = auditar(Path(sys.argv[1]))
    relatorio = json.dumps(d, ensure_ascii=False, indent=2)
    if len(sys.argv) == 2:
        print(relatorio)
    else:
        Path(sys.argv[2]).write_text(relatorio + "\n", encoding="utf-8")
        print(f"::notice title=Ilha CTEX::{len(d['recursos'])} originais, "
              f"{d['bytes_ctex_distintos']} bytes comprimidos. "
              f"APK {d['bytes']} bytes SHA-256 {d['sha256']}")
