extends SceneTree
## Sonda do shader sazonal: renderiza um tile de grama em cada estacao e imprime os pixels (precisa de GL: xvfb-run, sem --headless).
const Estacao = preload("res://scripts/world/estacao.gd")
const Art = preload("res://scripts/art.gd")
func _initialize() -> void:
	var tx: Texture2D = Art.tex("terrain/grass_dirt/llll")
	var arv: Texture2D = Art.tex("sprites/arvore_a")
	var sv: SubViewport = SubViewport.new()
	sv.size = Vector2i(200, 40)
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var base: Node2D = Node2D.new()
	sv.add_child(base)
	var modos: Array = [-1, 0, 1, 2, 3]
	for i in range(modos.size()):
		for linha in range(2):
			var s: Sprite2D = Sprite2D.new()
			s.texture = tx if linha == 0 else arv
			s.centered = false
			s.position = Vector2(i * 40, 0 if linha == 0 else 16)
			var m: ShaderMaterial = ShaderMaterial.new()
			m.shader = Estacao.material().shader
			m.set_shader_parameter("estacao", modos[i])
			m.set_shader_parameter("folhagem", linha)
			s.material = m
			base.add_child(s)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var img: Image = sv.get_texture().get_image()
	var falhas: int = 0
	var fonte: Color = tx.get_image().get_pixel(8, 8)
	var c: Array = []
	for i in range(modos.size()):
		c.append(img.get_pixel(i * 40 + 8, 8))
	var h = func(col: Color) -> float: return col.h
	var def: Array = [
		[absf(c[0].r - fonte.r) < 0.012 and absf(c[0].g - fonte.g) < 0.012 and absf(c[0].b - fonte.b) < 0.012, "neutro e identidade (regressao: COLOR ja vem multiplicado pela textura)"],
		[c[1].h > fonte.h + 0.03 and c[1].s > fonte.s * 1.05, "primavera: grama mais verde (matiz) e mais saturada que a fonte"],
		[c[2].h > fonte.h + 0.03 and c[2].s > fonte.s * 1.05 and c[2].v > c[1].v, "verao: como a primavera, um pouco mais luminoso"],
		[c[3].r > c[3].g and c[3].g > c[3].b and c[3].h > 0.08 and c[3].h < 0.2, "outono: grama dourada-oliva (R>G>B, matiz 0.08-0.2)"],
		[c[4].r > 0.72 and c[4].g > 0.78 and c[4].b > 0.85 and c[4].b > c[4].r, "inverno: grama vira neve azulada clara"],
	]
	# folhagem: amostra a copa (pixel verde mais frequente da arvore) em cada modo
	var cop: Array = []
	var im_arv: Image = arv.get_image()
	var alvo: Vector2i = Vector2i(arv.get_width() / 2, arv.get_height() / 3)
	for i in range(modos.size()):
		cop.append(img.get_pixel(i * 40 + alvo.x, 16 + alvo.y))
	var fonte_a: Color = im_arv.get_pixel(alvo.x, alvo.y)
	def.append([cop[1].s > fonte_a.s * 1.2, "primavera: copa mais saturada que a fonte (S %.2f -> %.2f)" % [fonte_a.s, cop[1].s]])
	def.append([cop[3].r > cop[3].g and cop[3].h < 0.12, "outono: copa laranja/ferrugem (matiz %.2f)" % cop[3].h])
	def.append([cop[4].b > cop[4].r and cop[4].v > fonte_a.v, "inverno: copa clara azulada (neve)"])
	for d in def:
		print(("PASS " if d[0] else "FAIL ") + d[1])
		if not d[0]:
			falhas += 1
	print("ESTACAO_TESTES falhas=", falhas)
	if falhas == 0:
		print("ESTACAO_TESTES_OK")
	quit(0 if falhas == 0 else 1)
