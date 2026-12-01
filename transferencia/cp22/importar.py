"""Importa o pacote CP-22 sem substituir arquivos existentes."""
from pathlib import Path, PurePosixPath
import hashlib
import shutil
import tempfile
import zipfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
DEST = ROOT / "runtime" / "campo-continental"
PARTS = {
    "Ilha_Viva_CP22_Parte_1.zip": ("9018e125bd9fc77d122a46dfbda38a04247eab8cd20205cc2f93c939488997f3", 366),
    "Ilha_Viva_CP22_Parte_2.zip": ("d1491de939c1f31f76079b319c30088de83fc6e90c9aaf51cbde85ca6b87924a", 357),
}
HTML_HASH = "1f28430d301b323ae4c04c71f726f359636abb1af67b8d777dcde8b160e3f37d"

def digest(p):
    h = hashlib.sha256()
    with p.open("rb") as f:
        for block in iter(lambda: f.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()

def main():
    if DEST.exists():
        raise SystemExit(f"Destino ja existe: {DEST}. Nao sera sobrescrito.")
    for name, (expected, count) in PARTS.items():
        p = HERE / name
        if not p.is_file():
            raise SystemExit(f"Falta enviar: {p}")
        if digest(p) != expected:
            raise SystemExit(f"SHA-256 incorreto: {name}")
    DEST.parent.mkdir(parents=True, exist_ok=True)
    stage = Path(tempfile.mkdtemp(prefix="cp22-", dir=DEST.parent))
    seen = set()
    try:
        for name, (_, count) in PARTS.items():
            with zipfile.ZipFile(HERE / name) as z:
                entries = z.infolist()
                if len(entries) != count or z.testzip() is not None:
                    raise ValueError(f"ZIP invalido: {name}")
                for entry in entries:
                    rel = PurePosixPath(entry.filename)
                    if rel.is_absolute() or ".." in rel.parts or ":" in entry.filename or "\\" in entry.filename or entry.is_dir():
                        raise ValueError(f"Caminho invalido: {entry.filename}")
                    if entry.filename in seen:
                        raise ValueError(f"Entrada duplicada: {entry.filename}")
                    seen.add(entry.filename)
                    out = stage.joinpath(*rel.parts)
                    out.parent.mkdir(parents=True, exist_ok=True)
                    with z.open(entry) as source, out.open("xb") as target:
                        shutil.copyfileobj(source, target)
        if len(seen) != 723:
            raise ValueError("Quantidade incorreta de arquivos")
        if digest(stage / "Ilha_Viva_Campo_Continental_14.html") != HTML_HASH:
            raise ValueError("HTML base divergente")
        stage.rename(DEST)
        print(f"CP-22 importado: {len(seen)} arquivos em {DEST}")
    finally:
        if stage.exists():
            shutil.rmtree(stage)

if __name__ == "__main__":
    main()
