"""Análise offline dos agregados autorizados e dos contratos do Ilha Viva."""
from collections import Counter
import hashlib
import itertools
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BIB = ROOT / "referencias/stardew_valley/biblioteca_mm17"


def ler(p):
    return json.loads(p.read_text())


def agregado(id):
    return ler(BIB / f"metricas_{id}.json")


def referencia():
    mapas = agregado("mapas_tbin")["layer_combinations"]
    for vias in [True, False]:
        grupo = {k:n for k,n in mapas.items() if ("Paths" in k) == vias}
        frente = sum(n for k,n in grupo.items() if "AlwaysFront" in k)
        print(f"Paths={vias} • AlwaysFront {frente}/{sum(grupo.values())} = {frente/sum(grupo.values()):.1%}")
    e = agregado("eventos_progresso")
    q, b, a = e["quests"], e["bundles"], e["events"]["commands"]
    print("Entregas", q["types"]["ItemDelivery"], "/", q["fully_decoded"],
          "• grupos com escolha parcial", b["groups_allowing_subset"], "/", b["fully_decoded"])
    print("Pausas por fala (frequências globais)", round(a["pause"]/a["speak"],2))
    d = agregado("ecossistema_terreno")["fully_decoded"]
    print("Caminhos com textura de inverno",d["FloorsAndPaths"]["winter_texture"],"/",d["FloorsAndPaths"]["records"])
    print("Rebrota", d["Crops"]["regrowing"],"/",d["Crops"]["records"],
          "• peixes de vara por comportamento",d["Fish"]["behavior"])


def auditar():
    arte = ler(ROOT/"godot/art/MANIFEST.json")["assets"]
    lotes = ler(ROOT/"ledger/pixellab_ledger.json")
    jobs = {e["id"]:e for e in lotes["entries"] if e["id"].endswith("_mm28")}
    assert len(jobs)==6
    for e in jobs.values():
        assert e["status"]=="settled" and e["actual"]==1 and e["balance_after"]>=300
        assert abs(e["balance_before"]-e["balance_after"]-e["actual"])<0.0001
    originais = Counter()
    estados = Counter()
    for a in arte.values():
        if a.get("ledger_id") in jobs:
            job = jobs[a["ledger_id"]]
            assert a["pixellab_job"] == job["job_id"]
            assert hashlib.sha256((ROOT/a["file"]).read_bytes()).hexdigest() == a["sha256"]
            originais[job["id"]] += 1
            estados[a["status"]] += 1
    assert sum(originais.values()) == 36 and len(originais)==6
    for nome in ["gelo_mm28","trilha_outono_mm28"]:
        pasta = ROOT/"art_candidatos/terrain"/nome
        assert {p.stem for p in pasta.glob("*.png")} == {"".join(k) for k in itertools.product("lu",repeat=4)}
    print("Por geração",dict(originais),"• estados",dict(estados))
    print("Custo único",sum(e["actual"] for e in jobs.values()))
    atores = ler(ROOT/"godot/data/catalogo_animacoes.json")["atores"]
    for hz in [12,15,24,30,60]:
        perdidos = total = 0
        for ator in ("fazendeira_b","fazendeiro_b"):
            for clip in atores[ator]["clips"].values():
                if clip["loop"]:
                    continue
                for quadros in clip["direcoes"].values():
                    n = len(quadros)
                    # Modelo de atualização após dt, sem inferir o instante físico de contato.
                    vistos = {tick*clip["fps"]//hz for tick in range(1,1+n*hz) if tick*clip["fps"]<n*hz}
                    perdidos += n-len(vistos)
                    total += n
        print(hz,"Hz • quadros não amostrados",perdidos,"/",total)


if __name__ == "__main__":
    referencia()
    auditar()
