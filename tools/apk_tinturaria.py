"""ZIP assinado e texturas importadas, sem contar PNG fonte, licença ou ponteiro."""
import hashlib
import json
from pathlib import Path
import re
import sys
from zipfile import ZipFile

BASE = 40_946_735


def medir(arquivo):
    recursos = {}
    vistos = set()
    with ZipFile(arquivo) as apk:
        for p in sorted(Path("godot/art/sprites").glob("*tinturaria_cabo*.png")):
            remap = Path(str(p) + ".import").read_text()
            tex = re.search(r'^path="res://(.+\.ctex)"', remap, re.M)[1]
            item = apk.getinfo("assets/" + tex)
            dados = apk.read(item)
            assert dados and dados == Path("godot", tex).read_bytes(), tex
            h = hashlib.sha256(dados).hexdigest()
            assert h not in vistos, p
            vistos.add(h)
            recursos[p.name] = dict(textura=item.filename, bytes_zip=item.compress_size, sha256=h)
    assert len(recursos) >= 23
    arte = sum(r["bytes_zip"] for r in recursos.values())
    n = arquivo.stat().st_size
    print(f"::notice title=Ateliê::{BASE} -> {n} ({n-BASE:+d} bytes), {len(recursos)} CTEX, {arte} bytes ZIP de texturas")
    return dict(base=BASE, bytes=n, delta=n-BASE, arte_zip=arte, recursos=recursos)


if __name__ == "__main__":
    Path(sys.argv[2]).write_text(json.dumps(medir(Path(sys.argv[1])), indent=2))
