extends SceneTree
## Auditoria peca a peca do lote 20 (PixelLab, traco da casa_d) NA CENA REAL.
## Para cada peca: o arquivo existe e bate com o hash do manifesto, a textura do no desenhado pelo WorldView e exatamente a peca
## (nao um substituto), a peca esta posicionada em ao menos um objeto do mundo (uso em cena) e, quando o objeto tem corpo fisico,
## o corpo cobre a base visivel da arte.
## godot --headless --path godot -s res://scripts/tests/lote20_pecas_tests.gd   -> LOTE20_PECAS_OK
const F = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
const Art = preload("res://scripts/art.gd")
var s := F.new()
var w := World.new()
var falhas := 0
var casos := 0

# tipo de objeto do mundo -> arte do lote 20 que ele precisa desenhar.
# arvore (arvore_a) nao tem instancia no mapa publicado: e conferida por texto/regra em rodar().
const OBJETOS := {
	"mercearia": "mercearia_f5", "casa_teo": "fachada_casa_teo_p20", "oficina": "fachada_oficina_p20",
	"poco": "poco_f1", "lenha": "lenha_f1", "banco": "banco_f1", "composteira": "composteira_vazia",
	"pinheiro": "pinheiro_a", "arbusto": "arbusto_c", "junco": "junco_b", "coqueiro": "coqueiro_f1", "baoba": "baoba_f1",
	"viveiro_canteiro": "mov_rural_cocho",
}
const ARQUIVOS := ["mercearia_f5", "fachada_casa_teo_p20", "fachada_oficina_p20", "interior_mercearia_f1", "interior_teo_f1", "interior_oficina_f1",
	"teo_int_cama", "teo_int_mesa", "teo_int_fogao", "mov_rural_cocho", "poco_f1", "lenha_f1", "banco_f1", "composteira_vazia",
	"arvore_a", "pinheiro_a", "arbusto_c", "junco_b", "coqueiro_f1", "baoba_f1"]

func _init() -> void:
	call_deferred("rodar")

func exigir(ok: bool, caso: String) -> void:
	casos += 1
	if not ok:
		falhas += 1
		push_error(caso)

# Pecas que o renderer recorta (poco, barraca) ou integra com telheiro/toldo: a textura final nao e o mesmo recurso. Exigimos que o menor
# dos dois (recorte ou peca) esteja contido, pixel a pixel (>= 85% dos opacos identicos), em algum deslocamento do maior: a arte desenhada
# em cena e a peca PixelLab, nao outra.
const DERIVADAS := ["mercearia", "oficina", "poco"]
func _deriva(tx: Texture2D, arte: Texture2D, tipo: String) -> bool:
	var a := tx.get_image(); var b := arte.get_image()
	if tipo == "poco":
		# montagem de recortes de poco_f1 (anel, armacao) com os beirais de mercearia_f5 e da oficina em uma imagem: cada recorte tem
		# deslocamento proprio. Conferimos que TODO pixel opaco e cor exata de uma das fontes PixelLab (nenhuma cor estranha entrou)
		# e que poco_f1 e a fonte do corpo do poco (>= 300 pixels com cor exata dele).
		var so_poco := {}; var uniao := {}
		for fonte in [[arte, true], [Art.tex(World.Mobiliario.LOJA), false], [Art.tex(World.Mobiliario.OFICINA), false]]:
			var im: Image = fonte[0].get_image()
			for y in im.get_height():
				for x in im.get_width():
					var c := im.get_pixel(x, y)
					if c.a > 0.5:
						uniao[c] = true
						if fonte[1]:
							so_poco[c] = true
		var op := 0; var dentro := 0; var do_poco := 0
		for y in a.get_height():
			for x in a.get_width():
				var c := a.get_pixel(x, y)
				if c.a > 0.5:
					op += 1
					dentro += 1 if uniao.has(c) else 0
					do_poco += 1 if so_poco.has(c) else 0
		var ok_p := op >= 200 and float(dentro) / op >= 0.995 and do_poco >= 300
		print("DERIVADA poco %s: %d/%d cores das fontes PixelLab, %d do poco_f1" % ["ok" if ok_p else "REPROVADA", dentro, op, do_poco])
		return ok_p
	var menor := a if a.get_width() * a.get_height() <= b.get_width() * b.get_height() else b
	var maior := b if menor == a else a
	if menor.get_width() > maior.get_width() or menor.get_height() > maior.get_height():
		return false
	var opacos := 0
	for y in menor.get_height():
		for x in menor.get_width():
			if menor.get_pixel(x, y).a > 0.5:
				opacos += 1
	if opacos < 20:
		return false
	var melhor := 0
	for oy in range(0, maior.get_height() - menor.get_height() + 1):
		for ox in range(0, maior.get_width() - menor.get_width() + 1):
			var iguais := 0
			for y in menor.get_height():
				for x in menor.get_width():
					var c := menor.get_pixel(x, y)
					if c.a > 0.5 and maior.get_pixel(ox + x, oy + y).is_equal_approx(c):
						iguais += 1
			melhor = maxi(melhor, iguais)
	var ok := float(melhor) / opacos >= 0.85
	if ok:
		print("DERIVADA %s ok: %d/%d pixels identicos" % [tipo, melhor, opacos])
	return ok

func _base_tex(t: Texture2D) -> Texture2D:
	return (t as AtlasTexture).atlas if t is AtlasTexture else t

func rodar() -> void:
	root.add_child(w)
	w.iniciar(s)
	var man: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json"))["assets"]
	for id in ARQUIVOS:
		var e: Dictionary = man.get("sprites/" + id, {})
		exigir(not e.is_empty(), id + ": no manifesto")
		var t: Texture2D = Art.tex("sprites/" + id)
		exigir(t != null and t.get_width() > 0 and t.get_image().get_used_rect().size.x > 0, id + ": textura carrega e tem pixels")
		if e.is_empty() or t == null:
			continue
		exigir(String(e.get("source", "")).contains("PixelLab"), id + ": origem PixelLab")
		exigir(Vector2i(e.get("w", 0), e.get("h", 0)) == Vector2i(t.get_width(), t.get_height()), id + ": tamanho = manifesto")
		var h := FileAccess.get_sha256("res://art/sprites/" + id + ".png")
		exigir(h == String(e.get("sha256", "")), id + ": sha256 = manifesto")
	for tipo in OBJETOS:
		var arte: Texture2D = Art.tex("sprites/" + OBJETOS[tipo])
		var n := 0
		for o in s.lay.objects:
			if o.tipo != tipo:
				continue
			var grupo: Node2D = w.objetos_nodes.get(o.id)
			if grupo == null:
				continue
			var achou := false
			for filho in grupo.get_children():
				if filho is Sprite2D and filho.texture != null and (_base_tex(filho.texture) == arte or (tipo in DERIVADAS and _deriva(filho.texture, arte, tipo))):
					achou = true
					# corpo fisico: toda celula bloqueada precisa ficar sob a arte (nao ha colisao flutuando)
					var r: Rect2 = Rect2(filho.global_position + filho.get_rect().position, filho.get_rect().size)
					for b in o.bloqueia:
						var cel := Rect2(((o.x + b[0]) * World.T), ((o.y + b[1]) * World.T), World.T, World.T)
						if b[0] != null:
							exigir(r.grow(World.T).intersects(cel), "%s %s: celula bloqueada %s longe da arte %s" % [tipo, o.id, b, r])
					break
			if achou:
				n += 1
		exigir(n > 0, "%s: nenhum objeto do mundo desenha %s" % [tipo, OBJETOS[tipo]])
	# arvore_a (folhosa generica): o mapa publicado substituiu "arvore" por especies de habitat (mangueira, acacia, tamarindo...), entao a peca
	# esta ligada no renderer (tabela de tipos) mas NAO tem instancia visivel no mundo. Registrado como lacuna, nao como aprovacao.
	var n_arvore := 0
	for o in s.lay.objects:
		n_arvore += 1 if o.tipo == "arvore" else 0
	print("LOTE20_LACUNA arvore_a: %d instancias no mapa (ligada em world_view, sem uso visivel)" % n_arvore)
	print("LOTE20_PECAS casos=%d falhas=%d" % [casos, falhas])
	if falhas == 0:
		print("LOTE20_PECAS_OK")
	quit(1 if falhas > 0 else 0)
