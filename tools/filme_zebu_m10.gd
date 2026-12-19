extends "carreira_m10.gd"
## Evidência visual da zebu comprada pela História. Ver filme_zebu_m10.py.
## A câmera é a do jogador. O roteiro anda entre três pontos de observação.
## Cada plano mantém a personagem parada sem reposicionar a zebu ou mudar o relógio.
const Pegada := preload("res://scripts/sim/pegada.gd")

var destino := OS.get_environment("VISTAS")
var arq: FileAccess
var frame := 0
var animal: Dictionary
var vista: Dictionary
var capturas := 0
var saiu := -1.0
var marco := 0.0
var entrou := -1.0
var chegou := -1.0
var espera := 0
var completo := false

func rodar():
	# Em --headless até a transformação da câmera difere da janela nativa.
	if DisplayServer.get_name() == "headless" or DisplayServer.window_get_size() != Vector2i(585,270):
		push_error("A filmagem exige janela a 585×270.")
		quit(1)
		return
	await super.rodar()
	if not completo: quit(1)

func marcha():
	# recolher_m10 sai cedo para (8,34). Nesta prova a jogadora fica na campina
	# para ver a caminhada. A zebu mansa espera se alguém estiver a menos de 28 px.
	var pos: Vector2 = animal.get("pos", Vector2.ZERO)
	var hora := s.minute
	super.marcha()
	if animal.get("fase", "") != "noite" or chegou >= 0: return
	var dp := pos.distance_to(animal.pos)
	var c := Vector2i(animal.pos) / Farm.Defs.TILE
	if saiu < 0:
		if s.rebanho.cells.has(c):
			if dp == 0 and s.pos.distance_to(pos) < s.rebanho.DIST_AFASTAR:
				espera += 1
			return
		saiu = hora
		marco = animal.dist - dp
	if c in s.rebanho.pontos_abrigo:
		if entrou < 0: entrou = s.minute
		if s.rebanho.estado_rotina(animal) == "Descanso": chegou = s.minute

func ver_animais():
	await super.ver_animais()
	animal = s.rebanho.donos[0]
	vista = m.world._zebus[s.rebanho.animais.size()]
	assert(avatar == "feminino" and PASSO == 0.05 and s.day == 72)
	assert(not destino.is_empty() and not FileAccess.file_exists(destino.path_join("roda.csv")))
	arq = FileAccess.open(destino.path_join("roda.csv"), FileAccess.WRITE)
	assert(arq != null)
	var cab := PackedStringArray([
		"i","minute","av_x","av_y","x","y","d","sit","facing","q","u","v","secao",
		"rumo","indice","textura","sp_x","sp_y","sh_x","sh_y","plano"
	])
	for j in 4:
		cab.append_array(PackedStringArray(["casco%d_x"%j, "casco%d_y"%j, "apoio%d"%j]))
	arq.store_csv_line(cab)
	await observar(0, 650)
	await ate(Vector2i(66,20))
	await observar(1, 940)
	await ate(Vector2i(27,24))
	await observar(2, 1225)
	await ate(Vector2i(8,34))
	await observar(3, 1430)
	arq.close()
	assert(s.rebanho.estado_rotina(animal) == "Descanso")
	assert(s.rebanho.pontos_abrigo.has(Vector2i(animal.pos) / Farm.Defs.TILE))
	assert(espera > 0 and saiu > 0 and entrou > saiu and chegou >= entrou)
	var segundos := (chegou - saiu) / Farm.Defs.MIN_PER_SECOND
	var percurso: float = animal.dist - marco
	assert(absf(percurso - 984.30) < 0.01 and is_equal_approx(segundos, 70.75))
	print("M10_FILME_TRAJETO espera_s=", espera * PASSO, " saida=", saiu, " entrada=", entrou,
		" centro=", chegou, " percurso_px=", percurso, " segundos=", segundos)
	assert(capturas == 110 + 140 + 310 + 172)
	completo = true
	print("M10_FILME_OK ", capturas, " quadros a 20 Hz, baia ", animal.pos)

func plano() -> String:
	if frame >= 770 and frame < 880: return "partida"
	if frame >= 1304 and frame < 1444: return "parada"
	if frame >= 2491 and frame < 2801: return "curvas"
	if frame >= 2950 and frame < 3122: return "baia"
	return ""

func observar(secao: int, ate_minuto: int):
	var pe := s.pos
	m.world.camera.force_update_scroll()
	var tela_fixa := m.world.get_global_transform_with_canvas()
	print("M10_OBSERVA ", secao, " ", s.minute, " → ", ate_minuto, " ", s.celula(), " ", animal.pos)
	while s.minute < ate_minuto:
		marcha()
		m.world.camera.force_update_scroll()
		assert(s.pos == pe and m.world.get_global_transform_with_canvas() == tela_fixa)
		assert(vista.no.is_visible_in_tree() and s.rebanho._mov_livre(animal, animal.pos))
		assert(not Pegada.zebu(animal.pos).intersects(Pegada.humano(s.pos)))
		assert(vista.no.position == animal.pos.round() and vista.sp.scale == Vector2.ONE)
		if vista.has("marcha"):
			# Inclui a frenagem e o assentamento entre os planos filmados.
			assert(vista.marcha.apoios.count(true) >= 2, "Faltam apoios no quadro %d" % frame)
		var xy: Vector2 = vista.no.get_global_transform_with_canvas().origin
		var trecho := plano()
		registrar_passo(secao, xy, trecho)
		if not trecho.is_empty():
			assert(Rect2(20,32,545,228).has_point(xy) and m.hud.visible and m.touch.visible)
			await process_frame
			await RenderingServer.frame_post_draw
			var img := root.get_texture().get_image()
			assert(img.get_size() == Vector2i(585,270))
			assert(img.save_png(destino.path_join("%04d.png"%frame)) == OK)
			capturas += 1
		frame += 1
	arq.flush()

func registrar_passo(secao: int, xy: Vector2, trecho: String):
	var q: int = s.rebanho.quadro(animal)
	var ciclo = vista.get("marcha")
	var sp: Sprite2D = vista.sp
	var sombra: Node2D = vista.no.get_child(0)
	var dados := PackedStringArray([
		frame,s.minute,s.pos.x,s.pos.y,animal.pos.x,animal.pos.y,animal.dist,animal.estado,
		animal.facing,q,xy.x,xy.y,secao,ciclo.rumo if ciclo else animal.facing,
		ciclo.indice if ciclo else q,sp.texture.resource_path,sp.position.x,sp.position.y,
		sombra.position.x,sombra.position.y,trecho
	])
	for j in 4:
		if ciclo and ciclo.get("cascos") and ciclo.get("apoios"):
			var ponto := Vector2(ciclo.cascos[j])
			dados.append_array(PackedStringArray([ponto.x,ponto.y,int(ciclo.apoios[j])]))
		else:
			dados.append_array(PackedStringArray(["","",""]))
	arq.store_csv_line(dados)
