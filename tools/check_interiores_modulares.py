"""MM17-INT | Gate da engenharia modular de interiores (piloto candidato). Nao aprova arte.
 - o piloto godot/data/pilotos/mercearia_modular.json esta sincronizado com tools/piloto_mercearia_modular.py e com a planta autoral (Jarbas);
 - estrutura fisica valida pelo MESMO validador do gate de plantas (comodos/portas, circulacao, objetos acessiveis);
 - todo kit/movel usado esta registrado no manifesto como CANDIDATO (nunca aprovado) e com procedencia de ledger;
 - a trava de geracao (tools/bloqueio_interiores.json) segue ativa enquanto a direcao grafica nao for aprovada."""
import json, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import check_plantas_funcionais as gate
import piloto_mercearia_modular as pm
import piloto_casa_casad as pc


PILOTOS = [("mercearia_modular", pm, "mercearia"), ("casa_casad_modular", pc, "casa")]


def checar(arq, mod, cid, erros, man, led):
    doc = json.loads((ROOT / f"godot/data/pilotos/{arq}.json").read_text())
    s, prod = mod.sala()
    if doc["sala"] != json.loads(json.dumps(s)):
        erros.append(f"piloto {arq} desatualizado: rode tools/{mod.__name__}.py")
    if doc.get("estado") != "piloto_candidato_nao_aprovado":
        erros.append(f"piloto {arq} nao pode declarar aprovacao")
    sala = doc["sala"]
    if arq == "casa_casad_modular":
        if sala["modular"].get("altura_parede") != 4 or sala["h"] != 18:
            erros.append("piloto casa_d: altura de parede precisa ser 64 px")
        g = sala["modular"]["grade"]
        for x, y in ((2, 0), (12, 5)):
            if not all(g[y + d][x] == "#" for d in range(4)) or g[y + 4][x] in "# ":
                erros.append("piloto casa_d: parede alta sem piso na base")
    r = gate.relatorio(sala)
    erros += [f"{arq} circulacao: " + e for e in r["erros"]]
    erros += [f"{arq} estrutura: " + e for e in gate.validar_estrutura(cid, sala, doc["estrutura"])]
    usados = set(sala["modular"]["soleira"].split()) | {m["sprite"] for m in sala["moveis"]}
    for k in ("pisos", "paredes", "portas", "laterais"):
        usados |= set(sala["modular"].get(k, {}).values())
    for u in sorted(usados):
        a = man.get(u)
        if not a:
            erros.append("componente fora do manifesto: " + u)
        elif a.get("status") != "candidato":
            erros.append("componente do piloto nao pode ser '%s': %s" % (a.get("status"), u))
        elif a.get("ledger_id") not in led:
            erros.append("componente sem procedencia no ledger: " + u)
    return sala, doc, usados


def main():
    erros = []
    man = json.loads((ROOT / "godot/art/MANIFEST.json").read_text())["assets"]
    led = {e["id"] for e in json.loads((ROOT / "ledger/pixellab_ledger.json").read_text())["entries"]}
    info = []
    for arq, mod, cid in PILOTOS:
        sala, doc, usados = checar(arq, mod, cid, erros, man, led)
        info.append("%s %dx%d %d comodos %d portas %d componentes" % (arq, sala["w"], sala["h"], len(doc["estrutura"]["comodos"]), len(doc["estrutura"]["portas_internas"]), len(usados)))
    b = json.loads((ROOT / "tools/bloqueio_interiores.json").read_text())
    if not b.get("ativo"):
        erros.append("trava de geracao de interiores desativada sem aprovacao registrada")
    if erros:
        print("\n".join("FALHA: " + e for e in erros))
        sys.exit(1)
    print("check_interiores_modulares OK: " + "; ".join(info))


if __name__ == "__main__":
    main()
