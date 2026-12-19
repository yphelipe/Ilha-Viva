extends "ciclo_m09.gd"
## Abertura e ações da prova M09, sem editar o jogador ou o estoque.
## O mesmo save de teste entra nos três APKs. A marcha é ensaiada após a cópia.
func rodar() -> void:
	var destino := OS.get_environment("M09_PERF_SLOT")
	assert(destino != "" and not FileAccess.file_exists(destino))
	assert(avatar == "masculino" and filme == "")
	seed(909)
	await criar()
	for c in LINHA:
		await andar(c + Vector2i.UP, "fazenda", c + Vector2i.UP)
		for tipo in ["lavrar", "plantar", "regar"]:
			await operar(c, tipo)
	await ferramenta("mao")
	await recarregar(false)
	assert(s.pos == Vector2(168, 190) and s.day == 1 and s.tool_name() == "mao")
	assert(s.inv.semente_nabo == 9 and s.water == 13 and s.energy == 79)
	assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(slot), destino) == OK)
	for x in [14, 7, 14, 7]:
		var alvo := Vector2i(x, 11)
		var px := (tela(alvo)*2).round()
		assert(px == Vector2(2*(16*x+8), 270), str(px))
		await andar(alvo, "fazenda", alvo)
		assert(s.alvo() == Vector2i(15 if x == 14 else 6, 11), str(s.alvo()))
		print("PERF_M09_TOQUE ", px, " ", s.pos, " ", s.alvo())
		assert(s.pos.distance_to(Farm._centro(alvo)) < 0.05)
	await preload("encerrar_m08.gd").liberar(m)
	print("PERF_M09_SLOT_OK")
	quit()
