extends "ciclo_m09.gd"
## M09 · A chuva ajuda as plantas, mas a meta ensina o uso do regador.
## Use ROTA_AVATAR=feminino. M09_OUT é opcional para registrar o HUD e o Diário.
var saida := OS.get_environment("M09_OUT")
var base := OS.get_environment("M09_ANTES") == "1"

func registrar(nome: String):
	if saida.is_empty() or DisplayServer.get_name() == "headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(saida.path_join(nome + ".png")) == OK)

func pernoitar():
	var hoje := s.day
	await andar(Vector2i(7,7), "casa", s.lay.portal_sala("casa").entrada)
	await andar(Vector2i(3,5), "casa", Vector2i(3,6))
	assert(s.contexto().tipo == "dormir")
	tocar(m.touch.rect_a.get_center())
	await passar(5)
	await recarregar(true)
	assert(s.day == hoje+1)
	await andar(Vector2i(8,11), "fazenda", s.lay.portal_sala("casa").retorno)

func rodar():
	assert(avatar == "feminino" and filme.is_empty())
	seed(909)
	await criar()
	for c in LINHA.slice(0,2):
		await andar(c+Vector2i.UP, "fazenda", c+Vector2i.UP)
		for tipo in ["lavrar", "plantar", "regar"]:
			await operar(c, tipo)
	await pernoitar()
	assert(s.clima == "chuva")
	var terceiro: Vector2i = LINHA[2]
	await andar(terceiro+Vector2i.UP, "fazenda", terceiro+Vector2i.UP)
	for tipo in ["lavrar", "plantar"]:
		await ferramenta(FERRAMENTAS[tipo])
		tocar(tela(terceiro))
		await passar(20)
		assert(s.soil[terceiro].molhado)
	assert(s.soil[terceiro].cultura == "nabo" and s.inv.semente_nabo == 9)
	await chuva_ja_regou(terceiro)
	await registrar("chuva")
	assert(s.prog.stats.regar == 2 and not s.prog.cumprida("regar") and s.gold == 290)
	var meta: Label = m.hud.lbl_obj
	assert(meta.text == ("Regar 2/3" if base else "Regar em dia seco 2/3"), meta.text)
	assert(root.get_visible_rect().encloses(meta.get_global_rect()))
	m._abrir_menu("diario")
	await process_frame
	await process_frame
	var menu := m.get_child(-1)
	var pistas: ScrollContainer = menu.find_child("PistasEObjetivos", true, false)
	var dica: Label
	for linha: Label in pistas.find_children("*", "Label", true, false):
		if "regador" in linha.text:
			dica = linha
	assert(dica and (base or "num dia seco" in dica.text))
	pistas.ensure_control_visible(dica)
	await registrar("diario_chuva")
	assert(dica.get_line_count() <= 2 and pistas.get_global_rect().encloses(dica.get_global_rect()))
	menu.fechar_menu()
	await process_frame
	await pernoitar()
	await andar(terceiro+Vector2i.UP, "fazenda", terceiro+Vector2i.UP)
	await ferramenta("regador")
	assert(s.clima != "chuva" and m.hud.lbl_obj.text == "Regar 2/3")
	await registrar("dia_seco")
	assert(not s.soil[terceiro].molhado and s.soil[terceiro].idade == 1)
	var agua := s.water
	tocar(tela(terceiro))
	await passar(20)
	assert(s.soil[terceiro].molhado and s.water == agua-1)
	assert(s.prog.stats.regar == 3 and s.prog.cumprida("regar") and s.gold == 300)
	await preload("encerrar_m08.gd").liberar(m)
	print("PISTA_CHUVA_M09_OK")
	quit()
