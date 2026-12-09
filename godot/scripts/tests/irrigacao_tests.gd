extends SceneTree
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Irrigacao = preload("res://scripts/sim/irrigacao.gd")
const Manejo = preload("res://scripts/sim/manejo_solo.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const P := Vector2i(10, 14)
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, m: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + m)

func frente(s: Object, p: Vector2i, d: String) -> void:
	s.loc = "fazenda"
	s.pos = FarmSim._centro(p - Defs.DIRS[d])
	s.facing = d

func canteiro(cultura: String = "nabo", idade: int = 0, molhado: bool = false) -> Dictionary:
	return {"lavrado": true, "molhado": molhado, "cultura": cultura, "idade": idade, "saude_solo": 50}

func rodar() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	await process_frame
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	s.gold = 10000
	frente(s, P, "baixo")
	var antes: Dictionary = s.para_dict().duplicate(true)
	check(not s.definir_area_irrigacao().ok and not s.abastecer_irrigacao().ok and s.para_dict() == antes, "sem melhoria, comandos recusados")
	check(s.comprar("mel_irrigacao").motivo == "nivel_insuficiente", "compra exige pericia")
	s.xp.agricultura = 80
	check(s.comprar("mel_irrigacao").ok and s.gold == 8200 and s.prog.nivel_mel("irrigacao") == 0, "compra e entrega somente amanha")
	check(not s.comprar("mel_irrigacao").ok, "compra pendente nao duplica")
	s.dormir(false)
	check(s.prog.nivel_mel("irrigacao") == 1 and s.status_irrigacao().cap == 24, "rede entregue")
	for y in range(13, 16):
		for x in range(9, 12):
			s.soil[Vector2i(x,y)] = canteiro()
	s.soil[Vector2i(13, 14)] = canteiro()
	frente(s, P, "baixo")
	check(s.definir_area_irrigacao().ok and s.status_irrigacao().cobertura == 9 and not s.soil[P].molhado, "area 3x3 definida sem rega imediata")
	check(not s.abastecer_irrigacao().ok, "nao abastece longe da lagoa")
	frente(s, Vector2i(28,14), "dir")
	var e0: int = s.energy
	check(s.abastecer_irrigacao().ok and s.irrigacao.agua == 24 and s.energy == e0 - 4, "abastece na agua com custo unico de energia")
	antes = s.para_dict().duplicate(true)
	check(not s.abastecer_irrigacao().ok and s.para_dict() == antes, "reservatorio cheio nao gasta energia")
	s.dormir(false)
	check(s.irrigacao.regadas == 8 and s.irrigacao.agua == 16 and s.soil[P].molhado, "oito regas ao amanhecer com agua finita")
	check(not s.soil[Vector2i(13,14)].molhado, "fora da area nao rega")
	var wet: int = 0
	for c in Irrigacao.cobertura(s.lay, P, 1):
		wet += 1 if s.soil[c].molhado else 0
	check(wet == 8, "oito canteiros umidos, sem agua fantasma")
	s.clima_forcado = "chuva"
	s.dormir(false)
	check(s.irrigacao.regadas == 0 and s.irrigacao.agua == 16 and s.soil[Vector2i(13,14)].molhado, "chuva rega sem consumir reservatorio")
	s.clima_forcado = "sol"
	s.soil[P].saude_solo = 90
	s.soil[Vector2i(10,13)].idade = 4
	s.dormir(false)
	check(s.soil[P].molhado and Manejo.carga(s.soil[P]) == 0, "reserva do solo preservada, rede nao desperdiça agua")
	check(not s.soil[Vector2i(10,13)].molhado, "cultura madura nao recebe agua automatica")
	var j: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	var l = FarmSim.new()
	check(l.de_dict(j) == "" and l.para_dict() == s.para_dict(), "save v8 preserva tanque e area")
	l.clima_forcado = "sol"
	l.dormir(false)
	s.dormir(false)
	check(l.para_dict() == s.para_dict(), "continuidade apos recarregar")
	var v7: Dictionary = j.duplicate(true)
	v7.versao = 7
	v7.erase("revisoes_salas")      # MM15-A: save legado nao tem metadado de planta
	v7.erase("irrigacao")
	v7.progresso.melhorias.erase("irrigacao")
	check(l.de_dict(v7) == "" and l.irrigacao == Irrigacao.novo() and l.prog.nivel_mel("irrigacao") == 0, "migra v7 sem perder solo ou compostagem")
	check(l.de_dict(j) == "", "restaura fixture")
	var base: Dictionary = l.para_dict().duplicate(true)
	for bad in [null, {}, {"centro":[10,14],"agua":25,"regadas":0}, {"centro":[10,14],"agua":1,"regadas":9}, {"centro":[-1,14],"agua":1,"regadas":0}, {"centro":[0,0],"agua":1,"regadas":0}, {"centro":[10,14],"agua":"1","regadas":0}, {"centro":[-1,-1],"agua":0,"regadas":1}]:
		var ruim: Dictionary = j.duplicate(true)
		ruim.irrigacao = bad
		check(l.de_dict(ruim) != "" and l.para_dict() == base, "rejeita save adulterado")
	var sem: Dictionary = j.duplicate(true)
	sem.progresso.melhorias.irrigacao = 0
	check(l.de_dict(sem) != "" and l.para_dict() == base, "nao restaura rede sem melhoria")
	var i = FarmSim.new()
	i.prog.melhorias.irrigacao = 2
	i.irrigacao = {"centro":[10,14],"agua":3,"regadas":0}
	i.day = 84
	i.clima_forcado = "sol"
	i.soil[P] = canteiro()
	i.dormir(false)
	check(i.estacao() == 3 and i.irrigacao.agua == 3 and i.irrigacao.regadas == 0, "inverno pausa rede")
	i.day = 1
	i.soil.clear()
	for c in Irrigacao.cobertura(i.lay, P, 2):
		i.soil[c] = canteiro()
	i.dormir(false)
	check(i.irrigacao.agua == 0 and i.irrigacao.regadas == 3, "rede para quando acaba agua")
	i.dormir(false)
	check(i.irrigacao.regadas == 0, "tanque vazio nao rega")
	# UI: controles reais e restricao espacial.
	var u = FarmSim.new()
	u.prog.melhorias.irrigacao = 1
	frente(u, P, "baixo")
	var menu: CanvasLayer = Menu.new()
	root.add_child(menu)
	menu.abrir(u, ThemeDB.fallback_font, {"vol_musica":0.8,"vol_ambiente":0.8,"vol_efeitos":0.8})
	menu._ir("planejar")
	await process_frame
	var abrir: Button = menu.find_child("abrir_irrigacao", true, false)
	check(abrir != null, "entrada no planejador")
	if abrir != null:
		abrir.emit_signal("pressed")
	await process_frame
	var marca: Button = menu.find_child("marcar_irrigacao", true, false)
	var abast: Button = menu.find_child("abastecer_irrigacao", true, false)
	check(marca != null and abast != null and not marca.disabled and abast.disabled, "UI respeita local")
	if marca != null:
		marca.emit_signal("pressed")
	await process_frame
	check(u.irrigacao.centro == [10,14], "botao configura area real")
	menu.queue_free()
	print("IRRIGACAO checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("IRRIGACAO_OK")
	quit(0 if falhas == 0 else 1)
