#!/usr/bin/env python3
"""Linha de base dos criterios de interior derivados das referencias Stardew (M18).
Mede por sala: piso (px2), cobertura de mobilia, piso alcancavel pelo heroi (r=2.5) a partir da porta,
fracao da mobilia encostada nas paredes de fundo, tipos distintos. Uso: qa_interior_criterios.py [--json out]"""
import json,sys,collections
from shapely.geometry import Polygon,Point,box
from shapely.ops import unary_union
L=json.load(open('godot/data/interior_layout.json'))['rooms']
R=2.5; STEP=2.0
CENTRO={'mesa','cadeira','balcao','maca','banco','carroca','tapete'}  # pecas que no SDV ficam no centro: mesa+cadeira, balcao, maca, banco de espera, carroca
def analisa(rid,r):
    fl=Polygon(r['floor']); its=[i for i in r['items'] if i.get('polygon')]
    polys=[Polygon(i['polygon']) for i in its]
    ocup=unary_union(polys).intersection(fl) if polys else Polygon()
    inflado=unary_union([p.buffer(R) for p in polys]) if polys else Polygon()
    walk=fl.buffer(-R).difference(inflado)
    da,db=r['door']['a'],r['door']['b']; mid=((da[0]+db[0])/2,(da[1]+db[1])/2-4)
    # BFS em grade
    minx,miny,maxx,maxy=fl.bounds
    nx=int((maxx-minx)/STEP)+1; ny=int((maxy-miny)/STEP)+1
    ok=lambda x,y: walk.contains(Point(minx+x*STEP,miny+y*STEP))
    sx=int((mid[0]-minx)/STEP); sy=int((mid[1]-miny)/STEP)
    total=sum(1 for x in range(nx) for y in range(ny) if ok(x,y))
    seen=set(); q=collections.deque(); 
    # semente: ponto livre mais proximo da porta
    best=None
    for x in range(max(0,sx-6),min(nx,sx+7)):
        for y in range(max(0,sy-6),min(ny,sy+7)):
            if ok(x,y):
                d=(x-sx)**2+(y-sy)**2
                if best is None or d<best[0]: best=(d,x,y)
    reach=0
    if best:
        q.append((best[1],best[2])); seen.add((best[1],best[2]))
        while q:
            x,y=q.popleft(); reach+=1
            for dx,dy in((1,0),(-1,0),(0,1),(0,-1)):
                n=(x+dx,y+dy)
                if n not in seen and 0<=n[0]<nx and 0<=n[1]<ny and ok(*n):
                    seen.add(n); q.append(n)
    # paredes = todas as arestas do piso
    from shapely.geometry import LineString
    pts=list(fl.exterior.coords)[:-1]
    if not fl.exterior.is_ccw: pts=pts[::-1]
    paredes=[]
    for i in range(len(pts)):
        a,b=pts[i],pts[(i+1)%len(pts)]; dx,dy=b[0]-a[0],b[1]-a[1]; n=(dy,-dx); l=(n[0]**2+n[1]**2)**.5
        paredes.append((a,b))   # todas as arestas: a parede da frente e cortada pela camera e a mobilia ali fica visivel; o corredor da porta e testado a parte
    # ancorada = a <=8 px de parede OU a <=8 px de peca ja ancorada (fileira continua: fogao-bancada-pia, cama-mesa de cabeceira, baia-baia)
    cand=[(it,p) for it,p in zip(its,polys) if it['tipo'] not in CENTRO]
    anc={id(it) for it,p in cand if min(LineString(e).distance(p) for e in paredes)<=8}
    mudou=True
    while mudou:
        mudou=False
        for it,p in cand:
            if id(it) in anc: continue
            if any(p.distance(q)<=8 for jt,q in cand if id(jt) in anc):
                anc.add(id(it)); mudou=True
    tot=len(cand); encostada=sum(1 for it,p in cand if id(it) in anc)
    soltas=[f"{it['id']}({min(LineString(e).distance(p) for e in paredes):.0f}px)" for it,p in cand if id(it) not in anc]
    cad=[(i,p) for i,p in zip(its,polys) if i['tipo']=='cadeira']; mesas=[p for i,p in zip(its,polys) if i['tipo']=='mesa']
    cad_sem_mesa=[i['id'] for i,p in cad if not mesas or min(p.distance(m) for m in mesas)>14]
    return dict(sala=rid,prof_px=round(fl.bounds[3]-fl.bounds[1]),piso_px2=round(fl.area),itens=len(its),tipos=len({i['tipo'] for i in its}),
        cobertura=round(ocup.area/fl.area,3),alcancavel=round(reach/total,3) if total else 0,
        encostada=round(encostada/tot,2) if tot else 1.0,soltas=','.join(soltas) or '-',cadeira_sem_mesa=','.join(cad_sem_mesa) or '-')
LIM=dict(alcancavel=0.90,encostada=0.90,cob_min=0.15,cob_max=0.40,tipos_min=6,piso_grande=8000,prof_min_px=90)  # 90 px = 2,5 alturas de heroi (36 px); casa inicial do SDV ~2,5
def falhas(r):
    f=[]
    if r['alcancavel']<LIM['alcancavel']: f.append(f"alcancavel {r['alcancavel']}")
    if r['encostada']<LIM['encostada']: f.append(f"encostada {r['encostada']} soltas {r['soltas']}")
    if not LIM['cob_min']<=r['cobertura']<=LIM['cob_max']: f.append(f"cobertura {r['cobertura']}")
    if r['cadeira_sem_mesa']!='-': f.append('cadeira sem mesa '+r['cadeira_sem_mesa'])
    if r['piso_px2']>=LIM['piso_grande'] and r['prof_px']<LIM['prof_min_px']: f.append(f"profundidade {r['prof_px']}px")
    if r['piso_px2']>=LIM['piso_grande'] and r['tipos']<LIM['tipos_min']: f.append(f"tipos {r['tipos']}")
    return f
def selftest():
    base=dict(floor=[[0,60],[130,60],[130,0],[0,0]],door=dict(a=[50,60],b=[80,60]),items=[])
    def it(i,t,x0,y0,x1,y1): return dict(id=i,tipo=t,polygon=[[x0,y0],[x1,y0],[x1,y1],[x0,y1]])
    ok=dict(base,items=[it('cama','cama',2,2,30,22),it('armario','armario',100,2,128,20),it('mesa','mesa',55,25,85,40),it('cad','cadeira',60,41,70,50)])
    meio=dict(base,items=[it('cama','cama',50,20,80,40),it('armario','armario',100,2,128,20)])
    cheio=dict(base,items=[it('a','armario',0,0,130,25),it('b','armario',0,26,130,50)])
    bloq=dict(base,items=[it('a','armario',0,30,130,60)])
    cadsm=dict(base,items=[it('cama','cama',2,2,30,22),it('cad','cadeira',90,40,100,50),it('mesa','mesa',20,40,40,55)])
    raso=dict(base,floor=[[0,60],[200,60],[200,0],[0,0]],items=[it('cama','cama',2,2,60,30),it('armario','armario',140,2,198,30),it('mesa','mesa',90,20,130,40),it('cad','cadeira',95,41,105,50)])
    assert any('profundidade' in x for x in falhas(analisa('raso',raso))),falhas(analisa('raso',raso))
    assert not falhas(analisa('ok',ok)),falhas(analisa('ok',ok))
    for nome,fx,chave in (('cama no meio',meio,'encostada'),('sala entulhada',cheio,'cobertura'),('porta bloqueada',bloq,'alcancavel'),('cadeira sem mesa',cadsm,'cadeira')):
        f=falhas(analisa(nome,fx)); assert any(chave in x for x in f),(nome,f)
    print('M18_INTERIOR_CRITERIOS_SELFTEST_OK (1 positivo + 5 negativos)')
if '--selftest' in sys.argv: selftest(); sys.exit(0)
rows=[analisa(k,v) for k,v in L.items()]
print("sala|prof_px|piso_px2|itens|tipos|cobertura|alcancavel|encostada|soltas|cadeira_sem_mesa")
for r in rows: print("|".join(str(r[k]) for k in ("sala","prof_px","piso_px2","itens","tipos","cobertura","alcancavel","encostada","soltas","cadeira_sem_mesa")))
if '--check' in sys.argv:
    ruins={r['sala']:falhas(r) for r in rows if falhas(r)}
    if ruins: print('FALHA',ruins); sys.exit(1)
    print('M18_INTERIOR_CRITERIOS_OK',len(rows),'salas')
if '--json' in sys.argv: json.dump(rows,open(sys.argv[sys.argv.index('--json')+1],'w'),indent=1,ensure_ascii=False)
