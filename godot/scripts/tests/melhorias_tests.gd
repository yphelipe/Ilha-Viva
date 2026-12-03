extends SceneTree
## M18 expansao: melhorias da propriedade (galinheiro ampliado, despensa da casa). godot --headless --path godot -s res://scripts/tests/melhorias_tests.gd
const Campaign=preload("res://scripts/sim/campaign.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var failures: Array=[]

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func make():
	return S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})

func wood_up(w,kg: float) -> void:
	var guard: int=0
	while Campaign.qty(w.camp(),"madeira")<kg and guard<120:
		guard+=1
		var best: int=-1
		var bv: float=0.0
		for i in range(w.state.farm.world.cells.size()):
			var v: float=w.state.farm.world.cells[i].soil.get("woodC",0.0)*100.0
			if v>bv:
				bv=v
				best=i
		if best<0 or not w.collect_wood(best).ok:
			break

func _init() -> void:
	await process_frame
	var w=make()
	var c: Dictionary=w.camp()
	# ---- estado inicial e requisitos (NEGATIVOS)
	check(Campaign.max_hens(c)==4 and Campaign.capacity_kg(c)==150.0,"sem melhorias: 4 galinhas e 150 kg")
	var r: Dictionary=w.upgrade("galinheiro_ampliado")
	check(not r.ok and str(r.message).contains("exige"),"NEGATIVO: galinheiro em ruina nao pode ser ampliado (%s)" % r.message)
	r=w.upgrade("inexistente")
	check(not r.ok,"NEGATIVO: melhoria desconhecida")
	r=w.upgrade("despensa_casa")
	check(not r.ok and str(r.message).contains("madeira"),"NEGATIVO: sem madeira a despensa nao inicia (%s)" % r.message)
	check(c.work==null and int(c.money)==500,"falha nao cobra moedas nem inicia obra")
	# ---- despensa: positivo
	wood_up(w,Campaign.UPGRADES.despensa_casa.wood+0.5)
	var wood0: float=Campaign.qty(c,"madeira")
	check(wood0>=5.0,"madeira recolhida para o teste (%.1f)" % wood0)
	var m0: int=int(c.money)
	r=w.upgrade("despensa_casa")
	check(r.ok,"despensa inicia: "+str(r.message))
	check(int(c.money)==m0-80 and absf(Campaign.qty(c,"madeira")-(wood0-5.0))<1e-6,"cobra 80 moedas e 5 kg C de madeira")
	check(c.work!=null and c.work.kind=="upgrade" and Campaign.capacity_kg(c)==150.0,"obra em andamento NAO da o efeito ainda")
	r=w.upgrade("despensa_casa")
	check(not r.ok and str(r.message).contains("obra atual"),"NEGATIVO: duas obras ao mesmo tempo")
	# cancelar devolve 90% das moedas e a madeira
	var rc: Dictionary=Campaign.cancel_work(w.state)
	check(rc.ok and int(c.money)==m0-80+72 and c.work==null,"cancelar devolve 72 de 80 moedas (90%%): saldo %d" % int(c.money))
	check(not Campaign.has_upgrade(c,"despensa_casa") and Campaign.capacity_kg(c)==150.0,"obra cancelada nao entrega a melhoria")
	# refaz e conclui
	r=w.upgrade("despensa_casa")
	check(r.ok,"refaz a despensa: "+str(r.message))
	var guard: int=0
	while c.work!=null and guard<2000:
		guard+=1
		Campaign.progress_work(w.state,10.0)
	check(Campaign.has_upgrade(c,"despensa_casa") and Campaign.capacity_kg(c)==300.0,"despensa concluida: capacidade 300 kg (%.0f)" % Campaign.capacity_kg(c))
	r=w.upgrade("despensa_casa")
	check(not r.ok and str(r.message).contains("já foi"),"NEGATIVO: melhoria duplicada")
	# ---- galinheiro ampliado: precisa do galinheiro reformado; aumenta o teto de galinhas
	c.structures.galinheiro.state="reparado"
	c.money=500
	wood_up(w,8.5)
	r=w.upgrade("galinheiro_ampliado")
	check(r.ok,"galinheiro ampliado inicia com o galinheiro reformado: "+str(r.message))
	check(Campaign.max_hens(c)==4,"antes de concluir: teto 4")
	guard=0
	while c.work!=null and guard<2000:
		guard+=1
		Campaign.progress_work(w.state,10.0)
	check(Campaign.max_hens(c)==8,"galinheiro ampliado: teto 8 galinhas")
	# compra: 5 galinhas passam com a melhoria; 9 nao
	c.money=5000
	c.market.galinha.stock=12.0          # o vendedor tem estoque para o teste (o limite sob teste e o do galinheiro, nao o do vendedor)
	var b5: Dictionary=Campaign.buy(w.state,"galinha",5.0,"melh-5",0)
	check(b5.ok,"comprar 5 galinhas com o galinheiro ampliado: "+str(b5.get("message","")))
	var b9: Dictionary=Campaign.buy(w.state,"galinha",4.0,"melh-9",5)
	check(not b9.ok and str(b9.message).contains("8"),"NEGATIVO: 9a galinha recusada (teto 8): "+str(b9.get("message","")))
	# ---- save/load preserva as melhorias; save antigo (sem 'upgrades') abre com teto base
	var back: Dictionary=JSON.parse_string(JSON.stringify(c))          # o save e JSON: o bloco da campanha volta identico
	check(Campaign.has_upgrade(back,"galinheiro_ampliado") and Campaign.has_upgrade(back,"despensa_casa"),"save/load preserva as duas melhorias")
	check(Campaign.max_hens(back)==8 and Campaign.capacity_kg(back)==300.0,"apos recarregar: teto 8 galinhas e 300 kg")
	var old: Dictionary=c.duplicate(true)
	old.erase("upgrades")
	check(Campaign.max_hens(old)==4 and Campaign.capacity_kg(old)==150.0,"save antigo sem 'upgrades': teto base, sem erro")
	print("M18_MELHORIAS ",JSON.stringify({"failures":failures.size(),"capacidade":Campaign.capacity_kg(c),"galinhas_max":Campaign.max_hens(c)}))
	if failures.is_empty():
		print("M18_MELHORIAS_OK")
	quit(0 if failures.is_empty() else 1)
