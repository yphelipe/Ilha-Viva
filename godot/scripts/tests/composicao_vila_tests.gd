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
					var linha := (int(o.y) + 1) * World.T
					if o.id == "mercearia":
						# O original de 96 px termina na linha 91 e conserva
						# cinco linhas de transparência abaixo da soleira.
						exigir(World.Apoio.linha(filho.texture) == 91 and caixas[o.id].position.y + 91 == linha, "Apoio da venda verde")
						exigir(caixas[o.id].end.y == linha + 5, "Margem alfa inferior da venda")
					else:
						exigir(caixas[o.id].end.y == linha, "Base física de " + o.id)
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
		# A mesa permanece ativa. Verificar a montagem antiga do poço em
		# isolamento, sem voltar a instalá-la na praça.
		var tx: Texture2D = pecas.vmesa.texture if id == "vmesa" else m.textura("poco")
		if id == "vmesa":
			exigir(tx == m.textura("mesa_feira"), "Uso da montagem frontal de " + id)
		else:
			exigir(pecas.vpoco.texture != tx, "Poço anterior fora da praça")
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

## Os PNGs do novo lote são inteiros. Exigir o original assinado pelo
## recibo e a mesma textura na cena, sem inventar uma paleta por aproximação.
func originais_praca() -> void:
	for dado in [
		["vpoco", "sprites/r21_poco_barro", "28f9a54c23a34ad2828e7f8f0a7417f8a1c12dd0b67e798c0e23f60d334128f1", Vector2i(32,40)],
		["mercearia", "sprites/venda_verde_1712", "8b117d03a171ac5f5d357808f419edd0e10824cacf8e8aebe685f785c5c069f4", Vector2i(124,96)]
	]:
		var sp: Sprite2D = pecas[dado[0]]
		var fonte := "res://art/%s.png" % dado[1]
		exigir(FileAccess.get_sha256(fonte) == dado[2], "SHA-256 do original de " + fonte)
		exigir(sp.texture == World.Art.tex(dado[1]) and sp.texture.resource_path == fonte, "Textura em cena de " + fonte)
		exigir(not sp.region_enabled and not sp.flip_h and not sp.flip_v and Vector2i(sp.texture.get_size()) == dado[3], "Original inteiro de " + fonte)
	# O perfil anterior continua sendo verificado em isolamento.
	var origem := "sprites/poco_praca_1712"
	exigir(FileAccess.get_sha256("res://art/"+origem+".png")=="4169a1252ba587ef0e930153706f099494151bb14d1d708a634ffc8b1fa8d6ac", "Poço histórico íntegro")
	perfil_poco(World.Art.tex(origem).get_image(), [[1,5,26],[8,1,30],[39,10,21]], 7)
	perfil_poco(pecas.vpoco.texture.get_image(), [[1,6,25],[8,2,29],[39,12,19]], 8)

func perfil_poco(im: Image, faixas: Array, poste: int) -> void:
	for faixa in faixas:
		for x in im.get_width():
			var dentro: bool = x >= faixa[1] and x <= faixa[2]
			exigir((im.get_pixel(x,faixa[0]).a > 0.9) == dentro, "Perfil do poço %d,%d" % [x,faixa[0]])
	for x in range(5,27):
		var esteio := x <= poste or x >= 31-poste
		exigir((im.get_pixel(x,13).a > 0.9) == esteio, "Vão entre esteios em %d" % x)
	exigir(im.get_pixel(16,20).a > 0.9 and im.get_pixel(16,37).a > 0.9, "Corda e alvenaria do poço")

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
	originais_praca()
	for id in CAMERAS:
		await enquadrar(id)
	print("COMPOSICAO_VILA checks=", n, " falhas=", falhas)
	if falhas == 0:
		print("COMPOSICAO_VILA_OK")
	w.free()
	quit(int(falhas > 0))
