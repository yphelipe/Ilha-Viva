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


def main():
    erros = []
    doc = json.loads((ROOT / "godot/data/pilotos/mercearia_modular.json").read_text())
    s, prod = pm.sala()
    if doc["sala"] != json.loads(json.dumps(s)):
        erros.append("piloto desatualizado: rode tools/piloto_mercearia_modular.py")
    if doc.get("estado") != "piloto_candidato_nao_aprovado":
        erros.append("piloto nao pode declarar aprovacao")
    sala = doc["sala"]
    r = gate.relatorio(sala)
    erros += ["circulacao: " + e for e in r["erros"]]
    erros += ["estrutura: " + e for e in gate.validar_estrutura("mercearia", sala, doc["estrutura"])]
    man = json.loads((ROOT / "godot/art/MANIFEST.json").read_text())["assets"]
    usados = set(sala["modular"]["soleira"].split()) | {m["sprite"] for m in sala["moveis"]}
    for k in ("pisos", "paredes", "portas"):
        usados |= set(sala["modular"][k].values())
    led = {e["id"] for e in json.loads((ROOT / "ledger/pixellab_ledger.json").read_text())["entries"]}
    for u in sorted(usados):
        a = man.get(u)
        if not a:
            erros.append("componente fora do manifesto: " + u)
        elif a.get("status") != "candidato":
            erros.append("componente do piloto nao pode ser '%s': %s" % (a.get("status"), u))
        elif a.get("ledger_id") not in led:
            erros.append("componente sem procedencia no ledger: " + u)
    b = json.loads((ROOT / "tools/bloqueio_interiores.json").read_text())
    if not b.get("ativo"):
        erros.append("trava de geracao de interiores desativada sem aprovacao registrada")
    if erros:
        print("\n".join("FALHA: " + e for e in erros))
        sys.exit(1)
    print("check_interiores_modulares OK: piloto %dx%d, %d comodos, %d portas internas, %d componentes candidatos" % (sala["w"], sala["h"], len(doc["estrutura"]["comodos"]), len(doc["estrutura"]["portas_internas"]), len(usados)))


if __name__ == "__main__":
    main()
