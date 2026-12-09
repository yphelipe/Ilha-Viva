extends SceneTree
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Aves = preload("res://scripts/sim/aves.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, m: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + m)

func coop(s: Object) -> void:
	s.loc = "fazenda"
	s.pos = FarmSim._centro(Vector2i(18, 8))
	s.facing = "cima"

func rodar() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	await process_frame
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	var a: Array = s.status_aves()
	check(a.size() == 2 and a[0].nome != a[1].nome and a[0].perfil != a[1].perfil, "identidades distintas")
	s.loc = "casa"
	var antes: Dictionary = s.para_dict().duplicate(true)
	check(not s.cuidar_ave(0).ok and s.para_dict() == antes, "recusa cuidado remoto")
	coop(s)
	antes = s.para_dict().duplicate(true)
	check(not s.cuidar_ave(-1).ok and not s.cuidar_ave(2).ok and s.para_dict() == antes, "ids invalidos")
	check(s.cuidar_ave(0).ok and s.aves[0].vinculo == 3 and s.aves[1].vinculo == 0, "cuidado individual")
	antes = s.para_dict().duplicate(true)
	check(not s.cuidar_ave(0).ok and s.para_dict() == antes, "uma vez por dia")
	s.alimentadas = 1
	s.dormir(false)
	check(s.aves[0].dias == 1 and s.aves[1].dias == 1, "tempo de vida adulta registrado")
	check(s.aves[0].bem_estar == 53 and s.aves[1].bem_estar == 42 and s.ovos_prontos == 1, "alimentacao parcial individual sem alterar producao")
	s.alimentadas = 1
	s.dormir(false)
	check(s.aves[0].bem_estar == 45 and s.aves[1].bem_estar == 45, "prioridade de racao alterna")
	check(s.cuidar_ave(0).ok and s.aves[0].vinculo == 6, "dia novo permite novo cuidado")
	s.gold = 1000
	check(s.comprar("galinha").ok, "compra animal")
	check(s.status_aves().size() == 2, "entrega ainda pendente")
	s.dormir(false)
	check(s.aves.size() == 3 and s.aves[2].dias == 0 and s.aves[0].vinculo == 6, "chegada individual preserva as anteriores")
	s.pintos = [Defs.DIAS_PINTO - 1]
	s.dormir(false)
	check(s.aves.size() == 4 and s.aves[3].dias == 0 and s.pintos.is_empty(), "pintinho adulto recebe identidade")
	var j: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	var l = FarmSim.new()
	check(l.de_dict(j) == "" and l.para_dict() == s.para_dict(), "save v9 preserva registros")
	l.clima_forcado = "sol"
	s.dormir(false)
	l.dormir(false)
	check(l.para_dict() == s.para_dict(), "continuidade deterministica")
	var v8: Dictionary = j.duplicate(true)
	v8.versao = 8
	v8.erase("revisoes_salas")
	v8.erase("aves")
	check(l.de_dict(v8) == "" and l.aves.size() == 4 and l.aves[0].vinculo == 0 and l.galinhas == 4, "migra v8 sem alterar bando")
	check(l.de_dict(j) == "", "restaura v9")
	antes = l.para_dict().duplicate(true)
	for bad in [null, [], [1,2,3,4]]:
		var d: Dictionary = j.duplicate(true)
		d.aves = bad
		check(l.de_dict(d) != "" and l.para_dict() == antes, "lista invalida sem mutacao")
	for caso in [["id",1],["dias",-1],["dias",100],["bem_estar",101],["vinculo",-1],["ultimo_cuidado",100],["vinculo","2"]]:
		var d: Dictionary = j.duplicate(true)
		d.aves[0][caso[0]] = caso[1]
		check(l.de_dict(d) != "" and l.para_dict() == antes, "campo invalido: " + str(caso))
	coop(l)
	var menu: CanvasLayer = Menu.new()
	root.add_child(menu)
	menu.abrir(l, ThemeDB.fallback_font, {"vol_musica":0.8,"vol_ambiente":0.8,"vol_efeitos":0.8})
	await process_frame
	var tab: Button = menu.find_child("aba_aves", true, false)
	check(tab != null, "aba de animais existe")
	if tab != null:
		tab.emit_signal("pressed")
	await process_frame
	var b: Button = menu.find_child("cuidar_ave_2", true, false)
	check(b != null and not b.disabled, "cuidado acessivel pela UI")
	if b != null:
		b.emit_signal("pressed")
	await process_frame
	check(l.aves[2].vinculo == 4, "perfil sociavel responde ao cuidado")
	var painel: Control = menu.corpo.get_parent()
	var botoes: Array[Node] = menu.find_children("*", "Button", true, false)
	for i in range(botoes.size()):
		var ri: Rect2 = Rect2(botoes[i].global_position, botoes[i].size)
		check(Rect2(painel.global_position,painel.size).encloses(ri), "controle no painel")
		for k in range(i+1,botoes.size()):
			check(not ri.intersects(Rect2(botoes[k].global_position,botoes[k].size)), "controles nao se sobrepoem")
	menu.queue_free()
	print("AVES checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("AVES_OK")
	quit(0 if falhas == 0 else 1)
