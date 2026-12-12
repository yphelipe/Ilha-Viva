"""Cruzamentos reproduzíveis dos agregados autorizados e dos planos do Ilha Viva."""
from collections import Counter
import math
import json
import statistics
from ambientes_mm29 import equipar, plantas, RAIZ

def dados(nome):
    p = RAIZ/"referencias/stardew_valley/biblioteca_mm17"/f"metricas_{nome}.json"
    return json.loads(p.read_text())

def estudo():
    camadas = dados("mapas_tbin")["layer_combinations"]
    caminhos = sum(n for k,n in camadas.items() if "Paths" in k)
    sob_copa = sum(n for k,n in camadas.items() if "Paths" in k and "AlwaysFront" in k)
    outras = sum(n for k,n in camadas.items() if "Paths" not in k and "AlwaysFront" in k)
    print("AlwaysFront com Paths",sob_copa,caminhos,"sem Paths",outras,sum(camadas.values())-caminhos)
    agenda = dados("apks_completo")["catalogos_neutros_decodificados"]["agendas"]
    print("Etapas com hora por entrada, incluindo remissões",round(agenda["etapas_com_horario"]/agenda["entradas"],2))
    eventos = dados("eventos_progresso")
    e = eventos["events"]
    b = eventos["bundles"]
    print("Razão máximo/mediana de segmentos", round(e["root_scripts_max_segments"]/e["root_scripts_median_segments"],2))
    print("Alternativas acima das vagas",b["requirement_triples"]-b["required_slots_including_currency"])
    moveis = dados("mobiliario")["furniture"]
    print("Decoração, quadros e tapetes por registro",round(sum(moveis["types"][k] for k in ("decor","painting","rug"))/moveis["entries"],3))
    for planta in [plantas._carregar()["oficina"],json.loads((RAIZ/"Obsidian/plantas/MM27_COZINHA.json").read_text())]:
        p = equipar(planta)
        chao = sum(r.count("f") for r in p["rows"])
        ocupadas = Counter(tuple(c) for o in p["objetos"] for c in o["bloqueia"])
        assert max(ocupadas.values()) == 1
        print(p["id"],"chão",chao,"ocupadas",len(ocupadas),"livres",chao-len(ocupadas),"postos",len(p["postos"]))
    cartas = json.loads((RAIZ/"godot/data/correio.json").read_text())["cartas"]
    print("Condições por carta",dict(Counter(len(c["condicoes"]) for c in cartas)))
    for fps in [30,60,120]:
        atrasos = []
        for quadro in [4,5]:
            t = quadro/14
            atrasos.append(1000*(math.ceil(t*fps)/fps-t))
        print(fps,"Hz, atraso médio teórico por limiar em ms",round(statistics.mean(atrasos),2))

if __name__ == "__main__":
    estudo()
