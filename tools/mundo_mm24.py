"""Compila máscaras do mapa mestre sobre o layout final, sem alterar terreno ou objetos."""
from collections import deque
import json
from pathlib import Path

MAPA = Path(__file__).resolve().parents[1] / 'godot/data/farm_layout.json'
DIRECOES = ((1,0),(-1,0),(0,1),(0,-1))
# Símbolos apenas no arquivo compilado. Identidade pública sempre textual.
ZONAS = {
    'F': ('fazenda','Fazenda','Lavoura e criação',[(7,8),(18,10),(28,17),(37,12)],['jogador']),
    'P': ('pasto','Terras do sul','Obras e pasto',[(8,28),(19,30),(35,30)],['jogador']),
    'V': ('vila','Povoado','Praça e comércio',[(49,18),(60,19),(69,19),(46,9),(60,12),(75,19)],['lucia','bento','teo']),
    'N': ('nascente','Nascente','Pesca do povoado',[(66,9),(75,4)],['teo']),
    'M': ('mata_baobas','Mata dos Baobás','Trilhas e coleta',[(83,19),(94,9),(99,11),(97,22)],['teo']),
    'R': ('riacho','Alto do riacho','Lago da mata',[(108,10),(123,5)],['teo']),
    'A': ('acampamento','Acampamento','Pedral e repouso',[(116,23),(121,15)],[]),
    'D': ('vale_sul','Vale do Sul','Pomar e recuperação das margens',[(10,41),(21,44),(24,50),(1,46)],['teo']),
    'B': ('rancho','Rancho da Foz','Pesca e conservação',[(40,45),(46,45),(37,49)],['teo']),
    'C': ('costa','Costa','Pesca costeira',[(52,30),(70,30),(93,27),(106,30),(123,32),(100,33),(101,32)],['teo']),
}
# O corpo inteiro pertence ao mesmo estoque, mesmo se passar de uma região a outra.
AGUAS = {
    'L': ('lagoa_fazenda','lagoa',(30,11),'F','lagoa fechada'),
    'N': ('olho_agua','lagoa',(68,1),'N','nascente do povoado'),
    'R': ('riacho_mata','mata',(127,3),'R','da cabeceira nordeste ao lago'),
    'S': ('mar_sul','enseada',(93,28),'C','enseada aberta ao mar'),
}
DESTINOS = {
    'casa':[7,8], 'mercearia':[50,18], 'oficina':[69,19], 'teo':[60,12], 'praca':[60,19],
    'nascente':[66,9], 'pasto':[24,29], 'estrada':[77,19], 'clareira':[99,11],
    'lago':[108,10], 'enseada':[93,27], 'acampamento':[116,23], 'pedral':[121,15], 'barril':[118,22], 'banco':[114,26],
    'rancho':[44,45], 'fonte':[11,43], 'curva':[13,49], 'foz':[20,52], 'pomar':[19,41], 'cozinha':[54,19],
}

def compilar(d):
    zonas, aguas = {}, {}
    terra = {(x,y) for y,r in enumerate(d['rows']) for x,t in enumerate(r) if t != 'w'}
    agua = {(x,y) for y,r in enumerate(d['rows']) for x,t in enumerate(r) if t == 'w'}
    sul = d['h'] == 72
    mares = sul and (59,62) in terra
    def preencher(sementes, permitidas):
        fila = deque(sementes)
        vistos = {}
        while fila:
            c, chave = fila.popleft()
            if c not in permitidas or c in vistos:
                continue
            vistos[c] = chave
            # A água da lagoa corre sob a porteira do pomar e o arco da vila.
            # A parte de cima é solo seco, sem pesca nem novo estoque.
            if chave == "L":
                if c == (38, 13) and d["rows"][13][39:41] == "pp":
                    fila.append(((41, 13), chave))
                if c == (42, 19) and d["rows"][20][42:44] == "pp":
                    fila.append(((42, 22), chave))
            if chave == "N" and c == (68,1) and d["rows"][2][67:70] == "ppp":
                fila.append(((68,3),chave))  # caudal sob a ponte de madeira
            # Canal do mangue. As estacas deixam a água do estuário circular.
            if sul and chave=="S" and c==(16,55) and d["rows"][55][17:19]=="pp":
                fila.append(((19,55),chave))
            # A maré cruza por baixo da passagem alta. O topo permanece
            # piso caminhável, sem pescar nem abastecer no meio da ponte.
            if sul and chave == 'S' and c == (38,54) and d['rows'][54][37] == 'p':
                fila.append(((36,54),chave))
            # Escoamento sob a travessia do baixio. Sem criar um estoque
            # independente para a pequena enseada entre os dois caminhos.
            if mares and chave == 'S' and c == (55,61) and d['rows'][62][55] == 'p':
                fila.append(((55,63),chave))
            for dx,dy in DIRECOES:
                fila.append(((c[0]+dx,c[1]+dy),chave))
        return vistos
    for chave,(id_,estoque,origem,zona,fluxo) in AGUAS.items():
        corpo = preencher([(origem,chave)],agua)
        if not corpo or corpo.keys() & aguas.keys():
            raise ValueError('Origem inválida ou corpos unidos: '+id_)
        aguas.update(corpo)
        zonas.update(dict.fromkeys(corpo,zona))
    if aguas.keys() != agua:
        raise ValueError('Água sem corpo cadastrado')
    sementes = [(c,k) for k,z in ZONAS.items() for c in z[3]]
    destinos = dict(DESTINOS)
    if sul:
        sementes.extend([((24,60),'C'), ((37,60),'C')])
        destinos.update(travessia=[37,58], viveiro=[27,65], entregas=[33,65])
    if mares:
        destinos.update(baixio=[59,62], banca_mares=[66,65], mesa_mares=[74,61], secador=[70,64])
    if any(o['id'] == 'casa_redes' for o in d['objects']):
        destinos['casa_redes'] = [88,63]
    if any(o['id'] == 'pc_placa_ponta' for o in d['objects']):
        destinos.update(ponta=[102,60], mirante=[110,56], bosque_ponta=[110,65])
    if any(o["id"] == "cabo_hibisco_120_47" for o in d["objects"]):
        destinos["cabo"] = [120,48]
    if "tinturaria" in d.get("salas", {}):
        destinos["tinturaria"] = [101,42]
    if d["rows"][42][95]=="p":
        from enseada_fibras import DESTINOS as fibras
        destinos.update(fibras)
    for sede in ("padaria","moinho","estufim","entreposto"):
        if sede in d.get("salas",{}):
            destinos[sede]=d["salas"][sede]["fora"]
    if sul and d["rows"][57][11]=="p":
        from rotas_natureza import MANGUE
        destinos.update(MANGUE)
    if "apiario" in d.get("salas",{}):
        from rotas_natureza import SERRA
        destinos.update(SERRA)
    if "cura" in d.get("salas",{}):
        from rotas_natureza import ENCOSTA
        destinos.update(ENCOSTA)
    if any(c not in terra for c,k in sementes):
        raise ValueError('Marco em água')
    zonas.update(preencher(sementes,terra))
    if len(zonas) != d['w']*d['h']:
        raise ValueError(terra - zonas.keys())
    def linhas(m):
        return [''.join(m.get((x,y),'.') for x in range(d['w'])) for y in range(d['h'])]
    regioes = {}
    for k,(id_,nome,uso,_,pessoas) in ZONAS.items():
        vizinhas = {zonas[(x+dx,y+dy)] for x,y in terra if zonas[x,y]==k
                    for dx,dy in DIRECOES if (x+dx,y+dy) in terra}
        regioes[k] = dict(id=id_,nome=nome,uso=uso,moradores=pessoas,
                          conexoes=sorted(ZONAS[v][0] for v in vizinhas-{k}),
                          destinos=[n for n,c in destinos.items() if zonas[tuple(c)]==k])
    return dict(regioes=regioes,zonas=linhas(zonas),agua=linhas(aguas),destinos=destinos,
                corpos={k:dict(id=i,habitat=h,origem=c,fluxo=f) for k,(i,h,c,_,f) in AGUAS.items()})

if __name__ == '__main__':
    mapa = json.loads(MAPA.read_text())
    mapa['mundo'] = compilar(mapa)
    # A abertura da esquerda já existe na arte e na parede física.
    mapa['salas']['mercearia']['estrutura'] = {
        'comodos':[dict(id='loja',uso='venda e entregas',seed=[8,10]),
                   dict(id='estoque',uso='separação de pedidos',seed=[4,5])],
        'portas_internas':[dict(liga=['loja','estoque'],cells=[[1,7],[1,6]],
                                acesso='servico',frente=[1,8])],
    }
    MAPA.write_text(json.dumps(mapa,separators=(',',':')))
