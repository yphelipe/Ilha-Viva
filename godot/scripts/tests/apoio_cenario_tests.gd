extends SceneTree
## Mede os nós reais sem usar a função de apoio do renderer como oráculo.
## godot --headless --path godot -s res://scripts/tests/apoio_cenario_tests.gd
const F = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
var s := F.new()
var w := World.new()
var falhas := 0
var casos := 0
var linhas := {}

func _init() -> void:
	call_deferred("rodar")

func exigir(ok: bool, caso: String) -> void:
	casos += 1
	if not ok:
		falhas += 1
		push_error(caso)

func conferir(id: String, tipo: String, arte: String = "") -> void:
	var grupo: Node2D = w.objetos_nodes.get(id)
	var sp: Sprite2D
	var sombra: Node2D
	if grupo != null:
		for filho in grupo.get_children():
			if filho is Sprite2D and filho.get_meta("tipo", "") == tipo:
				sp = filho
			elif filho.get_script() == World.Sombra:
				sombra = filho
	exigir(sp != null and sp.texture != null and sombra != null, "Corpo e sombra de " + id)
	if sp == null or sp.texture == null or sombra == null:
		return
	var tx := sp.texture
	if arte != "":
		exigir(tx == World.Art.tex("sprites/" + arte), "Variante esperada de " + id + ": " + arte)
	if not linhas.has(tx):
		linhas[tx] = tx.get_image().get_used_rect().end.y
	var eixo := tx.get_width()*0.5
	if id=="tinturaria":
		# A v92 integrou topo e base. A porta tem de manter a antiga soleira
		# mesmo com os 47 pixels superiores presentes no próprio desenho.
		exigir(tx == World.Art.tex("sprites/r92_indigo") and not tx is AtlasTexture and not sp.region_enabled, "Fachada inteira da tinturaria")
		exigir(sp.global_position+Vector2(37,87)==Vector2(1624,656),"Porta no Cabo em (101,41)")
		exigir(tx.get_size() == Vector2(122,87) and linhas[tx] == 87, "Contato no último pixel da base do Cabo")
		exigir(sp.position == Vector2(1587,-87) and sombra.position == Vector2(1648,0), "Apoio da fachada junto à via")
	if id=="pomar1":
		# Medido nos dois derivados da inspeção de Jarbas. Verificar a
		# raiz e a posição de mundo independentemente do metadado do nó.
		exigir(tx.get_size()==Vector2(46,55) and sp.global_position==Vector2(420,9), "Copa assimétrica em escala nativa")
		exigir(sombra.global_position==Vector2(440,64), "Raiz de pomar1 na sombra")
		eixo=20.0
	var base := sp.position + sp.get_rect().position + Vector2(eixo, linhas[tx])
	var alvo := base - Vector2(0, World.SOMBRAS[tipo].dy)
	exigir(sombra.visible and absf(sombra.position.x - alvo.x) <= 0.5 and is_equal_approx(sombra.position.y, alvo.y),
		"%s: sombra %s, contato esperado %s" % [id, sombra.position, alvo])
	exigir(sp.scale == Vector2.ONE and sombra.get_index() < sp.get_index() and not grupo.y_sort_enabled,
		"Escala nativa e grupo indivisível de " + id)

func rodar() -> void:
	root.add_child(w)
	s.prog.melhorias.irrigacao = 1
	s.day = F.Defs.DIAS_ESTACAO + 1
	w.iniciar(s)
	var tipos := {}
	for o in s.lay.objects:
		if not World.SOMBRAS.has(o.tipo):
			continue
		tipos[o.tipo] = true
		conferir(o.id, o.tipo)
		if w.objetos_nodes.has(o.id):
			exigir(w.objetos_nodes[o.id].position.y == (o.y + 1) * World.T, "Ordenação física de " + o.id)
	for tipo in ["casa", "girassol", "taboa", "junco", "mercearia", "oficina", "poco", "mesa_feira"]:
		exigir(tipos.has(tipo), "Cobertura de " + tipo)
	# Mudanças reais de largura, altura e presença de fruta sem reconstruir a cena.
	var aloe: String = w._aloes[0].id
	# A colheita continua usando a folha sem flor. A rebrota precisa
	# recuperar a mesma variante que a planta tinha na partida inicial.
	var adulta := "r21_ilha_aloe_%d" % (aloe.hash() % 2)
	conferir(aloe, "aloe", adulta)
	var pomar: String = w._pomares[0].id
	s.composto.noites = 2
	s.irrigacao.agua = 1
	s.recursos_colhidos[aloe] = s.day
	s.flores_colhidas[pomar] = s.day
	w.atualizar(0.0)
	conferir("composteira", "composteira", "composteira_ativa")
	conferir("reservatorio", "reservatorio", "reservatorio_cheio")
	conferir(aloe, "aloe", "aloe_f2")
	conferir(pomar, "pomar", "arvore_fruta_f2")
	s.composto.noites = 0
	s.composto.pronto = 2
	s.irrigacao.agua = 0
	s.day += 8
	w.atualizar(0.0)
	conferir("composteira", "composteira", "composteira_pronta")
	conferir("reservatorio", "reservatorio", "reservatorio_vazio")
	conferir(aloe, "aloe", adulta)
	conferir(pomar, "pomar", "arvore_fruta_f1")
	# Exercita margem transparente na troca apenas nesta cena isolada.
	w._aloes[0].f2 = World.Art.tex("sprites/arvore_a")
	s.recursos_colhidos[aloe] = s.day
	w.atualizar(0.0)
	conferir(aloe, "aloe", "arvore_a")
	print("APOIO_CENARIO casos=%d falhas=%d" % [casos, falhas])
	if falhas == 0:
		print("APOIO_CENARIO_OK")
	w.free()
	quit(1 if falhas else 0)
