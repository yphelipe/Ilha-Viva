extends SceneTree
## M17-B reimplantação da propriedade: migração de save aditiva e idempotente (galinheiro afastado do vão casa/celeiro), geometria sem encosto, caminhos e grafo coerentes.
const Reimp=preload("res://scripts/sim/reimplantacao.gd")
const S=preload("res://scripts/tests/scenarios.gd")
const Moradores=preload("res://scripts/sim/moradores.gd")
var failures: Array=[]
func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func _poly_overlap(a: Array,b: Array) -> float:
	var r=Geometry2D.intersect_polygons(PackedVector2Array(a),PackedVector2Array(b))
	var t: float=0.0
	for p in r:
		var s: float=0.0
		for i in range(p.size()):
			s+=p[i].x*p[(i+1)%p.size()].y-p[(i+1)%p.size()].x*p[i].y
		t+=absf(s)*0.5
	return t

func _init() -> void:
	# 1) geometria: galinheiro sem nenhum encosto com casa, celeiro e depósito (antes: 160 px2 tolerados com a casa)
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://data/field.json"))
	var polys: Dictionary={}
	for b in data.buildings:
		var pts: Array=[]
		for c in b.corners:
			pts.append(Vector2(float(c[0]),float(c[1])))
		polys[b.id]=pts
	for other in ["casa","celeiro","deposito"]:
		if polys.has(other):
			check(_poly_overlap(polys.galinheiro,polys[other])==0.0,"galinheiro não toca %s" % other)
	for other in ["casa","celeiro","galinheiro"]:
		check(_poly_overlap(polys.deposito,polys[other])==0.0,"depósito não toca %s" % other)
	# M18: a arte do celeiro (retângulo 236x220) não cobre mais o depósito; pegada do depósito fora do retângulo da arte do celeiro e da casa
	var arte_celeiro: Rect2=Rect2(952.5,147.0,236.0,220.0)
	var arte_casa: Rect2=Rect2(693.0,171.0,212.0,204.0)
	for p in polys.deposito:
		check(not arte_celeiro.has_point(p) and not arte_casa.has_point(p),"pegada do depósito fora da arte de celeiro/casa (%s)" % str(p))
	check(data.has("reimplantacao_m18") and float(data.reimplantacao_m18.delta[0])==Reimp.DELTA_DEP.x and float(data.reimplantacao_m18.delta[1])==Reimp.DELTA_DEP.y,"depósito reimplantado com o mesmo delta da migração M18")
	check(data.has("reimplantacao_m17") and float(data.reimplantacao_m17.delta[0])==Reimp.DELTA.x and float(data.reimplantacao_m17.delta[1])==Reimp.DELTA.y,"dados reimplantados com o mesmo delta da migração")
	var minx: float=1e9
	for p in polys.galinheiro:
		minx=minf(minx,p.x)
	var maxx_c: float=-1e9
	for p in polys.celeiro:
		maxx_c=maxf(maxx_c,p.x)
	check(minx-maxx_c>=20.0,"folga de pelo menos 20 px entre celeiro e galinheiro (%.0f)" % (minx-maxx_c))
	# 2) migração de save: antigo -> novo, preserva tudo o mais
	var w=S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})
	var st: Dictionary=w.state
	st.farm.campaign.erase("layout_v")       # save antigo
	st.farm.campaign.coop={"x":915.0,"y":315.0}
	var hens: int=0
	var hen_ids: Array=[]
	for a in st.fauna.animals:
		hens+=1
	var cnt_before: int=st.fauna.animals.size()
	var a0=st.fauna.animals[0]
	a0.x=905.0
	a0.y=300.0                          # indivíduo dentro da pegada antiga
	a0.home=[905.0,300.0]
	var far=st.fauna.animals[1]
	var fx: float=float(far.x)
	var fy: float=float(far.y)
	if Rect2(860,262,115,70).has_point(Vector2(fx,fy)):
		far.x=500.0
		fx=500.0
	var money0: float=float(st.farm.campaign.get("money",-1))
	check(Reimp.migrate(st)==true,"migração aplicada ao save antigo")
	check(absf(float(st.farm.campaign.coop.x)-1245.0)<0.01 and absf(float(st.farm.campaign.coop.y)-325.0)<0.01,"coordenada do galinheiro migrada (%s)" % str(st.farm.campaign.coop))
	check(absf(float(a0.x)-1235.0)<0.01 and absf(float(a0.y)-310.0)<0.01,"animal da pegada antiga reposto dentro do novo quintal")
	check(float(far.x)==fx and float(far.y)==fy,"animal fora da pegada não é tocado")
	check(st.fauna.animals.size()==cnt_before,"nenhum animal criado ou perdido")
	check(float(st.farm.campaign.get("money",-1))==money0,"dinheiro e inventário preservados")
	check(int(st.farm.campaign.layout_v)==Reimp.LAYOUT_V and st.farm.campaign.layout_backup.coop_antes.x==915.0 and st.farm.campaign.layout_backup.movidos.has(int(a0.id)),"registro de backup guarda o estado anterior")
	# 3) idempotência
	var snap: String=JSON.stringify(st.farm.campaign.coop)+JSON.stringify([a0.x,a0.y])
	check(Reimp.migrate(st)==false,"segunda migração não faz nada")
	check(JSON.stringify(st.farm.campaign.coop)+JSON.stringify([a0.x,a0.y])==snap,"migração idempotente")
	# 4) campanha nova já nasce migrada (não desloca de novo) e o save redondo preserva a versão
	var w2=S.make({"profile":"campaign"})
	check(int(w2.state.farm.campaign.layout_v)==Reimp.LAYOUT_V and absf(float(w2.state.farm.campaign.coop.x)-1245.0)<0.01,"campanha nova nasce no layout novo")
	var Save=preload("res://scripts/sim/save_store.gd")
	var dec=Save.decode(Save.encode(st))
	check(dec.has("state") and int(dec.state.farm.campaign.layout_v)==Reimp.LAYOUT_V and absf(float(dec.state.farm.campaign.coop.x)-1245.0)<0.01,"save/load preserva a posição migrada")
	# 5) grafo dos moradores: nó do galinheiro no novo quintal, conectado, depósito alcançável
	var no=Moradores.node_pos("galinheiro")
	check(no.distance_to(Vector2(1226,334))<2.0,"nó do galinheiro no novo acesso")
	var reach: Dictionary={"galinheiro":true}
	var open: Array=["galinheiro"]
	while not open.is_empty():
		var cur: String=open.pop_back()
		for nb in Moradores._neighbors(cur):
			if not reach.has(nb):
				reach[nb]=true
				open.append(nb)
	check(reach.has("deposito") and reach.has("casa_porta") and reach.has("venda"),"do galinheiro chega-se ao depósito, à casa e ao povoado pelo grafo")
	# M18: migração v2 -> v3 (depósito): animal na pegada antiga é levado ao quintal novo; animal fora dela não é tocado; idempotente
	var st3: Dictionary={"farm":{"campaign":{"layout_v":2,"coop":{"x":1245.0,"y":325.0}}},"fauna":{"animals":[{"id":1,"x":985.0,"y":225.0,"home":[985.0,225.0]},{"id":2,"x":700.0,"y":500.0,"home":[700.0,500.0]}]}}
	check(Reimp.migrate(st3),"migração v2->v3 aplicada")
	check(absf(float(st3.fauna.animals[0].x)-(985.0+Reimp.DELTA_DEP.x))<0.01 and float(st3.fauna.animals[1].x)==700.0,"só o animal da pegada antiga do depósito foi movido")
	check(int(st3.farm.campaign.layout_v)==Reimp.LAYOUT_V and st3.farm.campaign.layout_backup.dep_movidos==[1],"layout_v=3 e registro dos movidos")
	check(not Reimp.migrate(st3),"migração idempotente")
	print("M17_REIMPLANTACAO ",JSON.stringify({"falhas":failures.size()}))
	if failures.is_empty():
		print("M17_REIMPLANTACAO_OK")
	quit(0 if failures.is_empty() else 1)
