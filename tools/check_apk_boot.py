"""Inspeciona o APK REAL e prepara um ZIP de recursos para executar fora da arvore fonte.
Sem alterar APK, saves, renderer ou export template. Uso: python tools/check_apk_boot.py APK --pack ZIP.
"""
import argparse
import json
import re
from pathlib import Path, PurePosixPath
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def inspect(apk, pack=None, diagnostico=False):
    with zipfile.ZipFile(apk) as z:
        nomes = set(z.namelist())
        if "assets/project.binary" not in nomes and "assets/project.godot" not in nomes:
            raise ValueError("APK sem project.binary/project.godot em assets; formato inesperado")
        assets = {n.removeprefix("assets/") for n in nomes if n.startswith("assets/") and not n.endswith("/")}
        # Godot exporta GDScript como .gdc e remap, ou .gd em modo texto.
        def script_presente(stem):
            return any(stem + suf in assets for suf in (".gd", ".gdc", ".gd.remap", ".gde"))
        faltam = [s for s in ("scripts/main", "scripts/sim/farm_sim", "scripts/world/world_view",
                               "scripts/ui/criacao", "scripts/ui/hud") if not script_presente(s)]
        cenas = [p.relative_to(ROOT / "godot").as_posix() for p in (ROOT / "godot/data/cenas").glob("*.json")]
        dados = ["data/farm_layout.json", "data/projetos_propriedade.json", "data/retratos.json", "data/catalogo_animacoes.json", "data/pedidos_comunidade.json", "data/agendas_npc.json", "data/ambiente_luz.json", "data/luzes_locais.json", "data/estoques_lojas.json", "data/correio.json", "data/receitas_variantes.json", "data/profissoes.json"] + cenas
        faltam += [p for p in dados if p not in assets]
        if not any(p in assets for p in ("scenes/main.tscn", "scenes/main.tscn.remap", "scenes/main.scn")):
            faltam.append("scenes/main.tscn")
        qa = sorted(p for p in assets if p.startswith("scripts/tests/") and p.endswith((".gd", ".gdc", ".gd.remap", ".gde")))
        preloads = []
        for p in (ROOT / "godot/scripts").rglob("*.gd"):
            if "tests" in p.relative_to(ROOT / "godot/scripts").parts:
                continue
            for m in re.finditer(r'preload\s*\(\s*["\']res://scripts/tests/[^"\']+', p.read_text(encoding="utf-8")):
                preloads.append(str(p.relative_to(ROOT)) + ": " + m.group())
        info = {"apk": Path(apk).name, "assets": len(assets), "arm64": "lib/arm64-v8a/libgodot_android.so" in nomes,
                "x86_64": "lib/x86_64/libgodot_android.so" in nomes, "faltam": faltam, "scripts_teste": qa,
                "preloads_testes_no_codigo_atual": preloads}
        print(json.dumps(info, ensure_ascii=False))
        if pack:
            # Reutilizar os bytes exportados do APK, não os arquivos fonte.
            with zipfile.ZipFile(pack, "w", zipfile.ZIP_DEFLATED, compresslevel=1) as out:
                for p in sorted(assets):
                    pp = PurePosixPath(p)
                    if pp.is_absolute() or ".." in pp.parts:
                        raise ValueError("caminho de asset invalido")
                    out.writestr(p, z.read("assets/" + p))
        return 0 if diagnostico or (not faltam and not qa and not preloads and (info["arm64"] or info["x86_64"])) else 1


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("apk", type=Path)
    p.add_argument("--pack", type=Path)
    p.add_argument("--diagnostico", action="store_true", help="somente inspecionar APK antigo; nao aprova")
    a = p.parse_args()
    return inspect(a.apk, a.pack, a.diagnostico)


if __name__ == "__main__":
    raise SystemExit(main())
