"""Generate/validate the animation index from our own PixelLab manifest.
Default: verify without writing. --gerar: regenerate after a new art batch.
No network, no image transformations, no commercial resources.
"""
import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "godot/data/catalogo_animacoes.json"
BASE = {"teo": "east", "bento": "west", "lucia": "east"}
VALIDOS = {"candidato", "aprovado_em_cena", "em_revisao_diretriz"}
PAT = re.compile(r"^(characters|animals)/([^/]+)/(?:Idle_rotations_([a-z-]+)|anim_([a-z0-9_]+)/([a-z-]+)_(\d+))$")
CARD = ["north", "south", "east", "west"]


def gerar(assets):
    atores = {}
    for k, a in sorted(assets.items()):
        if a.get("status") not in VALIDOS:
            continue
        m = PAT.fullmatch(k)
        if not m:
            continue
        familia, id_, idle, clip, direcao, _ = m.groups()
        ator = atores.setdefault(id_, {"familia": familia, "lado_base": BASE.get(id_, ""), "idle": {}, "clips": {}})
        if ator["familia"] != familia:
            raise ValueError(f"ID duplicado em duas familias: {id_}")
        if idle:
            ator["idle"][idle] = k
            continue
        c = ator["clips"].setdefault(clip, {"fps": 10 if clip.startswith("walk") else 14, "loop": clip.startswith("walk"),
                                             "modo": "distancia" if familia == "animals" and clip == "walk" else "tempo", "direcoes": {}})
        c["direcoes"].setdefault(direcao, []).append(k)
    for id_, ator in atores.items():
        for clip, c in ator["clips"].items():
            for d, frames in c["direcoes"].items():
                frames.sort(key=lambda k: int(k.rsplit("_", 1)[1]))
                ns = [int(k.rsplit("_", 1)[1]) for k in frames]
                if ns != list(range(ns[0], ns[0] + len(ns))):
                    raise ValueError(f"lacuna/duplicata interna em {id_}/{clip}/{d}: {ns}")
    return {"schema": 1, "atores": atores}


def validar(d, assets):
    atores = d["atores"]
    for id_ in ("fazendeira_b", "fazendeiro_b", "teo", "bento", "lucia", "zebu_f1"):
        a = atores[id_]
        dirs = ["north", "south", a["lado_base"]] if a["lado_base"] else CARD
        for dr in dirs:
            assert dr in a["idle"], (id_, "idle", dr)
            assert a["clips"]["walk"]["direcoes"].get(dr), (id_, "walk", dr)
    for rig in ("fazendeira_b", "fazendeiro_b"):
        for nome in ("hoe", "water", "harvest", "chop", "mine", "scythe"):
            c = atores[rig]["clips"][nome + "_v2"]
            assert not c["loop"] and c["fps"] > 0
            assert all(c["direcoes"].get(dr) for dr in CARD), (rig, nome)
    usados = []
    for a in atores.values():
        usados.extend(a["idle"].values())
        for c in a["clips"].values():
            for fs in c["direcoes"].values():
                usados.extend(fs)
    assert len(usados) == len(set(usados)), "IDs duplicados"
    for k in usados:
        a = assets[k]
        assert a["status"] in VALIDOS and a.get("ledger_id") and a.get("sha256"), k
    return len(usados)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--gerar", action="store_true")
    args = parser.parse_args()
    assets = json.loads((ROOT / "godot/art/MANIFEST.json").read_text(encoding="utf-8"))["assets"]
    d = gerar(assets)
    n = validar(d, assets)
    if args.gerar:
        OUT.write_text(json.dumps(d, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    elif json.loads(OUT.read_text(encoding="utf-8")) != d:
        raise SystemExit("CATALOGO_ANIMACOES_FALHA: executar --gerar e revisar o diff")
    print(f"CATALOGO_ANIMACOES_OK atores={len(d['atores'])} arquivos={n}")


if __name__ == "__main__":
    main()
