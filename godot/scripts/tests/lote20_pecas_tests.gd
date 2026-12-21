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
# lote 21: arvore_a (folhosa) agora tem 5 instancias no campo e no pomar (tools/vila21.py).
const OBJETOS := {
	# lote 21: as tres fachadas PixelLab novas substituem as do lote 20 e sao desenhadas SEM pos-processo por codigo.
	"mercearia": "venda_verde_1712", "casa_teo": "fachada_casa_teo_p21_chao", "oficina": "fachada_oficina_p21",
	"poco": "r21_poco_barro", "lenha": "lenha_f1", "banco": "banco_f1", "composteira": "composteira_vazia",
	"viveiro_canteiro": "mov_rural_cocho",
}
const ARQUIVOS := ["venda_verde_1712", "fachada_casa_teo_p21_chao", "fachada_oficina_p21", "mercearia_f5", "interior_mercearia_f1", "interior_teo_f1", "interior_oficina_f1",
	"teo_int_cama", "teo_int_mesa", "teo_int_fogao", "mov_rural_cocho", "poco_praca_1712", "poco_f1", "lenha_f1", "banco_f1", "composteira_vazia",
	"arvore_a", "pinheiro_a", "arbusto_c", "junco_b", "coqueiro_f1", "baoba_f1"]

func _init() -> void:
	call_deferred("rodar")

func exigir(ok: bool, caso: String) -> void:
	casos += 1
	if not ok:
		falhas += 1
		push_error(caso)

# O novo poço é uma peça integral. Verificar a textura exata, inclusive nele.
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
	# Preservar a procedência dos PNGs históricos em ARQUIVOS acima.
	# Na cena atual, exigir os dois desenhos e o contato físico para cada espécie.
	var ativos: Array = []
	for tipo in OBJETOS:
		ativos.append([tipo, OBJETOS[tipo]])
	for tipo in ["arbusto", "junco", "aloe"]:
		for i in 2:
			ativos.append([tipo, "r21_ilha_%s_%d" % [tipo, i]])
	# Os 45 arquivos de copa substituem os tipos históricos na cena.
	# Um tipo pode mudar conforme o habitat sem mudar o identificador da planta.
	for tipo in World.CopasIlha.TIPOS:
		for i in 3:
			ativos.append([tipo, "r21_copa_%s_%d" % [tipo, i]])
	for par in ativos:
		var tipo: String = par[0]
		var nome: String = par[1]
		var arte: Texture2D = Art.tex("sprites/" + nome)
		var n := 0
		for original in s.lay.objects:
			var o := World.Habitats.visual(original)
			if o.tipo != tipo:
				continue
			var grupo: Node2D = w.objetos_nodes.get(o.id)
			if grupo == null:
				continue
			var achou := false
			for filho in grupo.get_children():
				if filho is Sprite2D and filho.texture != null and _base_tex(filho.texture) == arte:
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
		exigir(n > 0, "%s: nenhum objeto do mundo desenha %s" % [tipo, nome])
	print("LOTE20_PECAS casos=%d falhas=%d" % [casos, falhas])
	if falhas == 0:
		print("LOTE20_PECAS_OK")
	quit(1 if falhas > 0 else 0)
