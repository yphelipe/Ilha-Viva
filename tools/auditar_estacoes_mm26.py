"""Compara agregados da referência com acessos de Ilha Viva, sem exportar mapas."""
from itertools import product
import json
from check_mundo_mm24 import MAPA, alcance, configuracoes, DIRECOES


def auditar():
    pasta = MAPA.parents[2] / 'referencias/stardew_valley/biblioteca_mm17'
    ref = json.loads((pasta / 'metricas_mapas_il_mm20.json').read_text())['maps']
    meta = json.loads((pasta / 'metricas_mapas_tbin.json').read_text())
    assert ref['fully_parsed'] == meta['map_xnb']
    print('Referência', meta['map_xnb'], 'mapas')
    print('Slots vazios %', round(100 * ref['empty_slots'] / ref['tile_slots'], 2))
    print('Animados entre ocupados %', round(100 * ref['animated_tiles'] /
          (ref['tile_slots'] - ref['empty_slots']), 2))
    for k in ['Fall_Objects', 'Winter_Objects', 'SeasonOverride', 'BrookSounds']:
        print(k, meta['properties'][k])
    for k in ['NoFishing', 'WaterSource', 'NPCBarrier']:
        print(k, ref['tile_property_counts'][k])
    d = json.loads(MAPA.read_text())
    projetos = json.loads((MAPA.parent / 'projetos_propriedade.json').read_text())['projetos']
    # Pontos de chegada reais que os testes de interação usam, mais margens.
    alvos = {'pasto': (16, 20), 'vila': (54, 17), 'pomar': (17, 42)}
    margens = {k: set() for k in 'NRS'}
    for y, linha in enumerate(d['mundo']['agua']):
        for x, k in enumerate(linha):
            if k in margens and (k != 'R' or (x >= 119 and y < 6)):
                margens[k].update((x+dx, y+dy) for dx, dy in DIRECOES)
    cenarios = []
    for estado in product(configuracoes(projetos), [False, True], [False, True]):
        dist = alcance(d, *estado)
        passos = {nome: dist[c] for nome, c in alvos.items()}
        for nome, borda in margens.items():
            passos[nome] = min(dist[p] for p in borda if p in dist)
        cenarios.append(passos)
    print('Estados', len(cenarios))
    for nome in cenarios[0]:
        custos = [c[nome] for c in cenarios]
        print(nome, min(custos), max(custos))


if __name__ == '__main__':
    auditar()
