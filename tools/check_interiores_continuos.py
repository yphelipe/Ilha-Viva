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
    mig=sala.get("migracoes_planta",{}).get("0",{})
    if not seguro(mig.get("fallback")): erro("fallback de migracao inseguro")
    for z in mig.get("zonas",[]):
        r=z.get("rect")
        if not isinstance(r,list) or len(r)!=4 or not all(type(n) is int for n in r) or r[0]>r[2] or r[1]>r[3] or not seguro(z.get("destino")):
            erro("zona de migracao invalida")
    def arte(id, tamanho):
        a=ativos.get(id) if isinstance(id,str) else None
        if not a or a.get("file") != f"godot/art/{id}.png" or not a.get("pixellab_job") or not a.get("ledger_id") or a.get("status") not in ("candidato","aprovado_em_cena","em_revisao_diretriz"):
            erro(f"arte sem procedencia ativa: {id}")
            return
        if medir(id) != tuple(tamanho): erro(f"dimensao nativa incorreta: {id}")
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
            erros.append(f"{id}: revisao de planta ativa sem modo continuo")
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
    if erros: raise SystemExit("\n".join(erros))
    print(f"INTERIORES_ATIVACAO_OK: {ativos_count} salas ativas; fixture positiva e 4 recusas verificadas")

if __name__=="__main__":
    main()
