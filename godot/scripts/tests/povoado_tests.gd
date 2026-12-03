extends SceneTree
## M16: povoado (região 2) — alcance pelo grafo, moradores no povoado, migração de saves antigos (grafo v1 → v2) preservando economia/inventário/memória.
const Mor=preload("res://scripts/sim/moradores.gd")
const Layout=preload("res://scripts/sim/layout_m15.gd")
var failures: Array=[]

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func route_len(a: String,b: String) -> float:
	var r: Array=Mor.route(a,b)
	var t: float=0.0
	for i in range(r.size()-1):
		t+=Mor.node_pos(str(r[i])).distance_to(Mor.node_pos(str(r[i+1])))
	return t if r.size()>1 or a==b else -1.0

func _init() -> void:
	var pv: Dictionary=Layout.povoado()
	check(not pv.is_empty() and int(pv.tamanho_mundo[0])==3072,"planta do povoado carregada, mundo 3072 px")
	# todas as portas dos lotes e o poço/lagoa são alcançáveis pelo grafo a partir da casa do jogador
	for dest in ["venda","v_clara","v_tobias","v_mercado","v_poco","v_lagoa","v_serra_norte","r3_sede_pasto","r3_pedregal","r3_vau","r4_cabana","r4_mirante","r4_ribeirao_vau"]:
		check(route_len("casa_porta",dest)>0.0,"rota casa do jogador → %s" % dest)
	# distância e tempo a pé: o povoado é longe o bastante para ser um deslocamento real, mas viável (< 2 h de jogo a 26 px/min)
	var d_venda: float=route_len("casa_porta","venda")
	var min_walk: float=d_venda/float(Mor.defs().velocidade_px_min)
	check(d_venda>900.0 and min_walk<120.0,"casa → praça do povoado: %.0f px, %.0f min a pé" % [d_venda,min_walk])
	# moradores moram e trabalham no povoado (x ≥ 1536)
	for id in Mor.ids():
		var dd: Dictionary=Mor.defs().moradores[id]
		check(Mor.node_pos(str(dd.casa)).x>=1536.0,"%s mora no povoado" % id)
		check(Mor.node_pos(str(dd.trabalho)).x>=1536.0,"%s trabalha no povoado" % id)
	# portas dos lotes não estão dentro da pegada sólida (80% da largura, 14 px de fundo ao norte da rua)
	for k in pv.lotes:
		var lot: Dictionary=pv.lotes[k]
		var base: Vector2=Layout.lot_foot(lot)
		var nearest: String=Mor.nearest_node(Layout.lot_door(lot))
		check(Mor.node_pos(nearest).distance_to(base)<70.0,"lote %s tem nó de porta perto da base (%s)" % [k,nearest])
		check(str(lot.get("interior",""))!="","lote %s declara o estado do interior (fachada com serviço na porta ou interior jogável)" % k)
		check(Mor.node_pos(nearest).distance_to(Layout.lot_door(lot))<1.5,"nó do grafo do lote %s coincide com a porta canônica (%s)" % [k,nearest])
	# ---- migração: save antigo (v1) com Helena na antiga venda do cruzamento, Tobias fora de casa e Clara em casa
	var state: Dictionary={"farm":{"campaign":{"money":123,"inv":{"ovo":7}}},"moradores":{"v":1,"day":9,"res":{
		"helena":{"pos":Vector2(735,440),"act":"trabalhar","dest":"venda","path":[Vector2(735,440)],"on_map":true,"needs":{"energia":0.5,"social":0.5},"know":{"horta_plantada":{"dia":2,"fonte":"obs"}},"mem":[{"x":1}],"rel_player":{"value":5,"talks":2,"last_talk_day":3,"last_gain_day":3,"hist":[],"used":{}},"rel":{"tobias":2},"trace":[],"lazer_until":-1.0,"lazer_act":"","controlled":false},
		"tobias":{"pos":Vector2(1530,392),"act":"em_casa","dest":"","path":[],"on_map":false,"needs":{"energia":0.9,"social":0.5},"know":{},"mem":[],"rel_player":{"value":1,"talks":0,"last_talk_day":-99,"last_gain_day":-99,"hist":[],"used":{}},"rel":{},"trace":[],"lazer_until":-1.0,"lazer_act":"","controlled":false},
		"clara":{"pos":Vector2(6,470),"act":"em_casa","dest":"","path":[],"on_map":false,"needs":{"energia":0.9,"social":0.5},"know":{},"mem":[],"rel_player":{"value":0,"talks":0,"last_talk_day":-99,"last_gain_day":-99,"hist":[],"used":{}},"rel":{},"trace":[],"lazer_until":-1.0,"lazer_act":"","controlled":false}}}}
	var st: Dictionary=Mor.ensure(state)
	check(int(st.v)==Mor.GRAPH_V,"save v1 migrado para v%d" % Mor.GRAPH_V)
	check(st.res.tobias.pos.is_equal_approx(Mor.node_pos("v_tobias")),"quem estava em casa reaparece na casa nova do povoado")
	check(not bool(st.res.clara.on_map) and st.res.clara.pos.is_equal_approx(Mor.node_pos("v_clara")),"Clara em casa reaparece no consultório reorganizado")
	check(st.res.helena.pos.is_equal_approx(Vector2(735,440)) and bool(st.res.helena.on_map),"quem estava na rua continua de onde estava (sem teleporte)")
	check(str(st.res.helena.dest)=="" and st.res.helena.path.is_empty(),"rota recalculada no novo grafo")
	check(st.res.helena.know.has("horta_plantada") and st.res.helena.mem.size()==1 and int(st.res.helena.rel_player.value)==5 and int(st.res.helena.rel.tobias)==2,"memória, conhecimento e relações preservados")
	check(int(state.farm.campaign.money)==123 and int(state.farm.campaign.inv.ovo)==7,"economia e inventário intocados")
	# a Helena que estava no cruzamento chega à venda da praça andando (sem teleporte) e a rota passa pela região 1
	var world: Dictionary={"hour":10.0,"day":9,"rain":0.0,"temp":15.0,"fatos":[],"_root":state}
	var before: Vector2=st.res.helena.pos
	Mor.step(state,5.0,world)
	check(st.res.helena.pos.distance_to(before)<=float(Mor.defs().velocidade_px_min)*5.0+0.01,"migrada anda pelo grafo em velocidade física")
	check(Mor.validate(state)=="","estado migrado válido: "+Mor.validate(state))
	# M17: quem estava na rua num ponto que não existe mais no bairro reorganizado é reposto no nó mais próximo (posição segura)
	var st2: Dictionary={"farm":{"campaign":{}},"moradores":{"v":2,"day":9,"res":{"helena":{"pos":Vector2(3000,200),"act":"passear","dest":"","path":[],"on_map":true,"needs":{"energia":0.5,"social":0.5},"know":{},"mem":[],"rel_player":{"value":0,"talks":0,"last_talk_day":-99,"last_gain_day":-99,"hist":[],"used":{}},"rel":{},"trace":[],"lazer_until":-1.0,"lazer_act":"","controlled":false}}}}
	Mor.ensure(st2)
	var hp: Vector2=st2.moradores.res.helena.pos
	check(Mor.node_pos(Mor.nearest_node(hp)).distance_to(hp)<1.0 or Mor.node_pos(Mor.nearest_node(hp)).distance_to(hp)<=Mor.SAFE_PX,"posição segura após reorganização (%s)" % str(hp))
	check(hp.distance_to(Vector2(3000,200))>1.0,"morador em ponto que não existe mais foi reposto num nó do novo grafo")
	# migração idempotente
	var snap: String=JSON.stringify(st.res.tobias.pos)
	Mor.ensure(state)
	check(JSON.stringify(state.moradores.res.tobias.pos)==snap,"migração idempotente")
	print("M16_POVOADO ",JSON.stringify({"failures":failures.size(),"casa_para_praca_px":snappedf(d_venda,1.0),"min":snappedf(min_walk,1.0)}))
	if failures.is_empty():
		print("M16_POVOADO_OK")
	quit(1 if not failures.is_empty() else 0)
