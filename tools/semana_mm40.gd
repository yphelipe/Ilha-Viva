extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const SLOT := "user://mm40_semana.json"
var s = F.nova_carreira_configurada(P.criar("vida_livre","classico",true))

func posto(x:int,y:int,dir:String,tool:String) -> void:
	s.pos = F._centro(Vector2i(x,y))
	s.facing = dir
	s.tool_idx = F.Defs.TOOLS.find(tool)
	assert(s._pe_livre(s.pos))

func recarregar() -> void:
	assert(s.salvar(SLOT))
	s = F.new()
	assert(s.carregar(SLOT)=="")

func _init() -> void:
	posto(18,10,"dir","mao")
	s.guia.definir(s,"casa")
	assert(s.lay.bloqueada(s.lay.PORTEIRA) and s.usar().ok)
	assert(s.guia.distancias.has(s.lay.PORTEIRA))
	recarregar()
	assert(s.lay.porteira_aberta)
	s.pos.x += 5
	assert(not s.usar().ok and s.lay.porteira_aberta)
	posto(18,10,"dir","mao")
	assert(s.usar().ok and not s.lay.porteira_aberta)
	var antigo: Dictionary = s.para_dict()
	antigo.progresso.stats.porteira_aves = 2
	assert(F.validar(antigo)!="")
	print("PORTEIRA_OK")
	for dia in range(1,5):
		for x in range(6,11):
			posto(x,11,"baixo","enxada")
			if dia==1:
				assert(s.usar().ok)
				s.tool_idx = 2
				assert(s.usar().ok)
			s.tool_idx = 1
			if not s.soil[s.alvo()].molhado:
				assert(s.usar().ok)
			assert(s.soil[s.alvo()].molhado)
		if dia==1:
			posto(26,15,"dir","regador")
			assert(s.usar().ok and s.water==s.capacidade_agua())
		s.dormir(false)
	for x in range(6,11):
		posto(x,11,"baixo","mao")
		assert(s.usar().ok)
	posto(5,11,"cima","mao")
	assert(s.configurar_remessa({"nabo":1}).ok)
	var ouro: int = s.gold
	s.dormir(false)
	print("DIA ",s.day," pedido=",s.pedido," ouro=",s.gold)
	assert(s.gold>ouro and s.pedido_ativo().get("morador")=="lucia")
	s.minute = 675
	s.loc = "mercearia"
	posto(4,8,"cima","mao")
	recarregar()
	ouro = s.gold
	assert(s.entregar_pedido("lucia").ok and s.gold>ouro)
	ouro = s.gold
	recarregar()
	assert(not s.entregar_pedido("lucia").ok and s.gold==ouro)
	assert(s.conversar_com("lucia").texto.contains("folhas"))
	s.dormir(false)
	assert(s.day==7 and s.prog.stats.has("nabos_lucia"))
	print("SEMANA_OK")
	s = F.new()
	s.gold = 5000
	assert(s.comprar("ampliacao").ok)
	s.dormir(false)
	assert(s.vagas_galinheiro>F.Defs.VAGAS_GALINHEIRO_BASE)
	s.clima = "sol"
	s.minute = 675
	for i in 20:
		s.tick_mundo(0.05)
	assert(s.bando.birds[0].estado=="andando")
	print("BANDO ",s.bando.birds[0].estado," ovos=",s.ovos_prontos)
	var ovos: int = s.ovos_prontos
	recarregar()
	assert(ovos>0 and s.ovos_prontos==ovos)
	posto(18,8,"cima","mao")
	assert(s.usar().ok and s.ovos_prontos==0)
	for tempo in ["chuva","sol"]:
		s.minute = 675 if tempo=="chuva" else 1200
		s.clima = tempo
		for i in 700:
			s.tick_mundo(0.05)
		assert(not s.bando.portinhola_aberta())
		s.minute = 675
		s.clima = "sol"
		for i in 120:
			s.tick_mundo(0.05)
		assert(s.bando.portinhola_aberta())
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
	print("MM40_OK")
	quit()
