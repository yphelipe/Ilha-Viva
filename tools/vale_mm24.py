"""Estuário do sul. A primeira faixa de 38 linhas conserva todos os IDs e células."""
import json
import random
from mundo_mm24 import MAPA

# Contorno da costa por latitude. A última linha fecha a foz no mar.
COSTA = [44,46,48,49,52,54,53,51,52,49,46,45,41,39,34,28,19,0]
# Braço fluvial que desce da fonte até a foz, extremos inclusivos.
RIO = {40:(4,6),41:(3,7),42:(4,7),43:(6,8),44:(7,10),45:(9,12),
       46:(10,12),47:(10,11),48:(8,11),49:(6,9),50:(5,8),51:(5,9),
       52:(4,10),53:(2,12),54:(0,15)}


def aplicar(d):
    if d['h'] == 38 + len(COSTA):
        return
    assert d['h'] == 38 and d['w'] == 128
    g = [list(r) for r in d['rows']]
    for y,end in enumerate(COSTA,38):
        a,b = RIO.get(y,(-1,-1))
        g.append(['w' if a <= x <= b or x >= end else 'g' for x in range(d['w'])])
    def trilha(*pontos):
        for (x,y),(a,b) in zip(pontos,pontos[1:]):
            while (x,y) != (a,b):
                assert g[y][x] != 'w', (x,y)
                g[y][x] = 'p'
                if x != a:
                    x += 1 if a>x else -1
                else:
                    y += 1 if b>y else -1
        g[y][x] = 'p'
    # Duas saídas do loteamento. A estrada se divide ao redor do pomar.
    trilha((24,38),(24,39),(23,41),(21,44),(22,46),(26,48),(34,48),(36,46),(39,45),(44,45),(47,44))
    trilha((39,38),(37,40),(36,42),(38,45))
    trilha((23,41),(18,42),(15,43),(11,43))
    trilha((21,44),(17,46),(16,48),(14,49))
    trilha((26,48),(25,50),(24,52),(20,52))
    trilha((37,40),(31,40),(29,39),(24,39))
    trilha((11,43),(10,41),(8,41))
    trilha((15,43),(15,44),(17,46))
    trilha((39,45),(39,48),(37,49))
    reservadas = {(x,y) for y,r in enumerate(g) for x,t in enumerate(r) if t=='p'}
    rng = random.Random(2402)
    def obj(id_,tipo,x,y,largura=1,texto='',**extra):
        cells = [(x+i,y) for i in range(largura)]
        assert all(g[b][a]=='g' and (a,b) not in reservadas for a,b in cells), (id_,x,y)
        reservadas.update(cells)
        gat = [dict(dx=0,dy=0,tipo='ler',texto=texto)] if texto else []
        d['objects'].append(dict(id='vs_'+id_,tipo=tipo,x=x,y=y,
            bloqueia=[[i,0] for i in range(largura)],gatilhos=gat,**extra))
    obj('placa','placa',25,38,texto='Vale do Sul. Oeste: fonte e pomar. Leste: rancho. Sul: foz.')
    obj('posto','rack_peixe',44,44,3,'Teo vem nos dias 9 e 23 de sol, salvo feira.')
    obj('barco','barco',49,44,3,'Na vazante o barco descansa longe das raízes.')
    obj('cais','barril',47,43,2,'Os pescadores dividem a água da viagem.')
    obj('descanso','banco',41,47,2,'O banco dá vista para a foz.')
    obj('rede','caixote',42,44,2,'Caixa de mudas da associação dos pescadores.')
    obj('nascente','placa',11,42,texto='O rio nasce entre as pedras e curva para o sul.')
    obj('curva','placa',13,48,texto='Nesta curva o rio alarga durante as chuvas.')
    obj('foz','placa',20,51,texto='As raízes junto à foz dão abrigo aos peixes jovens.')
    for i,(x,y) in enumerate([(19,40),(15,41),(18,45),(26,43),(30,45),(33,42)]):
        obj('pomar'+str(i),'pomar',x,y)
    for i,(x,y) in enumerate([(30,42),(34,46),(14,40)]):
        id_ = 'galho'+str(i)
        obj(id_,'galhada',x,y,cond='recurso:vs_'+id_,recurso=dict(item='madeira',qtd=2,rebrota=5))
    # Cada núcleo restaurado revela plantas de margem sem novas colisões.
    for marco,cells in {'nascente':[(4,39),(7,40),(8,42)],'curva':[(13,46),(12,48),(10,49)],
                         'foz':[(16,54),(19,53),(23,53)]}.items():
        for i,(x,y) in enumerate(cells):
            obj(marco+str(i),'taboa' if i==1 else 'junco',x,y,cond='margem:'+marco)
            d['objects'][-1]['bloqueia'] = []
    fixas = list(reservadas)
    altas = [(o['x'],o['y']) for o in d['objects'] if o['y']>=35]
    candidatas = [(x,y) for y in range(38,55) for x in range(1,COSTA[y-38]-1) if g[y][x]=='g']
    rng.shuffle(candidatas)
    for x,y in candidatas:
        if (x,y) in reservadas or any(abs(x-a)<=1 and 0<=y-b<=2 for a,b in fixas):
            continue
        if any((x-a)**2+(y-b)**2<10 for a,b in altas):
            continue
        tipos = ['bambu','palmeira_rafia','ravenala'] if x<14 else (['coqueiro','pandano'] if x>35 else ['tamarindo','mangueira','acacia'])
        obj(f'copa_{x}_{y}',rng.choice(tipos),x,y)
        altas.append((x,y))
    for x,y in candidatas:
        if (x,y) in reservadas or rng.random() > 0.16 or any(abs(x-a)+abs(y-b)<2 for a,b in reservadas):
            continue
        tipo = rng.choice(['samambaia','arbusto','hibisco','pervinca','cafeeiro'])
        obj(f'baixo_{x}_{y}',tipo,x,y)
    # O pandano na única entrada da ponta fechava duas células junto ao barco.
    # Mover o tronco após o sorteio preserva IDs e o resto do mapa.
    pandano = next(o for o in d['objects'] if o['id'] == 'vs_copa_52_43')
    assert pandano['tipo'] == 'pandano' and (53, 43) not in reservadas and g[43][53] == 'g'
    pandano['x'] = 53
    d['rows'] = [''.join(r) for r in g]
    d['h'] = len(g)


if __name__ == '__main__':
    mapa = json.loads(MAPA.read_text())
    aplicar(mapa)
    MAPA.write_text(json.dumps(mapa,separators=(',',':')))
