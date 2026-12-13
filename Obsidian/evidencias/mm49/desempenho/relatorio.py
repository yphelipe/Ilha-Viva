import json, statistics as st, pathlib as pl
from math import ceil
def dados(v,r):
 p=pl.Path(f'mm{v}_r{r}.log'); linhas=p.read_text().splitlines()
 assert 'MEDICAO_OK' in linhas and not any('ERROR' in f for f in linhas),p
 rows=[json.loads(s[5:]) for s in linhas if s.startswith("PERF ")]
 assert len(rows)==3 and all(k["antes"]["nos"]==k["depois"]["nos"] for k in rows)
 return {k["zona"]:k for k in rows}
def msec(t): return f"{t/1000:.3f}"
def par(a,b):return f"{a}→{b}"
def pct(a,b):return f"{(b/a-1)*100:+.1f}%"
def p95(xs):return sorted(xs)[ceil(len(xs)*.95)-1]
rows={}
for v in (48,49):
 lotes=[dados(v,r) for r in range(1,5)]
 gl=dados(v,"gl")
 for zone in gl:
  x=[r[zone] for r in lotes]
  assert all(len(k["us"])==720 and k["aquecimento"]==180 and k["passos"]==720 for k in x)
  assert len(gl[zone]["draw"])==12 and all(n>0 for n in gl[zone]["draw"])
  us=sum((k['us'] for k in x),[])
  mediana=st.median(us)
  rec=gl[zone]["depois"]
  rows[(v,zone)]={"median":st.median(us),"p95":p95(us),"count":len(us),"mad":st.median([abs(n-mediana) for n in us]),"medianas_por_execucao":[st.median(k["us"]) for k in x],"nos":rec["nos"],"recursos":rec["recursos"],"memoria_estatica":rec["memoria_estatica"],"chamadas":int(st.median(gl[zone]["draw"]))}
print('Perfis medidos em Godot 4.6.3 desktop, 1170 × 540, dia 31 ensolarado às 10 h no início, obra pedida e dois ovos no ninho.')
print('4 processos por revisão em ordem ABBA ABBA. 180 atualizações de aquecimento e 720 medidas em movimento por área em cada processo, passo de 1/60 s.')
print('Tempo de relógio de Main._process, com simulação, HUD, áudio Dummy e atualização da vista em modo headless. Sem rasterização. Contadores em execução separada OpenGL Mesa llvmpipe, câmera parada após 10 quadros, mediana de 12 quadros por área.')
print('Comparação MM48→MM49. Tempos em ms. Cada célula usa 2.880 atualizações. Centros (18,10), (25,5), (53,19).')
for z in gl:
 a,b=rows[(48,z)],rows[(49,z)]
 print(z,*(f"{k} {par(msec(a[k]),msec(b[k]))} ({pct(a[k],b[k])})" for k in ("median","p95")),"desenhos",par(a["chamadas"],b["chamadas"]),"nós",par(a["nos"],b["nos"]),"recursos",par(a["recursos"],b["recursos"]),"memória estática em bytes",par(a["memoria_estatica"],b["memoria_estatica"]))
 print('  Medianas de cada execução em µs',a["medianas_por_execucao"],b["medianas_por_execucao"])
print('Máquina compartilhada e cache influenciam a cauda da distribuição. Não mede FPS, GPU de aparelho ou desempenho Android.')
pl.Path('resumo.json').write_text(json.dumps({f"mm{v}_{z}":r for (v,z),r in rows.items()},indent=2,ensure_ascii=False)+"\n")
