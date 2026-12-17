extends SceneTree
## Cena limite isolada. Seis tipos na mochila e cinco vasos ocupados no outono.
## M09_BASE=1 captura a mesma abertura em d45bd058 sem tentar tocar nos botões sobrepostos.
const F = preload("res://scripts/sim/farm_sim.gd")
const Jogo = preload("res://scripts/main.gd")
const Vasos = preload("res://scripts/ui/estufa_ui.gd")
var antes := OS.get_environment("M09_BASE") == "1"
var pasta := OS.get_environment("M09_OUT")
var jogo := Jogo.new()
var ui: Vasos
var s := F.new()

func _init():
	call_deferred("rodar")

func foto(id: String):
	if pasta.is_empty(): return
	await RenderingServer.frame_post_draw
	var nome := "estufa_%s_%d.png" % [id,root.size.x]
	assert(root.get_texture().get_image().save_png(pasta.path_join(nome)) == OK)

func tocar(b: Button):
	assert(b.is_visible_in_tree() and not b.disabled)
	var centro := b.get_global_rect().get_center()
	for baixo in [true,false]:
		var e := InputEventScreenTouch.new()
		e.position = centro
		e.pressed = baixo
		root.push_input(e,true)
	await process_frame
	await process_frame

func medir():
	var limites := ui.painel.get_global_rect()
	assert(root.get_visible_rect().encloses(limites))
	var ocupadas: Array[Rect2] = []
	for no in ui.painel.find_children("*", "Control", true, false):
		if not no.is_visible_in_tree() or not (no is Button or no is Label or no is TextureRect):
			continue
		var r: Rect2 = no.get_global_rect()
		assert(limites.encloses(r), str([no.name, r]))
		if no is Button: assert(r.size.y >= 22)
		for area in ocupadas:
			assert(not r.intersects(area), str([no.name, r, area]))
		ocupadas.append(r)

func rodar():
	if not pasta.is_empty(): assert(DirAccess.make_dir_recursive_absolute(pasta) == OK)
	s.day = 81
	s.minute = 610
	s.clima = F.clima_do_dia(s.day)
	s.obras.estufa = {"estado":"pronta","lote":"sul_a","pedido":1,"pronta":6}
	s.loc = "estufa"
	s.pos = F._centro(Vector2i(3,8))
	s.facing = "cima"
	s.tool_idx = F.Defs.TOOLS.find("mao")
	for cid in F.Defs.CROPS:
		s.inv[F.Defs.CROPS[cid].semente_item] = 8
		if cid != "abobora":
			s.estufa.append({"c":cid,"pronto":s.day + int(F.Defs.CROPS[cid].dias) - 1})
	s.inv.semente_abobora = 1
	jogo.save_path = "user://estufa_m09_%d.json" % OS.get_process_id()
	assert(not FileAccess.file_exists(jogo.save_path) and s.salvar(jogo.save_path))
	root.add_child(jogo)
	jogo.set_process(false)
	await process_frame
	assert(jogo._escolher_titulo(true))
	s = jogo.sim
	await create_timer(0.6).timeout
	jogo._process(0)
	jogo.world.camera.reset_smoothing()
	jogo.world.camera.force_update_scroll()
	assert(s.contexto().tipo == "estufa")
	jogo._agir()
	await create_timer(0.4).timeout
	ui = jogo.get_child(-1)
	assert(jogo.pausado and ui != null)
	var plantar: Button = ui.find_child("plantar_abobora",true,false)
	var fechar: Button = ui.find_child("fechar",true,false)
	print("ESTUFA_M09 ",root.size," interseção=",plantar.get_global_rect().intersection(fechar.get_global_rect()).size)
	await foto("sementes")
	if not antes:
		assert(not jogo.hud.visible and not jogo.touch.ativo)
		medir()
		var caixas := [s.energy,s.water,s.gold]
		var origem := plantar.get_global_rect()
		await tocar(plantar)
		assert(s.estufa.size() == 6 and s.estufa.back() == {"c":"abobora","pronto":89})
		assert(s.inv.get("semente_abobora",0) == 0 and [s.energy,s.water,s.gold] == caixas)
		assert(ui.find_child("plantar_abobora",true,false).get_global_rect() == origem)
		for b in ui.find_children("plantar_*","Button",true,false): assert(b.disabled)
		assert("Inverno" in ui.status.text)
		medir()
		await foto("cheia")
		await tocar(fechar)
		assert(not jogo.pausado and jogo.touch.ativo and jogo.hud.visible)
		assert(jogo._salvar_sessao())
		var volta := F.new()
		assert(volta.carregar(jogo.save_path) == "" and volta.estufa == s.estufa)
		print("ESTUFA_M09_OK ",root.size," vasos=",volta.estufa.size()," dia=",volta.estufa.back().pronto)
	await preload("encerrar_m08.gd").liberar(jogo)
	quit()
