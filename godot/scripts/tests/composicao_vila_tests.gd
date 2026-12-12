extends SceneTree
## Usa os sprites montados no mundo. Em CI, VILA_OUT recebe as três câmeras.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const World = preload("res://scripts/world/world_view.gd")
const PROTEGIDOS := ["mercearia", "oficina", "banco", "placa", "mesa_feira", "poco"]
const CAMERAS := {"vila": "cozinha", "mercearia": "mercearia", "oficina": "oficina"}
var s = F.nova_carreira_configurada(P.criar("vida_livre", "classico"))
var w := World.new()
var pasta := OS.get_environment("VILA_OUT")
var falhas := 0
var n := 0
var pecas := {}
var caixas := {}

func _init() -> void:
	call_deferred("rodar")

func exigir(ok: bool, caso: String) -> void:
	n += 1
	if not ok:
		falhas += 1
		push_error(caso)

func piso() -> void:
	var pedras := {}
	for xy in s.lay.superficies.praca:
		var c := Vector2i(xy[0], xy[1])
		exigir(s.lay.terreno(c) == "p" and s.lay.material_terreno(c) == "praca", "Pedra fora da via em " + str(c))
		pedras[c] = true
	exigir(pedras.size() == 28 and s.lay.superficies.praca.size() == 28, "Praça com 28 células distintas")
	var miolos := 0
	# Cada grupo 2×2 de pedra gera um único ladrilho Wang totalmente preenchido.
	for c in pedras:
		if pedras.has(c + Vector2i.RIGHT) and pedras.has(c + Vector2i.DOWN) and pedras.has(c + Vector2i.ONE):
			miolos += 1
	exigir(miolos <= 15, "Excesso de ladrilhos idênticos na praça")
	for c in [Vector2i(54,19), Vector2i(57,21), Vector2i(60,19)]:
		exigir(pedras.has(c), "Acesso da praça sem calçamento em " + str(c))
	print("VILA_PISO celulas=", pedras.size(), " miolos=", miolos)

func caixa(sp: Sprite2D) -> Rect2:
	var r := sp.get_rect()
	r.position += sp.global_position
	return r

func conferir_pixel(sp: Sprite2D, id: String) -> void:
	exigir(sp.global_scale == Vector2.ONE and is_zero_approx(sp.global_rotation) and
		caixa(sp).size == sp.texture.get_size(), "Escala nativa de " + id)
	exigir(caixa(sp).position == caixa(sp).position.round(), "Posição em pixel inteiro de " + id)

func cenario() -> void:
	for o in s.lay.objects:
		if o.tipo not in PROTEGIDOS:
			continue
		var grupo: Node2D = w.objetos_nodes.get(o.id)
		if grupo != null:
			for filho in grupo.get_children():
				if filho is Sprite2D and filho.get_meta("tipo", "") == o.tipo and filho.texture != null:
					pecas[o.id] = filho
					caixas[o.id] = caixa(filho)
					conferir_pixel(filho, o.id)
					exigir(caixas[o.id].end.y == (o.y + 1) * World.T, "Base física de " + o.id)
					break
		exigir(pecas.has(o.id), "Sprite ausente de " + o.id)
	for id in ["mercearia", "oficina", "vmesa", "vpoco", "vquadro", "vbanco1", "vbanco2"]:
		exigir(pecas.has(id) and pecas[id].is_visible_in_tree(), "Marco visível da vila " + id)
	exigir(not w.bordas.is_empty(), "Há vegetação adicional no mundo")
	for c in w.bordas:
		var planta: Sprite2D = w.bordas[c]
		conferir_pixel(planta, str(c))
		var r := caixa(planta)
		for id in caixas:
			exigir(not r.intersects(caixas[id]), "Vegetação de %s projetada sobre %s" % [c, id])
	if pecas.has("vbanco2") and pecas.has("vmesa"):
		var banco: Sprite2D = pecas.vbanco2
		var mesa: Sprite2D = pecas.vmesa
		var comum := Rect2i(caixa(banco).intersection(caixa(mesa)))
		var opacos := 0
		for y in range(comum.position.y, comum.end.y):
			for x in range(comum.position.x, comum.end.x):
				var p := Vector2(x + 0.5, y + 0.5)
				if banco.is_pixel_opaque(banco.to_local(p)) and mesa.is_pixel_opaque(mesa.to_local(p)):
					opacos += 1
		exigir(opacos == 0, "Barraca cobre %d pixels opacos do banco da loja" % opacos)

## Cada pixel visível precisa existir em uma fonte autorizada do projeto.
## Verificar também a linha da cumeeira, os pés e o vão entre os esteios.
func montagens() -> void:
	var m = World.Mobiliario
	var cores := {}
	for origem in [m.LOJA,m.OFICINA,m.POCO,m.MOSTRUARIO]:
		var base: Image = World.Art.tex(origem).get_image()
		for y in base.get_height():
			for x in base.get_width():
				cores[base.get_pixel(x,y).to_rgba32()] = true
	for id in ["vmesa","vpoco"]:
		var tx: Texture2D = pecas[id].texture
		var tipo := "mesa_feira" if id == "vmesa" else "poco"
		exigir(tx == m.textura(tipo), "Uso da montagem frontal de " + id)
		var im := tx.get_image()
		var topo := 0
		var novas := 0
		for y in im.get_height():
			for x in im.get_width():
				var cor := im.get_pixel(x,y)
				if cor.a > 0.1:
					if y==0:
						topo+=1
					if not cores.has(cor.to_rgba32()):
						novas+=1
		exigir(novas==0, "Cores alheias às fontes PixelLab em " + id)
		exigir(topo>=im.get_width()-5, "Cumeeira horizontal de " + id)
		exigir(im.get_pixel(im.get_width()/2,12 if id=="vmesa" else 18).a < 0.1, "Vão de " + id)
		exigir(World.Apoio.linha(tx)==im.get_height(), "Contato com o piso de " + id)
		if id=="vmesa":
			exigir(im.get_pixel(8,39).a>0.9 and im.get_pixel(34,39).a>0.9 and im.get_pixel(20,39).a==0, "Mesa apoiada em dois pés sem tablado")
		else:
			exigir(im.get_pixel(16,37).a>0.9, "Base da alvenaria do poço")

func enquadrar(id: String) -> void:
	# A imagem vila.png da MM33 usa o destino cozinha, defronte à barraca.
	var p: Array = s.lay.mundo.destinos[CAMERAS[id]]
	s.pos = F._centro(Vector2i(p[0], p[1]))
	s.loc = "fazenda"
	w.foco_camera = s.pos
	w.mostrar_local(s.loc)
	w.atualizar(0.1)
	w.terreno.material.set_shader_parameter("reflexo", 0.0)
	exigir(w.camera.zoom == Vector2.ONE and w.camera.position == s.pos.round(), "Câmera nativa " + id)
	for chave in pecas:
		exigir(caixas[chave] == caixa(pecas[chave]), "Movimento de cenário em %s ao enquadrar %s" % [chave, id])
	if pasta.is_empty() or DisplayServer.get_name() == "headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	var foto := root.get_texture().get_image()
	exigir(foto != null and foto.get_size() == Vector2i(960, 540), "Resolução da captura " + id)
	if foto != null:
		exigir(foto.save_png(pasta.path_join(id + ".png")) == OK, "Gravar " + id)

func rodar() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(960, 540)
	root.add_child(w)
	w.iniciar(s)
	s.clima = "sol"
	s.minute = 720
	w.mostrar_local("fazenda")
	w.atualizar(0.01)
	piso()
	cenario()
	montagens()
	for id in CAMERAS:
		await enquadrar(id)
	print("COMPOSICAO_VILA checks=", n, " falhas=", falhas)
	if falhas == 0:
		print("COMPOSICAO_VILA_OK")
	w.free()
	quit(int(falhas > 0))
