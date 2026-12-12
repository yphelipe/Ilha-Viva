"""Verifica procedência e paridade física dos ensaios. Não concede aprovação."""
from copy import deepcopy
from hashlib import sha256
import json
from ambientes_mm29 import RAIZ, equipar, plantas
from identidade_mm30 import CANAIS, FAMILIAS, resolver, validar_familias

# Instantâneos canônicos dos contratos físicos de 968dce1 (antes da refatoração).
FISICA = {
    "oficina": "2530162c002cc2c103ad060c5583b69ce0c01b904d71ca437bc6af2a7fa9cdea",
    "cozinha_comunitaria": "b43dc89eb2277f4e9b878e28bd11280783020cb50aba92309548a5741c69f6e7",
}


def verificar(p, man, ledger):
    campos = "id w h rows objetos postos saida spawn cliente estrutura migracoes_planta"
    dados = {k: p[k] for k in campos.split()}
    assert sha256(json.dumps(dados, sort_keys=True).encode()).hexdigest() == FISICA[p["id"]]
    mod = p["modular"]
    assert all(0 <= a < b <= 32 for a,b in mod["faixas"].values())
    usados = {mod["soleira"]}
    for canal in CANAIS:
        usados.update(mod[canal].values())
    assert all("kit_casad_" not in k for k in usados)
    usados.update(m["sprite"] for m in p["moveis"])
    for k in sorted(usados):
        arte = man[k]
        assert arte["pixellab_job"] and arte["ledger_id"] in ledger, k
        assert sha256((RAIZ/arte["file"]).read_bytes()).hexdigest() == arte["sha256"], k
        if k.startswith("sprites/kit_"):
            assert [arte["w"],arte["h"]] == [32,16 if k.endswith("_soleira") else 32], k
    return usados


def recusar(fn):
    try:
        fn()
    except ValueError:
        return
    raise AssertionError("Contrato inválido aceito")


def main():
    man = json.loads((RAIZ/"godot/art/MANIFEST.json").read_text())["assets"]
    ledger = {r["id"] for r in json.loads((RAIZ/"ledger/pixellab_ledger.json").read_text())["entries"]}
    oficina = equipar(plantas._carregar()["oficina"])
    cozinha = equipar(json.loads((RAIZ/"Obsidian/plantas/MM27_COZINHA.json").read_text()))
    usados = [verificar(p,man,ledger) for p in [oficina,cozinha]]
    duplicada = deepcopy(FAMILIAS["oficina"])
    duplicada["moveis"] = FAMILIAS["cozinha_comunitaria"]["moveis"]
    recusar(lambda: validar_familias(dict(oficina=FAMILIAS["oficina"],cozinha=duplicada)))
    duplicada["justificativa_reuso"] = "Segundo salão da mesma cooperativa"
    validar_familias(dict(oficina=FAMILIAS["oficina"],anexo=duplicada))
    disfarce = deepcopy(FAMILIAS)
    disfarce["cozinha_comunitaria"]["zonas"]["a"] = disfarce["oficina"]["zonas"]["a"]
    recusar(lambda: validar_familias(disfarce))
    grade = oficina["modular"]["grade"]
    recusar(lambda: resolver("cozinha_comunitaria",grade))
    alternativo = deepcopy(FAMILIAS)
    alternativo["oficina"]["zonas"]["d"]["piso"] = "kit_celeiro_pisoB"
    outro = resolver("oficina",grade,alternativo)
    esperado = deepcopy(oficina["modular"])
    esperado["pisos"]["d"] = "sprites/kit_celeiro_pisoB"
    assert outro == esperado
    print("Peças por família",list(map(len,usados)),"compartilhadas",sorted(usados[0]&usados[1]))
    print("IDENTIDADE_MM30_OK")


if __name__ == "__main__":
    main()
