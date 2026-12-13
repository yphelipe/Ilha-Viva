extends SceneTree
## Testa as áreas que o mapa desenha e reutiliza para escolher destinos por toque.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const UI = preload("res://scripts/ui/menu_jogo.gd")
const Cap = preload("res://scripts/sim/capitulos_origem.gd")
var falhas := 0
var total := 0

func _init() -> void:
	call_deferred("rodar")

func exigir(ok: bool, motivo: String) -> void:
	total += 1
	if not ok:
		falhas += 1
		push_error(motivo)

func verificar_areas(mapa: Control) -> void:
	# O desenho preenche as mesmas áreas usadas pela consulta de toque.
	await process_frame
	await process_frame
	var tela := Rect2(Vector2.ZERO, mapa.size)
	var vistas: Array[Rect2] = []
	for id in mapa.etiquetas:
		var area: Rect2 = mapa.etiquetas[id]
		exigir(tela.encloses(area), "Rótulo cortado na borda " + id)
		exigir(not vistas.any(func(r: Rect2): return r.intersects(area)), "Rótulos sobrepostos " + id)
		vistas.append(area)
		exigir(not area.grow(4.5).has_point(mapa.tela(mapa.jogador)), "Jogador sobre " + id)
		if mapa.alvo.x >= 0:
			exigir(not area.grow(5).has_point(mapa.tela(mapa.alvo)), "Marcador da rota sobre " + id)
		for c in mapa.alvos.values():
			exigir(not area.grow(2.6).has_point(mapa.tela(c)), "Ponto de destino sobre " + id)

func rodar() -> void:
	var s = Farm.new()
	var menu := UI.new()
	root.add_child(menu)
	menu.abrir(s, ThemeDB.fallback_font, {})
	menu._ir("mapa")
	var mapa = menu.corpo.get_node("MapaIlha")
	await verificar_areas(mapa)
	for id in mapa.NOMES:
		exigir(mapa.etiquetas.has(id), "Faltou nome na visão geral " + id)
	var pista: Dictionary = Cap.PONTOS[1]
	mapa.escolher(pista.celula, "", false, pista.nome, pista.chegada)
	mapa.zoom(2.0)
	await verificar_areas(mapa)
	exigir(mapa.alvo != mapa.alvos.foz and not mapa.caminho.is_empty(), "A pista é vizinha da Foz")
	for id in ["foz", "rancho", "curva", "fonte", "pomar"]:
		exigir(mapa.etiquetas.has(id), "Faltou nome na prévia da Foz " + id)
	if mapa.etiquetas.has("foz"):
		mapa.apontar(mapa.etiquetas.foz.get_center())
		exigir(mapa.previa.destino == "foz" and mapa.alvo == mapa.alvos.foz, "Toque no novo rótulo da Foz")
	mapa.zoom(2.0)
	mapa.origem = Vector2(mapa.alvo) * mapa.escala - mapa.size * 0.5
	mapa._limitar()
	await verificar_areas(mapa)
	exigir(mapa.etiquetas.has("foz"), "Foz no zoom máximo")
	mapa.alternar_nomes()
	await verificar_areas(mapa)
	exigir(mapa.etiquetas.is_empty(), "Ocultar nomes limpa as áreas de toque")
	mapa.alternar_nomes()
	mapa.zoom(0.5)
	for id in mapa.alvos:
		mapa.alvo = mapa.alvos[id]
		mapa.origem = Vector2(mapa.alvo) * mapa.escala - mapa.size * 0.5
		mapa._limitar()
		await verificar_areas(mapa)
		exigir(mapa.etiquetas.has(id), "Faltou nome no foco do destino " + id)
		if mapa.etiquetas.has(id):
			mapa.apontar(mapa.etiquetas[id].get_center())
			exigir(mapa.previa.destino == id, "Toque no rótulo de " + id)
	exigir(s.guia.destino == "", "Nenhuma prévia inicia a viagem")
	menu.queue_free()
	await process_frame
	print("ROTULOS_MAPA checks=",total," falhas=",falhas)
	if falhas==0:
		print("ROTULOS_MAPA_OK")
	quit(1 if falhas else 0)
