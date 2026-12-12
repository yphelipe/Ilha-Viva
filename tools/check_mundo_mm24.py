"""Rotas estáticas e planta técnica. O movimento contínuo é testado no Godot."""
from collections import Counter, deque
from itertools import product
import json
from pathlib import Path
import sys

from check_acessos_edificios import ativo, configuracoes
from mundo_mm24 import compilar, MAPA, DIRECOES


def alcance(d, obras, irrigacao, recursos, interditadas=()):
    livres = {(x,y) for y,r in enumerate(d['rows']) for x,t in enumerate(r) if t != 'w'}
    livres.difference_update(interditadas)
    for o in d['objects']:
        if ativo(o,obras,irrigacao,recursos):
            livres.difference_update((o['x']+dx,o['y']+dy) for dx,dy in o['bloqueia'])
    origem = tuple(d['spawn'])
    assert origem in livres
    fila = deque([origem])
    dist = {origem:0}
    while fila:
        x,y = fila.popleft()
        for dx,dy in DIRECOES:
            c = x+dx,y+dy
            if c in livres and c not in dist:
                dist[c] = dist[x,y]+1
                fila.append(c)
    return dist


def conferir(d):
    from check_plantas_funcionais import validar_estrutura
    sala = d['salas']['mercearia']
    assert not validar_estrutura('mercearia',sala,sala['estrutura'])
    m = d['mundo']
    assert json.loads(json.dumps(compilar(d))) == m
    assert Counter(''.join(m['agua']).replace('.','')) == dict(S=526,R=85,L=43,N=37)
    projetos = json.loads((MAPA.parent/'projetos_propriedade.json').read_text())['projetos']
    n = 0
    for obras,irrigacao,recursos in product(configuracoes(projetos),[False,True],[False,True]):
        dist = alcance(d,obras,irrigacao,recursos)
        for nome,c in m['destinos'].items():
            assert tuple(c) in dist, (nome,obras,irrigacao,recursos)
        for corpo in m['corpos']:
            assert any((x+dx,y+dy) in dist for y,r in enumerate(m['agua']) for x,t in enumerate(r)
                       if t == corpo for dx,dy in DIRECOES), corpo
        n += 1
    for ponte in [(77,19),(99,11)]:
        assert (116,23) in alcance(d,{},False,True,[ponte])
    print('MUNDO_MM24_OK', n, 'estados', len(m['destinos']), 'destinos', len(m['corpos']), 'corpos')


def planta(d,arquivo):
    # Diagrama da malha, sem sprites de jogo. Uma unidade corresponde a um tile.
    m = d['mundo']
    cores = dict(F='#c8d69f',P='#d1bd88',V='#efd8ac',N='#99c1ae',M='#87ae78',R='#649984',A='#c6ad89',C='#f2dfae')
    svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1340 534">',
           '<rect width="100%" height="100%" fill="#192e33"/>',
           '<g fill="#fff6e3" font-family="sans-serif" font-size="15">',
           '<text x="30" y="32" font-size="20">Ilha Viva   /   Planta de circulação     ·     Norte ↑     ·     128 × 38</text>',
           '<g transform="translate(30 52) scale(10)">']
    for y,r in enumerate(d['rows']):
        for x,t in enumerate(r):
            cor = {'w':'#407896','p':'#fff7da','f':'#b57650'}.get(t,cores[m['zonas'][y][x]])
            svg.append(f'<path fill="{cor}" d="M{x} {y}h1v1h-1Z"/>')
    for o in d['objects']:
        if ativo(o,{},False,True):
            for dx,dy in o['bloqueia']:
                svg.append(f'<path fill="#263e39" opacity=".65" d="M{o["x"]+dx} {o["y"]+dy}h1v1h-1Z"/>')
    svg.append('</g>')
    for i,(nome,(x,y)) in enumerate(m['destinos'].items(),1):
        cx,cy = 35+10*x,57+10*y
        svg.append(f'<circle cx="{cx}" cy="{cy}" r="10" fill="#9a4631"/><text x="{cx}" y="{cy+5}" text-anchor="middle" font-size="13">{i}</text>')
        svg.append(f'<text x="{30+183*((i-1)%7)}" y="{463+25*((i-1)//7)}">{i}  {nome.capitalize()}</text>')
    svg.append('<text x="30" y="518" font-size="13">Traços claros indicam caminhos. Pegadas escuras indicam obstáculos iniciais. A água está em azul.</text></g></svg>')
    Path(arquivo).write_text('\n'.join(svg))


if __name__ == '__main__':
    mapa = json.loads(MAPA.read_text())
    conferir(mapa)
    if len(sys.argv) == 2:
        planta(mapa,sys.argv[1])
