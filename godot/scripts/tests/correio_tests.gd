extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const C = preload("res://scripts/sim/correio.gd")
const M = preload("res://scripts/sim/condicoes_mundo.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(C.ARQUIVO))
	var antigas: Array=raw.cartas.filter(func(c): return c.id not in ["teo_baixio","lucia_cais"] and not c.id.begins_with("convite_"))
	check(C.validar_catalogo(raw) == "" and antigas.filter(func(c): return not c.has("origem")).size() == 35,"trinta e cinco cartas comuns válidas")
	check(antigas.size() == 39,"mais duas cartas pessoais para cada origem")
	check(raw.cartas.size()==53 and raw.cartas.filter(func(c): return c.id.begins_with("convite_")).size()==12,"39 cartas originais, duas da costa e doze convites")
	for id in ["teo_baixio","lucia_cais"]:
		var carta:Array=raw.cartas.filter(func(c): return c.id==id)
		check(carta.size()==1 and not carta[0].has("origem") and not carta[0].has("anexo"),"bilhete universal sem prêmio extra "+id)
	var ruim: Dictionary = raw.duplicate(true)
	ruim.cartas[0].anexo = {"item_inexistente":1}
	check(C.validar_catalogo(ruim) != "","anexo inexistente recusado")
	ruim = raw.duplicate(true)
	ruim.cartas[0].condicoes = [{"tipo":"estatistica","id":"correio_chegou_x","min":1}]
	check(C.validar_catalogo(ruim) != "","dependência circular recusada")
	var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
	s.clima_forcado = "sol"
	check(M.atende(s,[{"tipo":"estacoes","valores":[0.0]}]),"estações JSON float equivalem a inteiro")
	check(M.atende(s,[{"tipo":"climas","valores":["sol"]}]) == (s.clima == "sol"),"condição meteorológica consulta mundo")
	s.minute = 600.0
	check(M.atende(s,[{"tipo":"horario","de":600,"ate":720},{"tipo":"local","id":"fazenda"}]),"condições de hora e local")
	s.minute = 720.0
	check(not M.atende(s,[{"tipo":"horario","de":600,"ate":720}]),"fim do intervalo exclusivo")
	check(M.validar({"tipo":"amizade","id":"inexistente","min":100}) != "","morador desconhecido recusado")
	check(M.validar({"tipo":"climas","valores":["sol","sol"]}) != "","climas duplicados recusados")
	var antes: Dictionary = s.para_dict()
	check(s.cartas_novas() == 0 and not s.ler_carta("lucia_colheita").ok and s.para_dict() == antes,"não ler carta não entregue")
	s.dormir(false)
	check(s.day == 2 and s.cartas_novas() == 1,"primeira carta chega no amanhecer correto")
	check(C.amanhecer(s) == 0 and s.cartas_novas() == 1,"repetir amanhecer não duplica")
	antes = s.para_dict()
	var lista: Array = s.correspondencias()
	lista[0].titulo = "modificado"
	check(s.para_dict() == antes and s.correspondencias()[0].titulo != "modificado","consulta defensiva não muda catálogo")
	s.prog.somar("colher",1)
	s.dormir(false)
	check(s.cartas_novas() == 3,"progressão envia novas cartas e dica de pesca")
	var n: int = int(s.inv.get("adubo",0))
	var d: Dictionary = s.para_dict()
	var t = F.new()
	check(t.de_dict(JSON.parse_string(JSON.stringify(d))) == "" and t.cartas_novas() == 3,"save de cartas não lidas preservado")
	check(t.ler_carta("lucia_colheita").ok and int(t.inv.get("adubo",0)) == n+1 and t.cartas_novas() == 2,"leitura entrega anexo uma vez")
	check(t.ler_carta("lucia_colheita").ok and int(t.inv.get("adubo",0)) == n+1,"releitura não duplica anexo")
	var salvo: Dictionary = t.para_dict()
	var u = F.new()
	check(u.de_dict(JSON.parse_string(JSON.stringify(salvo))) == "" and u.cartas_novas() == 2,"save mantém lidas e pendentes")
	check(u.ler_carta("lucia_colheita").ok and int(u.inv.get("adubo",0)) == n+1,"reiniciar não restaura anexo")
	ruim = salvo.duplicate(true)
	ruim.progresso.stats["correio_lida_lucia_colheita"] = 1
	check(u.de_dict(ruim) != "" and u.para_dict() == salvo,"recusa leitura anterior à entrega atomicamente")
	ruim = salvo.duplicate(true)
	ruim.progresso.stats["correio_chegou_inexistente"] = 2
	check(F.validar(ruim) != "","recusa marcador desconhecido")
	ruim = salvo.duplicate(true)
	ruim.progresso.stats["correio_chegou_lucia_colheita"] = 100
	check(F.validar(ruim) != "","recusa entrega futura")
	u.vizinhos.amizades.lucia.pontos = 100
	u.obras["celeiro"] = {"estado":"pronta","lote":"sul_a","pedido":1,"pronta":1}
	u.dormir(false)
	check(u.prog.stats.has("correio_chegou_lucia_amizade") and u.prog.stats.has("correio_chegou_bento_celeiro"),"relações e obras disparam cartas")
	var leg = F.new()
	leg.dormir(false)
	check(leg.cartas_novas() == 0 and leg.correspondencias().is_empty(),"partidas legadas não recebem novos anexos")
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(480,270)
	var menu = Menu.new()
	root.add_child(menu)
	menu.abrir(u,ThemeDB.fallback_font,{})
	menu._ir("diario")
	check(menu.find_child("abrir_correio",true,false) != null,"Diário tem acesso à correspondência")
	menu._abrir_correio()
	await process_frame
	var b: Node = menu.find_child("carta_lucia_amizade",true,false)
	check(b != null,"UI exibe carta nova")
	var flor: int = int(u.inv.get("flor",0))
	if b != null:
		b.emit_signal("pressed")
	await process_frame
	check(menu.find_child("carta_texto",true,false) != null and int(u.inv.get("flor",0)) == flor+1,"UI lê e recolhe anexo")
	u.prog.stats.colher = 5
	u.prog.stats.pescou = 2
	u.galinhas = 2
	u.vizinhos.amizades.lucia.pontos = 100
	C.amanhecer(u)
	var rotas := {"ria_margens":"pesqueiros","ria_ninho":"aves","ria_horta":"planejar"}
	for id in rotas:
		menu._ler_carta(id)
		await process_frame
		var bt = menu.find_child("ria_abrir",true,false)
		var corpo: Label = menu.find_child("carta_texto",true,false)
		check(corpo != null and corpo.size.x <= 410 and corpo.get_line_count() > 1 and corpo.get_line_count() * corpo.get_line_height() <= 76, "carta dentro do painel "+id)
		check(bt != null and menu.find_child("ria_hoje",true,false) != null,"nota de campo "+id)
		if bt != null:
			bt.emit_signal("pressed")
			check(menu.aba == rotas[id],"atalho "+id)
		var itens: Dictionary = u.inv.duplicate()
		menu._ler_carta(id)
		check(itens == u.inv,"releitura não duplica "+id)
	menu.queue_free()
	await process_frame
	print("CORREIO checks=%d falhas=%d" % [checks,falhas])
	if falhas == 0:
		print("CORREIO_OK")
	quit(0 if falhas == 0 else 1)

