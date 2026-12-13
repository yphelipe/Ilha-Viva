extends SceneTree
## Execute na revisão MM45 (7641f92) em XDG_DATA_HOME descartável.
## Posicionamento controlado para formar partidas, sem usar código da MM46.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const V = F.Viveiro

func acao(s: Object, pe: Vector2i) -> void:
	s.loc="fazenda"
	s.pos=F._centro(pe+Vector2i.DOWN)
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(s._pe_livre(s.pos) and s.alvo()==pe and s.usar().ok)

func _init() -> void:
	for avatar in ["feminino","masculino"]:
		var s = F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
		s.avatar = avatar
		s.day = 28
		acao(s,V.TRAVESSIA)
		acao(s,V.CANTEIRO)
		assert(V.estado(s)=="plantado")
		assert(s.salvar("user://canteiro45_"+avatar+".json"))
		s.dormir(false)
		assert(s.day==29 and V.estado(s)=="pronto")
		acao(s,V.ENTREGAS)
		assert(V.entregas(s)==1)
		assert(s.salvar("user://entrega45_"+avatar+".json"))
	print("LEGADO_MM45_OK")
	quit()
