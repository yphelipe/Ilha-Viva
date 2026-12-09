extends SceneTree
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Compostagem = preload("res://scripts/sim/compostagem.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const P := Vector2i(8, 13)
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func coop(s: Object) -> void:
	s.loc = "fazenda"
	s.pos = FarmSim._centro(Vector2i(18, 8))
	s.facing = "cima"
	s.tool_idx = 3

func harvest(s: Object) -> void:
	s.loc = "fazenda"
	s.pos = FarmSim._centro(P - Vector2i.DOWN)
	s.facing = "baixo"
	s.tool_idx = 3
	s.soil[P] = {"lavrado": true, "molhado": false, "cultura": "nabo", "idade": Defs.CROPS.nabo.dias}
	check(s.usar().ok, "colheita real deposita residuo")

func alimentar(s: Object) -> void:
	coop(s)
	if s.ovos_prontos > 0:
		check(s.usar().ok, "recolhe ovos antes da racao")
	if s.alimentadas < s.galinhas:
		s.inv.racao = s.galinhas
		check(s.usar().ok, "alimenta pelo comando real")

func rodar() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	await process_frame
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	check(s.composto == Compostagem.novo(), "estoque inicial vazio")
	for i in range(3):
		harvest(s)
		alimentar(s)
		s.dormir(false)
	check(s.composto.residuos == 3 and s.composto.cama == 3, "dois recursos gerados pelos sistemas existentes")
	var antes: Dictionary = s.para_dict().duplicate(true)
	s.loc = "casa"
	antes = s.para_dict().duplicate(true)
	check(not s.iniciar_composto().ok and not s.recolher_composto().ok and s.para_dict() == antes, "recusa remota sem mutacao")
	coop(s)
	check(s.status_composto().pode_iniciar, "lote disponivel junto ao galinheiro")
	var menu: CanvasLayer = Menu.new()
	root.add_child(menu)
	menu.abrir(s, ThemeDB.fallback_font, {"vol_musica": 0.8, "vol_ambiente": 0.8, "vol_efeitos": 0.8})
	menu._ir("planejar")
	await process_frame
	var b: Button = menu.find_child("abrir_composto", true, false)
	check(b != null, "planejador tem entrada de compostagem")
	if b != null:
		b.emit_signal("pressed")
	await process_frame
	var ini: Button = menu.find_child("iniciar_composto", true, false)
	var col: Button = menu.find_child("recolher_composto", true, false)
	check(ini != null and col != null and not ini.disabled and col.disabled, "tela mostra acoes validas")
	if ini != null:
		ini.emit_signal("pressed")
	await process_frame
	check(s.composto.cama == 0 and s.composto.residuos == 0 and s.composto.noites == 3 and s.composto.pronto == 0, "inicio pela interface consome 3+3 e prepara lote")
	var painel: Control = menu.corpo.get_parent()
	for botao in menu.find_children("*", "Button", true, false):
		check(Rect2(painel.global_position, painel.size).encloses(Rect2(botao.global_position, botao.size)), "controle dentro do painel")
	menu.queue_free()
	antes = s.para_dict().duplicate(true)
	check(not s.iniciar_composto().ok and not s.recolher_composto().ok and s.para_dict() == antes, "sem duplicar lote ou recolher cedo")
	s.dormir(false)
	check(s.composto.noites == 2 and s.composto.pronto == 0, "primeira noite")
	var j: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	var l = FarmSim.new()
	check(l.de_dict(j) == "" and l.para_dict() == s.para_dict(), "save no meio do processo")
	l.clima_forcado = "sol"
	for i in range(2):
		l.dormir(false)
		s.dormir(false)
	check(l.para_dict() == s.para_dict() and s.composto.noites == 0 and s.composto.pronto == 2, "lote pronto e continuidade deterministica")
	var g: int = int(s.inv.get("adubo", 0))
	coop(s)
	check(s.recolher_composto().ok and int(s.inv.adubo) == g + 2 and s.composto.pronto == 0, "recolhe adubo existente")
	antes = s.para_dict().duplicate(true)
	check(not s.recolher_composto().ok and s.para_dict() == antes, "segunda coleta sem duplicacao")
	var v6: Dictionary = j.duplicate(true)
	v6.versao = 6
	v6.erase("revisoes_salas")
	v6.erase("compostagem")
	check(l.de_dict(v6) == "" and l.composto == Compostagem.novo() and l.soil.size() == s.soil.size(), "migra v6 conservando solo")
	check(l.de_dict(j) == "", "restaura save v7")
	var original: Dictionary = l.para_dict().duplicate(true)
	for ruim in [null, [], {}, {"cama":13,"residuos":0,"noites":0,"pronto":0}, {"cama":-1,"residuos":0,"noites":0,"pronto":0}, {"cama":0,"residuos":0.5,"noites":0,"pronto":0}, {"cama":0,"residuos":0,"noites":1,"pronto":2}, {"cama":0,"residuos":0,"noites":0,"pronto":1}, {"cama":0,"residuos":0,"noites":4,"pronto":0}]:
		var bad: Dictionary = j.duplicate(true)
		bad.compostagem = ruim
		check(l.de_dict(bad) != "" and l.para_dict() == original, "estado invalido rejeitado sem mutacao")
	var cap: Dictionary = Compostagem.novo()
	for i in range(100):
		Compostagem.colher(cap)
		Compostagem.noite(cap, 8)
	check(cap.cama == Compostagem.CAP and cap.residuos == Compostagem.CAP, "estoques limitados")
	check(Compostagem.iniciar(cap), "lote inicia em estoque cheio")
	for i in range(30):
		Compostagem.noite(cap, 8)
	check(cap.pronto == Compostagem.RENDIMENTO and not Compostagem.iniciar(cap), "lote pronto nao multiplica e bloqueia novo")
	print("COMPOSTAGEM checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("COMPOSTAGEM_OK")
	quit(0 if falhas == 0 else 1)
