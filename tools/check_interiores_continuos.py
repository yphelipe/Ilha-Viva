"""MM15 | Barreira offline de ativacao. Sem rede, arte provisoria ou creditos.
O gate valida contratos de dados e procedencia, nao aprova a qualidade visual.
"""
import copy
import json
from pathlib import Path
from collections import deque
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
T = 16

def par(a):
    return isinstance(a, list) and len(a) == 2 and all(type(n) is int for n in a)

def auditar(sala, ativos, medir):
    erros = []
    def erro(m): erros.append(m)
    w, h = sala["w"], sala["h"]
    area = (w*T, h*T)
    ocupadas = { (o["x"]+dx, o["y"]+dy) for o in sala["objetos"] for dx,dy in o["bloqueia"] }
    saidas = {tuple(c) for c in sala["saida"]}
    def livre(c):
        x,y=c
        return 0 <= x < w and 0 <= y < h and sala["rows"][y][x] == "f" and c not in ocupadas
    def seguro(xy):
        if not par(xy): return False
        c=tuple(xy)
        if c in saidas or not livre(c): return False
        fila=deque([c]); vistos={c}
        while fila:
            x,y=fila.popleft()
            if (x,y) in saidas: return True
            for v in [(x+1,y),(x-1,y),(x,y+1),(x,y-1)]:
                if livre(v) and v not in vistos:
                    vistos.add(v); fila.append(v)
        return False
    rev=sala.get("revisao_planta")
    if type(rev) is not int or rev < 1: erro("revisao_planta ausente/invalida")
    migs=sala.get("migracoes_planta",{})
    if isinstance(rev,int) and rev>=1:
        for r in range(rev):
            mig=migs.get(str(r))
            if not isinstance(mig,dict): erro(f"migracao ausente da revisao {r}"); continue
            if not seguro(mig.get("fallback")): erro(f"fallback de migracao inseguro (rev {r})")
            for z in mig.get("zonas",[]):
                rc=z.get("rect")
                if not isinstance(rc,list) or len(rc)!=4 or not all(type(n) is int for n in rc) or rc[0]>rc[2] or rc[1]>rc[3] or not seguro(z.get("destino")):
                    erro(f"zona de migracao invalida (rev {r})")
        for k in migs:
            if not k.isdigit() or int(k)>=rev: erro(f"migracao de revisao futura/invalida: {k}")
    if not sala.get("continua"):
        for k in ("spawn",):
            if not seguro(sala.get(k)): erro(f"{k} inseguro")
        res=sala.get("residente")
        if res:
            for c in res.get("lugares",[]):
                if not seguro(c): erro("lugar de residente inseguro")
        if len(sala["rows"])!=h or any(len(r)!=w for r in sala["rows"]): erro("rows incompativeis com w/h")
        for c in saidas:
            if not (0<=c[0]<w and 0<=c[1]<h and sala["rows"][c[1]][c[0]]=="f"): erro("saida fora do piso")
    def arte(id, tamanho):
        a=ativos.get(id) if isinstance(id,str) else None
        if not a or a.get("file") != f"godot/art/{id}.png" or not a.get("pixellab_job") or not a.get("ledger_id") or a.get("status") not in ("candidato","aprovado_em_cena","em_revisao_diretriz"):
            erro(f"arte sem procedencia ativa: {id}")
            return
        if medir(id) != tuple(tamanho): erro(f"dimensao nativa incorreta: {id}")
    if not sala.get("continua"):
        # Sala separada revisionada: uma arte unica 1:1 com a planta (16 px/celula), com procedencia ativa.
        a=sala.get("arte")
        ap=ativos.get(a) if isinstance(a,str) else None
        if not ap or not ap.get("pixellab_job") or not ap.get("ledger_id") or ap.get("status") not in ("candidato","aprovado_em_cena","em_revisao_diretriz"):
            erro(f"arte sem procedencia ativa: {a}")
        elif sala.get("alas"):
            # As imagens recortadas mantêm sua dimensão nativa. A planta é maior
            # que a peça fonte. Conferir também a extensão e cada célula composta.
            # Fontes dos recortes técnicos do salão e do vão da oficina.
            fontes={"sprites/interior_mercearia_f1":(256,192),"sprites/interior_oficina_f1":(240,159),
                    "sprites/interior_teo_f1":(176,144),"sprites/abrigo_pescadores":(240,160),
                    "sprites/ventilado_enseada_fibras":(240,160)}
            piso={(x,y) for x0,y0,x1,y1 in sala["alas"].values()
                  for y in range(y0,y1+1) for x in range(x0,x1+1)}
            piso.update(tuple(c) for porta in sala["estrutura"]["portas_internas"] for c in porta["cells"])
            piso.update(saidas)
            real={(x,y) for y,row in enumerate(sala["rows"]) for x,v in enumerate(row) if v=="f"}
            if (medir(a)!=fontes.get(a) or piso!=real or max(x for x,y in piso)+2!=w
                    or max(y for x,y in piso)+1+(max(y for x,y in piso)>max(y for x,y in saidas))!=h):
                erro(f"dimensao nativa incorreta: {a}")
        elif medir(a) != area: erro(f"dimensao nativa incorreta: {a}")
        return erros
    spec=sala.get("arte_continua",{})
    arte(spec.get("piso"),area)
    moveis={o["id"]:o for o in sala["objetos"]}
    ids=set(); vistos=set(); paredes=0
    for p in spec.get("pecas",[]):
        id=p.get("id"); papel=p.get("papel")
        if not isinstance(id,str) or not id or id in ids or papel not in ("movel","parede"):
            erro("peca com id/papel invalido ou duplicado"); continue
        ids.add(id)
        if not all(par(p.get(k)) for k in ("base","offset","tamanho")):
            erro(f"coordenadas invalidas: {id}"); continue
        x,y=p["base"]; dx,dy=p["offset"]; sw,sh=p["tamanho"]
        if not (0<=x<area[0] and 0<=y<=area[1] and sw>0 and sh>0 and 0<=x+dx<=area[0]-sw and -48<=y+dy<=area[1]-sh):
            erro(f"peca fora do envelope: {id}")
        if papel=="movel":
            if id not in moveis: erro(f"movel sem pegada: {id}")
            else:
                o=moveis[id]
                peg=[(o["x"]+a,o["y"]+b) for a,b in o["bloqueia"]]
                esperado=((min(a for a,b in peg)+max(a for a,b in peg)+1)*T//2,(max(b for a,b in peg)+1)*T)
                if (x,y)!=esperado: erro(f"base nao coincide com pegada: {id}")
                vistos.add(id)
        else: paredes+=1
        arte(p.get("arte"),(sw,sh))
    if vistos != set(moveis): erro("moveis obrigatorios ausentes")
    if paredes < 2: erro("paredes insuficientes")
    return erros

def main():
    mapa=json.loads((ROOT/"godot/data/farm_layout.json").read_text())
    ativos=json.loads((ROOT/"godot/art/MANIFEST.json").read_text())["assets"]
    def medir(id):
        p=ROOT/"godot/art"/(id+".png")
        if not p.is_file(): return None
        with Image.open(p) as im: return im.size
    salas={"casa":mapa["interior"],**mapa.get("salas",{})}
    ativos_count=0
    erros=[]
    for id,sd in salas.items():
        if sd.get("continua"):
            ativos_count+=1
            erros += [f"{id}: {e}" for e in auditar(sd,ativos,medir)]
        elif sd.get("revisao_planta",0)>0:
            ativos_count+=1
            erros += [f"{id}: {e}" for e in auditar(sd,ativos,medir)]
    # Controle positivo/negativo exclusivamente em memoria, sem criar PNG.
    piloto=json.loads((ROOT/"godot/data/pilotos/teo_continuo.json").read_text())["room"]
    assert auditar(piloto,{},lambda _:None), "piloto incompleto nao pode entrar"
    p=copy.deepcopy(piloto)
    p["arte_continua"]={"piso":"fixture/piso","pecas":[]}
    dimensoes={"fixture/piso":(112,112)}
    def adicionar(id,papel,base,offset,tamanho):
        nome="fixture/"+id
        dimensoes[nome]=tuple(tamanho)
        p["arte_continua"]["pecas"].append({"id":id,"papel":papel,"arte":nome,"base":base,"offset":offset,"tamanho":tamanho})
    adicionar("fogao","movel",[32,32],[-16,-16],[32,16])
    adicionar("cesto","movel",[72,32],[-8,-16],[16,16])
    adicionar("cama","movel",[88,64],[-8,-48],[16,48])
    adicionar("mesa","movel",[32,80],[-16,-32],[32,32])
    adicionar("norte","parede",[56,16],[-56,-16],[112,16])
    adicionar("frente_esq","parede",[16,112],[-16,-16],[32,16])
    fake={id:{"file":f"godot/art/{id}.png","status":"candidato","pixellab_job":"fixture","ledger_id":"fixture"} for id in dimensoes}
    assert not auditar(p,fake,dimensoes.get), auditar(p,fake,dimensoes.get)
    q=copy.deepcopy(p); q["arte_continua"]["pecas"][0]["base"][0]+=1
    assert any("base nao coincide" in e for e in auditar(q,fake,dimensoes.get))
    q=copy.deepcopy(p); q["migracoes_planta"]["0"]["fallback"]=[0,0]
    assert any("fallback" in e for e in auditar(q,fake,dimensoes.get))
    q=copy.deepcopy(fake); del q["fixture/mesa"]
    assert any("procedencia" in e for e in auditar(p,q,dimensoes.get))
    # MM16-A: controles da sala separada revisionada (publicada) em memoria.
    sep=salas.get("teo")
    if sep and not sep.get("continua"):
        assert not auditar(sep,ativos,medir), auditar(sep,ativos,medir)
        q=copy.deepcopy(sep); del q["migracoes_planta"]["1"]
        assert any("migracao ausente da revisao 1" in e for e in auditar(q,ativos,medir))
        q=copy.deepcopy(sep); q["migracoes_planta"][str(sep["revisao_planta"])]=q["migracoes_planta"]["1"]
        assert any("futura" in e for e in auditar(q,ativos,medir))
        q=copy.deepcopy(sep); q["migracoes_planta"]["1"]["fallback"]=[0,0]
        assert any("fallback" in e for e in auditar(q,ativos,medir))
        q=copy.deepcopy(sep); q["w"]=12; q["rows"]=[r+"#" for r in q["rows"]]
        assert any("dimensao nativa" in e for e in auditar(q,ativos,medir))
        q=copy.deepcopy(sep); q["arte"]="sprites/inexistente"
        assert any("procedencia" in e for e in auditar(q,ativos,medir))
        q=copy.deepcopy(sep); q["spawn"]=[3,3]
        assert any("spawn" in e for e in auditar(q,ativos,medir))
    if erros: raise SystemExit("\n".join(erros))
    print(f"INTERIORES_ATIVACAO_OK: {ativos_count} salas ativas; continuo: fixture positiva e 4 recusas; separada: positiva e 6 recusas")

if __name__=="__main__":
    main()
