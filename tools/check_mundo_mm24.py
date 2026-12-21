"""Rotas estáticas e planta técnica. O movimento contínuo é testado no Godot."""
from collections import Counter, deque
from itertools import product
import hashlib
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
    # Geometria e IDs do save anterior à expansão (ec56892).
    # Desfazer apenas os trechos de via e espécies declarados, sem alterar o mapa.
    from vias_mm27 import pavimentar
    from jardins_vila import jardins
    from padaria_moinho import montar as montar_broa, desfazer as desfazer_broa, SEDES
    novo = d
    d = json.loads(json.dumps(novo))
    import rota_mudas, vila21
    import oito_ilha
    oito_ilha.desfazer(d)
    vila21.desfazer(d)   # lote 21: folhosas acrescentadas depois da cadeia historica
    rota_mudas.desfazer(d)
    encosta=json.loads(json.dumps(d))
    assert len(encosta["mundo"]["destinos"])==48
    from rotas_natureza import desfazer, montar as ampliar, MANGUE, ILHAS, PONTES
    desfazer(d)
    assert len(d['mundo']['destinos'])==40
    copia=json.loads(json.dumps(d))
    ampliar(copia)
    assert json.loads(json.dumps(copia))==encosta
    rota_mudas.montar(copia)
    vila21.montar(copia)
    oito_ilha.montar(copia)
    assert json.loads(json.dumps(copia))==novo
    # A remontagem acima usa a arte de produção. Daqui para trás, usar
    # os nomes das salas contemporâneos dos hashes, só na cópia histórica.
    from compat_salas_2112 import converter_telas
    converter_telas(d, para_legado=True)
    import arquitetura_vila
    arquitetura_vila.desfazer(d["salas"])
    desfazer_broa(d)
    d = json.loads(json.dumps(d))
    # F-L20-1: restaurar a posicao historica da pedra vruped (47,10) so para as verificacoes por hash do legado.
    objs0 = json.loads(json.dumps(d['objects']))
    for o in objs0:
        if o.get('id') == 'vruped':
            assert (o['x'], o['y']) == (42, 10)
            o['x'], o['y'] = 47, 10
    originais = jardins(objs0[:769], desfazer=True)
    assert jardins(originais) == objs0[:769]
    sala = d['salas']['mercearia']
    assert not validar_estrutura('mercearia',sala,sala['estrutura'])
    m = d['mundo']
    assert json.loads(json.dumps(compilar(d))) == m
    # A MM45 abre apenas dois acessos no mar da MM44. Conferir primeiro
    # os dados de 5b47f45 repondo a água em memória, depois a área nova.
    def sha(dados):
        return hashlib.sha256(json.dumps(dados,sort_keys=True,separators=(',',':')).encode()).hexdigest()
    # Em 9cc7cee o pomar ainda não tinha a bancada. Exigir o layout
    # completo daquela entrega, exceto o único objeto final, sem deslocamentos.
    # MM56: validar o formato novo e reconstituir uma cópia fiel da MM54
    # exclusivamente para as verificações históricas por hash.
    atual = d
    perfil = [(52,104,113),(53,102,115),(54,100,117),(55,99,118),
              (56,98,118),(57,97,119),(58,97,120),(59,95,120),
              (60,94,121),(61,96,121),(62,98,121),(63,97,120),
              (64,98,119),(65,100,117),(66,102,115),(67,105,114)]
    historico = json.loads(json.dumps(d))
    from enseada_fibras import montar, desfazer, DESTINOS as fibras
    from caminho_pescadores import montar as montar_pescadores
    del historico["salas"]["remendos"]
    desfazer(historico)
    # F-L20-1 (lote 20): a pedra decorativa vruped saiu de cima do telhado da mercearia (47,10 -> 42,10).
    # O hash historico abaixo continua o mesmo: desfazer exatamente esse unico deslocamento e conferir.
    for o in historico["objetos"] if "objetos" in historico else historico.get("objects", []):
        if o.get("id") == "vruped":
            assert (o["x"], o["y"]) == (42, 10), "vruped deve estar em 42,10 (F-L20-1)"
            o["x"], o["y"] = 47, 10
    base = json.loads(json.dumps(historico))
    assert len(base["mundo"]["destinos"])==34
    assert hashlib.sha256(json.dumps(base,ensure_ascii=False,separators=(",",":")).encode()).hexdigest()=="cd0740a01078f90c4e934c0aac98a51cc010e1e10687a72934d080261cd611e5"
    antes=set(alcance(base,{},False,True))
    depois=set(alcance(atual,{},False,True))
    # F-L20-1: alem das 252 celulas de fibras, so a celula 47,10 (antiga pedra) passa a ser alcancavel.
    # F-L20-1: a unica diferenca de alcance alem das 252 celulas de fibras e a troca 42,10 (pedra) <-> 47,10 (livre).
    assert antes - depois == {(42, 10)} and depois - antes - {(47, 10)} and len(depois - antes - {(47, 10)}) == 252 and (47, 10) in depois - antes
    assert {(47,10)} <= (depois-antes), "celula liberada pela pedra deve ser alcancavel"
    print("FIBRAS_CELULAS",len(antes),len(depois))
    assert all(tuple(c) in alcance(atual,{},False,True) for c in fibras.values())
    assert (85,42) not in alcance(atual,{},False,True,[(95,41),(95,42)])
    from cabo_flores import FAIXAS, ampliar
    assert len(historico["objects"]) == 961 + 34 + 6
    from tinturaria import FAIXAS as panos, ligar
    ligar(historico['rows'], desfazer=True)
    del historico["salas"]["tinturaria"]
    historico["objects"] = historico["objects"][:995]
    for y,x,faixa in panos:
        linha = historico["rows"][y]
        assert linha[x:x+len(faixa)] == faixa
        historico["rows"][y] = linha[:x]+"w"*len(faixa)+linha[x+len(faixa):]
    historico["mundo"] = json.loads(json.dumps(compilar(historico)))
    assert sha(historico) == "d5efd320db4b5437b4557ceb3cd87cb1198467e28c6b462b817c1ca2092abe10", "layout original da #28"
    historico["objects"] = historico["objects"][:961]
    for y,x,faixa in FAIXAS:
        linha = historico["rows"][y]
        assert linha[x:x+len(faixa)] == faixa
        historico["rows"][y] = linha[:x]+"w"*len(faixa)+linha[x+len(faixa):]
    historico["mundo"] = json.loads(json.dumps(compilar(historico)))
    assert sha(historico) == "de949ae3b2071f213e2b7fe8bca2e893f4bdd43d69e7be04c759baf0bb327573", "layout original da #26"
    legado = json.dumps([pavimentar(historico['rows'], desfazer=True)[:38], originais],sort_keys=True,separators=(',',':'))
    assert hashlib.sha256(legado.encode()).hexdigest() == "521bf6dac14ba14ecc6927a29106297e6b79d789051a8ada13da024283c663b0"
    copia = json.loads(json.dumps(historico))
    ampliar(copia)
    assert json.loads(json.dumps(copia))==base
    montar(copia)
    montar_pescadores(copia)
    assert sha(copia) == "1e3c371fd2ba6db139478a1e6e5d33d05e246f41017e5ae7af162f70c2c4e3ec", "Caminho dos Pescadores 88f246aa"
    montar_broa(copia)
    from rotas_natureza import montar as recompor
    recompor(copia)
    arquitetura_vila.montar(copia["salas"])
    rota_mudas.montar(copia)
    import vila21
    vila21.montar(copia)
    oito_ilha.montar(copia)
    # F-L20-1: unica mudanca posterior ao historico reconstituido: pedra vruped 47,10 -> 42,10.
    movidas = [o for o in copia["objects"] if o.get("id") == "vruped"]
    assert len(movidas) == 1 and (movidas[0]["x"], movidas[0]["y"]) == (47, 10)
    movidas[0]["x"], movidas[0]["y"] = 42, 10
    converter_telas(copia, para_legado=False)
    assert json.loads(json.dumps(copia)) == novo
    assert len(historico['objects']) == 961
    assert all(o['id'].startswith('pc_') for o in historico['objects'][943:])
    historico['objects'] = historico['objects'][:943]
    for y,x0,x1 in perfil:
        for x in range(x0,x1+1):
            assert historico['rows'][y][x] != 'w' and historico['mundo']['agua'][y][x] == '.'
        historico['rows'][y] = historico['rows'][y][:x0] + 'w'*(x1-x0+1) + historico['rows'][y][x1+1:]
        historico['mundo']['agua'][y] = historico['mundo']['agua'][y][:x0] + 'S'*(x1-x0+1) + historico['mundo']['agua'][y][x1+1:]
    for id in ('ponta','mirante','bosque_ponta'):
        historico['mundo']['destinos'].pop(id)
        historico['mundo']['regioes']['C']['destinos'].remove(id)
    d = historico
    m = d['mundo']
    assert len(d['objects']) == 943
    assert d['objects'][-1] == dict(id='triagem_pomar', tipo='triagem_pomar',
                                    x=25, y=4, bloqueia=[[0,0],[1,0]], gatilhos=[])
    mm48 = dict(d, objects=d['objects'][:-1], mundo=json.loads(json.dumps(m)))
    assert mm48['mundo']['destinos'].pop('secador') == [70,64]
    for regiao in mm48['mundo']['regioes'].values():
        if 'secador' in regiao['destinos']:
            regiao['destinos'].remove('secador')
    assert sha(mm48) == 'dd3d7693f42abe66454b1ceb94dff011a78dddac6709c457a979499fdaecb89e'
    linhas = d['rows'][:56]
    agua = m['agua'][:56]
    for x,y0 in [(24,54),(37,52)]:
        for y in range(y0,56):
            assert linhas[y][x] == 'p' and agua[y][x] == '.'
            linhas[y] = linhas[y][:x] + 'w' + linhas[y][x+1:]
            agua[y] = agua[y][:x] + 'S' + agua[y][x+1:]
    assert sha(linhas) == '3388d475c7127d730c1aa4e38b630405e3fab3762220e0ea83aa6ebe2df89881'
    assert sha(d['objects'][:868]) == 'c4491f05a73d4352ba43a21c546ae08aaf4700eb1a300a3db3573fc8d857046c'
    assert sha(agua) == '50d1d7756bebe57bcdfa9ffab96f30b3ff5af75c7ee58069e9b66b75a7bfd3bd'
    assert Counter(''.join(agua).replace('.','')) == dict(S=2159,R=85,L=43,N=37)
    # Primeira coluna de mar a leste do viveiro em cada linha de 655a92b.
    # Repor essa água só na cópia de teste. Qualquer invasão do terreno,
    # mudança de objeto ou deslocamento de destino anterior falha no hash.
    leste = [39,41,44,49,50,52,53,54,53,51,50,42,44,44,38,0]
    linhas46, agua46 = d['rows'][:], m['agua'][:]
    for y,x in enumerate(leste,56):
        linhas46[y] = linhas46[y][:x] + 'w'*(d['w']-x)
        agua46[y] = agua46[y][:x] + 'S'*(d['w']-x)
    assert sha(linhas46) == '4e2883b1b38b40628224077faff416f299403125dd64cbd20c7f2c15e8776c56'
    assert sha(agua46) == '6264011978a9d0cdb1b0e1484f85e4469cc0977e528c156ebd7a10d0f035c3a9'
    assert sha(d['objects'][:901]) == '5b55b585d45b4a346e66b9d3baf780f2a7fe9710eb4ce39061744d03d102e9de'
    assert Counter(''.join(agua46).replace('.','')) == dict(S=3843,R=85,L=43,N=37)
    # Comparar a Feira das Marés de 573f4c4 sem contar o novo ramal.
    linhas47, agua47 = d['rows'][:], m['agua'][:]
    for y,x in enumerate([39,77,77,80,82,83,84,83,80,78,78,79,79,71,70,0],56):
        linhas47[y] = linhas47[y][:x] + 'w'*(d['w']-x)
        agua47[y] = agua47[y][:x] + 'S'*(d['w']-x)
    assert sha(linhas47) == 'ce73fed5696533c0046d5f964fb118be3ed7f815516fe2e243c2c51237e16f56'
    assert sha(agua47) == '7f8d51d29427520272c02eedb5e5a0b45fa4c63bceb8eee45b514c826d8a1fd4'
    assert sha(d['objects'][:931]) == '8dc834f1e447e39840ef17f1543203fda63a689c9fbb0c84ccecf3fb4fd33fb7'
    assert Counter(''.join(agua47).replace('.','')) == dict(S=3612,R=85,L=43,N=37)
    assert Counter(''.join(m['agua']).replace('.','')) == dict(S=3495,R=85,L=43,N=37)
    assert len(m['destinos']) == 29 and m['destinos']['casa_redes'] == [88,63]
    anteriores = {k:v for k,v in m['destinos'].items() if k not in ('casa_redes','secador')}
    assert sha(anteriores) == 'eaec6e914849870388c1ca3b01c9eba6e795eae921358a0befa522dcbd76ba90'
    feira = {'baixio':[59,62], 'banca_mares':[66,65], 'mesa_mares':[74,61]}
    costa = {k:v for k,v in anteriores.items() if k not in feira}
    assert sha(costa) == '8c710c3428de59c29e1344dd68434df238df689e8dba1b519e9cc12223018014'
    assert len(anteriores) == 27 and all(anteriores[k] == v for k,v in feira.items())
    novos = {'travessia':[37,58], 'viveiro':[27,65], 'entregas':[33,65]}
    antigos = {k:v for k,v in costa.items() if k not in novos}
    assert len(antigos) == 21 and sha(antigos) == '8684edc75718c31b11e597f0620b02a823381b825dedb759c5e4f1f166750cdc'
    assert len(costa) == 24 and all(costa[k] == v for k,v in novos.items())
    # Reusar o mundo novo para conferir colisão, rotas e alcance da MM56.
    assert len(atual['mundo']['destinos']) == 34+len(fibras)
    d = novo
    m = d['mundo']
    assert len(m['destinos']) == 34+len(fibras)+len(SEDES)+len(MANGUE)+3+3+len(rota_mudas.PORTAS) and m['destinos']['cabo']==[120,48]
    assert all(nome in m['destinos'] for nome in ('ponta','mirante','bosque_ponta'))
    projetos = json.loads((MAPA.parent/'projetos_propriedade.json').read_text())['projetos']
    n = 0
    for obras,irrigacao,recursos in product(configuracoes(projetos),[False,True],[False,True]):
        dist = alcance(d,obras,irrigacao,recursos)
        assert {(25,5), (26,5), (74,17), (45,18), (43,45), (70,64), (71,64)} <= dist.keys()
        assert not {(25,4), (26,4)} & dist.keys()
        for nome,c in m['destinos'].items():
            assert tuple(c) in dist, (nome,obras,irrigacao,recursos)
        for o in d['objects'][769:]:
            if o['tipo'] in ('pomar','galhada') or o['gatilhos']:
                assert any((o['x']+dx,o['y']+dy) in dist for dx,dy in DIRECOES), o['id']
        for corpo in m['corpos']:
            assert any((x+dx,y+dy) in dist for y,r in enumerate(m['agua']) for x,t in enumerate(r)
                       if t == corpo for dx,dy in DIRECOES), corpo
        n += 1
    for acesso in [(24,38),(39,38)]:
        assert (44,45) in alcance(d,{},False,True,[acesso])
    for ponte in [(24,54),(37,52)]:
        rota = alcance(d,{},False,True,[ponte])
        assert all(tuple(c) in rota for c in novos.values()), ('travessia alternativa', ponte)
    # Chegar por uma passagem com a outra interditada. A interdição
    # dupla deve isolar só a feira, comprovando que a prova usa os acessos.
    cortes = [(55,62),(54,66)]
    for corte in cortes:
        rota = alcance(d,{},False,True,[corte])
        assert all(tuple(c) in rota for c in feira.values()), ('acesso à feira', corte)
    separada = alcance(d,{},False,True,cortes)
    assert not any(tuple(c) in separada for c in feira.values())
    assert all(tuple(c) in separada for c in costa.values())
    for corte in [(83,62),(83,63)]:
        # As duas entradas indicadas pelo mapa devem ser independentes.
        assert (88,63) in alcance(d,{},False,True,[corte]), ('acesso à casa',corte)
    for ponte in [(77,19),(99,11)]:
        assert (116,23) in alcance(d,{},False,True,[ponte])
    print('MUNDO_MM24_OK', n, 'estados', len(m['destinos']), 'destinos', len(m['corpos']), 'corpos')


def planta(d,arquivo):
    # Diagrama da malha, sem sprites de jogo. Uma unidade corresponde a um tile.
    m = d['mundo']
    cores = dict(F='#c8d69f',P='#d1bd88',V='#efd8ac',N='#99c1ae',M='#87ae78',R='#649984',A='#c6ad89',C='#f2dfae',D='#bad594',B='#dec191')
    svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1340 906">',
           '<rect width="100%" height="100%" fill="#192e33"/>',
           '<g fill="#fff6e3" font-family="sans-serif" font-size="15">',
           '<text x="30" y="32" font-size="20">Ilha Viva   /   Planta de circulação     ·     Norte ↑     ·     128 × 72</text>',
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
        svg.append(f'<text x="{30+183*((i-1)%7)}" y="{800+25*((i-1)//7)}">{i}  {nome.capitalize()}</text>')
    svg.append('<text x="30" y="895" font-size="13">Traços claros indicam caminhos. Pegadas escuras indicam obstáculos iniciais. A água está em azul.</text></g></svg>')
    Path(arquivo).write_text('\n'.join(svg))


if __name__ == '__main__':
    mapa = json.loads(MAPA.read_text())
    conferir(mapa)
    if len(sys.argv) == 2:
        planta(mapa,sys.argv[1])
