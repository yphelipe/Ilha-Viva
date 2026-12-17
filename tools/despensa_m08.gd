extends SceneTree
## M08 · Toque real sobre o móvel em casa. A fixture força os limites de pilha
## sem alterar a economia. M08_ANTES=1 documenta o bloqueio de 3569c494.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Main = preload("res://scripts/main.gd")
const Tx = preload("res://scripts/sim/estoque_tx.gd")
var s := Farm.new()
var m := Main.new()
var ui: CanvasLayer
var antes := OS.get_environment("M08_ANTES") == "1"
var pasta := OS.get_environment("M08_OUT")
var tela := Vector2i(int(OS.get_environment("M08_LARGURA")), 270)
var toques := 0

func _init() -> void:
	call_deferred("rodar")

func botao(nome: String) -> Button:
	var b: Button = ui.find_child(nome, true, false)
	assert(b != null and b.is_visible_in_tree(), nome)
	return b

func tocar(nome: String) -> void:
	var b := botao(nome)
	assert(not b.disabled, nome)
	var centro := b.get_global_rect().get_center()
	for down in [true, false]:
		var toque := InputEventScreenTouch.new()
		toque.position = centro
		toque.pressed = down
		root.push_input(toque, true)
	toques += 1
	await process_frame

func foto(id: String) -> void:
	if pasta.is_empty(): return
	await RenderingServer.frame_post_draw
	var imagem := root.get_texture().get_image()
	assert(imagem.get_size() == tela)
	var nome := "despensa_%d_%s.png" % [tela.x,id]
	assert(imagem.save_png(pasta.path_join(nome)) == OK)

func abrir() -> void:
	assert(s.contexto().tipo == "despensa" and not m.pausado)
	m._agir()
	await create_timer(0.18).timeout
	for no in m.get_children():
		if no.has_method("_mover_item"):
			ui = no
	assert(is_instance_valid(ui) and m.pausado)

func rodar() -> void:
	seed(808)
	if tela.x == 1170: tela.y = 540
	assert(tela.x in [480,585,1170])
	if not pasta.is_empty(): assert(DirAccess.make_dir_recursive_absolute(pasta) == OK)
	root.size = tela
	s.avatar = OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"])
	s.day = 5
	s.minute = 610
	s.clima = "sol"
	s.loc = "casa"
	s.pos = Farm._centro(Vector2i(12,9))
	s.facing = "dir"
	s.inv.nabo = 10
	s.inv.ovo = Tx.MAX_PILHA - 2
	s.inv.milho = 4
	s.inv.madeira = 51
	s.inv.fuba = 1
	s.inv.racao = 9
	s.inv.adubo = 7
	s.inv.laranja = 6
	s.despensa = {"nabo":Tx.MAX_PILHA - 3, "ovo":6, "laranja":12, "pedra":10, "milho":20}
	s.selecionados = {"inv":{"nabo":{"selecionado":8}}}
	m.save_path = "user://despensa_m08_%d.json" % OS.get_process_id()
	assert(not FileAccess.file_exists(m.save_path) and s.salvar(m.save_path))
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s = m.sim
	await create_timer(0.65).timeout
	m._process(0.0)
	m.world.camera.reset_smoothing()
	m.world.camera.force_update_scroll()
	await abrir()
	var inicial: Dictionary = s.para_dict()
	await tocar("modo")
	assert(ui.tudo)
	await tocar("guardar_nabo")
	assert(s.para_dict() == inicial)
	await foto("guardar")
	print("GUARDAR ",tela," ",ui.status.text)
	if antes:
		await tocar("retirar_ovo")
		assert(s.para_dict() == inicial)
		await foto("retirar")
		print("RETIRAR ",tela," ",ui.status.text)
	else:
		assert(await ensaiar(inicial))
	print("DESPENSA_M08_OK ",tela," ",s.avatar," antes=",antes," toques=",toques)
	m.queue_free()
	await create_timer(0.2).timeout
	await process_frame
	quit()

func conferir_layout() -> bool:
	var alvos: Array[Button] = []
	for b: Button in ui.find_children("*","Button",true,false):
		if not b.is_visible_in_tree() or b.disabled: continue
		var r := b.get_global_rect()
		assert(root.get_visible_rect().encloses(r) and r.size.x >= 24 and r.size.y >= 24, String(b.name))
		for outro in alvos:
			assert(not outro.get_global_rect().intersects(r), String(b.name))
		alvos.append(b)
	for l: Label in ui.find_children("*","Label",true,false):
		if not l.is_visible_in_tree(): continue
		assert(l.get_global_rect().end.x <= ui.corpo.get_global_rect().end.x + 2, l.text)
		for b in alvos:
			assert(b == l.get_parent() or not b.get_global_rect().intersects(l.get_global_rect()), b.name + " / " + l.text)
	return true

func recarregar() -> void:
	var estado: Dictionary = s.para_dict()
	assert(s.salvar(m.save_path))
	await tocar("fechar")
	assert(not m.pausado and s.carregar(m.save_path) == "" and s.para_dict() == estado)
	await abrir()
	assert(ui.pendente.is_empty() and not ui.tudo and not ui.conferir)

func ensaiar(inicial: Dictionary) -> bool:
	assert(ui.status.text.contains("3 de 10") and ui.status.text.contains("mochila 7"))
	assert(botao("confirmar").text == "Guardar 3")
	assert(conferir_layout())
	await tocar("cancelar")
	assert(ui.pendente.is_empty() and s.para_dict() == inicial)
	await tocar("retirar_ovo")
	assert(botao("confirmar").text == "Retirar 2" and ui.status.text.contains("casa 4"))
	assert(s.para_dict() == inicial)
	await foto("retirar")
	assert(conferir_layout())
	print("RETIRAR ",tela," ",ui.status.text)
	await recarregar()
	assert(s.para_dict() == inicial)
	await tocar("modo")
	await tocar("guardar_nabo")
	await tocar("confirmar")
	ui.confirmar.pressed.emit()
	assert(s.inv.nabo == 7 and s.despensa.nabo == Tx.MAX_PILHA)
	assert(s.selecionados_em("inv","nabo") == 7 and s.selecionados_em("despensa","nabo") == 1)
	var salvo: Dictionary = s.para_dict()
	await tocar("guardar_nabo")
	assert(botao("confirmar").disabled and ui.status.text.contains("cheia"))
	await tocar("cancelar")
	assert(s.para_dict() == salvo)
	await tocar("retirar_ovo")
	await tocar("confirmar")
	assert(s.inv.ovo == Tx.MAX_PILHA and s.despensa.ovo == 4)
	await recarregar()
	assert(s.inv.ovo == Tx.MAX_PILHA and s.despensa.ovo == 4)
	assert(s.inv.nabo == 7 and s.despensa.nabo == Tx.MAX_PILHA)
	await tocar("retirar_ovo")
	assert(botao("confirmar").disabled and ui.status.text.contains("cheia"))
	await tocar("cancelar")
	await tocar("previa")
	await tocar("retirar_laranja")
	assert(botao("confirmar").text == "Retirar 1" and s.inv.laranja == 6)
	# Mudança externa entre a prévia e a confirmação não autoriza outro lote.
	s.inv.laranja += 1
	await tocar("confirmar")
	assert(s.inv.laranja == 7 and s.despensa.laranja == 12 and ui.status.text.contains("mudou"))
	await tocar("modo")
	await tocar("retirar_laranja")
	assert(botao("confirmar").text == "Retirar 12" and s.inv.laranja == 7)
	await foto("normal")
	assert(conferir_layout())
	await tocar("confirmar")
	assert(s.inv.laranja == 19 and not s.despensa.has("laranja"))
	await tocar("previa")
	await tocar("guardar_laranja")
	assert(s.inv.laranja == 0 and s.despensa.laranja == 19)
	await tocar("modo")
	await tocar("retirar_laranja")
	assert(s.inv.laranja == 1 and s.despensa.laranja == 18)
	await tocar("fechar")
	# Sobrecarga tipográfica: duas pilhas e dois lotes com dez dígitos.
	s.inv["batata_doce"] = Tx.MAX_PILHA
	s.despensa["batata_doce"] = 1000000000
	s.selecionados.inv["batata_doce"] = {"selecionado": Tx.MAX_PILHA}
	s.selecionados.despensa["batata_doce"] = {"selecionado":1000000000}
	await abrir()
	await tocar("modo")
	await tocar("guardar_batata_doce")
	assert(botao("confirmar").text == "Guardar 1.147.483.647")
	assert(conferir_layout())
	await tocar("cancelar")
	s.despensa.erase("batata_doce")
	s.selecionados.despensa.erase("batata_doce")
	assert(Tx.graus_validos(s.selecionados,s), str(s.selecionados))
	await tocar("guardar_batata_doce")
	assert(botao("confirmar").text == "Guardar 2.147.483.647")
	await tocar("confirmar")
	assert(s.inv["batata_doce"] == 0 and s.despensa["batata_doce"] == Tx.MAX_PILHA)
	await tocar("fechar")
	print("ESTOQUE_OK guardar=3 excesso=7 retirar=2 excesso=4 selecionados=7+1 recargas=2")
	return true
