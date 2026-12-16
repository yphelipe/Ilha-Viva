extends "rota_tramas.gd"
## F-L20-1 | Partida renderizada: ate a ruina pelo guia de toque, acao normal (botao A por evento de tela),
## resposta esperada do painel de obra (dia 1: "pre_dia", Construir desabilitado), Fechar, e a volta sem travar.
## Duas idas e voltas por avatar. ROTA_AVATAR=feminino|masculino.
const MOTIVO_DIA1 := "Ainda é cedo: o povoado precisa de alguns dias."

func painel_aberto():
	var p = m.get_child(-1)
	return p if p != null and not p.is_queued_for_deletion() and p.get_script() != null and String(p.get_script().resource_path).ends_with("obra_ui.gd") else null

func rodar():
	s = F.nova_carreira_configurada(F.Perfis.criar("vida_livre", "classico", true))
	s.avatar = OS.get_environment("ROTA_AVATAR")
	arquivo = "user://ruina_" + s.avatar + ".json"
	assert(s.gold == 250 and s.salvar(arquivo))
	await continuar_slot()
	if s.loc == "casa":
		await sair()
	var origem: Vector2i = s.celula()
	var ruina: Vector2i = Vector2i(46, 9)
	for volta in 2:
		await trecho(ruina)
		assert(s.celula() == ruina, "chegou a porta da ruina")
		await mirar()
		var ctx: Dictionary = s.contexto()
		assert(ctx.get("tipo") == "obra", "contexto de obra a frente: " + str(ctx))
		acao()
		await quadros(8)
		var p = painel_aberto()
		assert(p != null, "A abre o painel da obra")
		assert(p.status.text == MOTIVO_DIA1 and p.construir.disabled, "resposta esperada no dia 1: " + p.status.text)
		assert(s.obras.is_empty() and s.gold == 250, "nada foi encomendado nem cobrado")
		if volta == 0 and OS.has_environment("RUINA_OUT"):
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OS.get_environment("RUINA_OUT").path_join("ruina_painel_" + s.avatar + ".png"))
		p.find_child("fechar", true, false).pressed.emit()
		await quadros(8)
		var resto = painel_aberto()
		assert(not m.tela_aberta, "tela_aberta liberada")
		assert(resto == null, "painel fechado")
		assert(m.hud.visible, "hud visivel")
		assert(s.previa_obra.is_empty(), "previa removida")
		# nao travou: o jogador anda de novo ate a celula ao lado e volta ao ponto de partida
		await trecho(Vector2i(47, 9))
		assert(s.celula() == Vector2i(47, 9))
		await trecho(origem)
		assert(s.celula() == origem, "volta ao ponto de partida")
		conferir_save()
		print("RUINA_VOLTA ", s.avatar, " ", volta, " ", s.celula())
	print("RUINA_ROTA_OK ", s.avatar)
	await encerrar()
	quit()
