extends "rota_baunilha.gd"
## Mesma resolução e alvos que o emulador. Um toque distante só caminha.
func toque(pixel:Vector2):
	for ativo in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.position=pixel/2.0
		e.pressed=ativo
		m.touch._input(e)

func rodar():
	arquivo="user://toque_cura.json"
	assert(DirAccess.copy_absolute(OS.get_environment("NATUREZA_SLOT")+".tina",ProjectSettings.globalize_path(arquivo))==OK)
	await continuar_slot()
	await create_timer(0.5).timeout
	await quadros(10)
	assert(s.loc=="cura" and s.contexto().get("op")=="escaldar")
	var local:Transform2D=m.world.get_global_transform_with_canvas()
	assert((local*Vector2(216,80))*2==Vector2(745,254))
	assert(s.inv.vagem_verde==1)
	acao()
	await quadros(14)
	assert(s.prog.stats.has(Orquidea.TINA) and not s.inv.get("vagem_verde",0))
	var alvo:Vector2=(local*Vector2(216,80))*2
	toque(alvo)
	assert(not m.trajeto.pontos.is_empty())
	for i in 60:
		await quadros(1)
		assert(s._pe_livre(s.pos) and s.loc=="cura")
		if m.trajeto.pontos.is_empty(): break
	assert(s.celula()==Vector2i(13,6) and s.prog.stats.has(Orquidea.TINA))
	print("CHEGADA ",s.pos," ",s.facing)
	toque(alvo)
	await quadros(12)
	assert(s.prog.stats.has(Orquidea.ARCA) and not s.prog.stats.has(Orquidea.TINA))
	reabrir()
	if OS.has_environment("CURA_SAIDA"):
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("CURA_SAIDA"))==OK)
	# Piso livre nos dois sentidos. Tocar a parede não atravessa a sala.
	for c in [Vector2i(6,6),Vector2i(13,6)]:
		toque((local*Vector2(c*16+Vector2i(8,8)))*2)
		assert(not m.trajeto.pontos.is_empty())
		for i in 60:
			await quadros(1)
			assert(s._pe_livre(s.pos) and s.loc=="cura")
			if m.trajeto.pontos.is_empty(): break
		assert(s.celula()==c and s.prog.stats.has(Orquidea.ARCA))
	toque((local*Vector2(20,42))*2)
	assert(m.trajeto.pontos.is_empty())
	print("TOQUE_CURA_OK ",s.avatar)
	await encerrar()
	quit()
