extends SceneTree
## Lote 21 | soleira livre das tres portas da vila (revisao visual 16/12/2026).
## Uma imagem nao prova colisao: este teste confere (1) que nenhum sprite montado no mundo cobre a porta,
## (2) que as celulas do gatilho e as duas de aproximacao estao livres para o pe do jogador,
## (3) que o planejador de toque traca o caminho da rua ate o gatilho. Sala interna so abre pelo gatilho.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const World = preload("res://scripts/world/world_view.gd")
const Trajeto = preload("res://scripts/sim/trajeto_toque.gd")
const ALTURA_PORTA := 30.0
const PREDIOS := ["mercearia", "casa_teo", "oficina"]
var s = F.nova_carreira_configurada(P.criar("vida_livre", "classico"))
var w := World.new()
var falhas := 0
var n := 0

func _init() -> void:
	call_deferred("rodar")

func exigir(ok: bool, caso: String) -> void:
	n += 1
	if not ok:
		falhas += 1
		push_error(caso)

func caixa(sp: Sprite2D) -> Rect2:
	var r := sp.get_rect()
	r.position += sp.global_position
	return r

## Retangulo da porta no mundo: colunas dos gatilhos, da base da fachada ate a altura de uma porta.
func porta_rect(o: Dictionary) -> Rect2:
	var xs := []
	for g in o.gatilhos:
		xs.append(int(o.x) + int(g.dx))
	var x0: int = xs.min()
	var x1: int = xs.max() + 1
	var base: float = float(int(o.y) + 1) * 16.0
	return Rect2(Vector2(x0 * 16, base - ALTURA_PORTA), Vector2((x1 - x0) * 16, ALTURA_PORTA))

func cobrem_porta(o: Dictionary) -> Array:
	var alvo := porta_rect(o)
	var achados := []
	var corpo: Sprite2D = w.objetos_nodes[o.id].get_child(-1)
	for id in w.objetos_nodes:
		for sp in w.objetos_nodes[id].find_children("*", "Sprite2D", true, false):
			if sp == corpo or not sp.is_visible_in_tree() or sp.texture == null:
				continue
			# Luz de entrada e vidro aceso (luz_varanda.gd) sao brilho aditivo sobre a propria fachada, nao obstaculo fisico.
			if sp.name in ["Vidro", "LuzDaEntrada"]:
				continue
			# Sombras de contato e a propria fachada nao contam; qualquer outra peca sobre a porta, sim.
			if sp.get_meta("tipo", "") == "sombra" or sp.get_parent() == w.objetos_nodes[o.id] and sp != corpo and sp.get_meta("sombra", false):
				continue
			var r := caixa(sp)
			var inter := r.intersection(alvo)
			if inter.size.x > 1.0 and inter.size.y > 1.0:
				achados.append([id, sp.texture.resource_path.get_file(), inter])
	return achados

func rodar() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(960, 540)
	root.add_child(w)
	w.iniciar(s)
	s.clima = "sol"
	for minuto in [720, 1260]:
		s.minute = minuto
		w.mostrar_local("fazenda")
		w.atualizar(0.01)
		for tipo in PREDIOS:
			var o: Dictionary = {}
			for ob in s.lay.objects:
				if ob.tipo == tipo:
					o = ob
			exigir(not o.is_empty() and o.gatilhos.size() >= 1, tipo + " tem gatilho de porta")
			var cob := cobrem_porta(o)
			exigir(cob.is_empty(), "porta de %s coberta (min %d): %s" % [tipo, minuto, str(cob)])
			for g in o.gatilhos:
				var c := Vector2i(int(o.x) + int(g.dx), int(o.y) + int(g.dy))
				for extra in range(0, 3):
					var q := c + Vector2i(0, extra)
					exigir(not s.bloqueada(q) and s._pe_livre(s._centro(q)), "%s: celula %s nao esta livre para o pe (min %d)" % [tipo, str(q), minuto])
	# O planejador de toque tem caminho da rua ate cada soleira.
	s.minute = 720
	s.tool_idx = F.Defs.TOOLS.find("mao")
	for tipo in PREDIOS:
		var o: Dictionary = {}
		for ob in s.lay.objects:
			if ob.tipo == tipo:
				o = ob
		# O planejador nunca mira o portal: o alvo e a celula a frente da soleira. Dali, um passo para o norte encosta no gatilho.
		var soleira := Vector2i(int(o.x) + int(o.gatilhos[0].dx), int(o.y) + int(o.gatilhos[0].dy))
		exigir(String(s.lay.gatilho(soleira).get("tipo", "")).begins_with("sala:"), "%s: gatilho de sala em %s" % [tipo, str(soleira)])
		var alvo := soleira + Vector2i.DOWN
		var origem := Vector2i(-1, -1)
		var t := Trajeto.new()
		for dy in [3, 4, 5]:
			for dx in [0, 1, -1, 2, -2, 3, -3]:
				var cand: Vector2i = alvo + Vector2i(dx, dy)
				if origem.x < 0 and not s.bloqueada(cand) and s._pe_livre(s._centro(cand)):
					s.pos = s._centro(cand)
					t.planejar(s, alvo)
					if not t.pontos.is_empty():
						origem = cand
		exigir(origem.x >= 0, "%s: nenhuma origem a 3..5 celulas da soleira tem caminho ate %s" % [tipo, str(alvo)])
		if origem.x < 0:
			continue
		s.pos = s._centro(origem)
		t.planejar(s, alvo)
		var quadros := 0
		while not t.pontos.is_empty() and quadros < 600:
			t.avancar(s, Vector2.ZERO, 1.0 / 60.0)
			quadros += 1
		exigir(s.celula() == alvo, "%s: pe parou em %s em vez de %s apos %d quadros" % [tipo, str(s.celula()), str(alvo), quadros])
		for i in 40:
			s.mover(Vector2.UP, 1.0 / 60.0)
		exigir(s.celula() == soleira or s.loc != "fazenda", "%s: do alvo o pe nao alcanca a soleira %s (parou em %s %s)" % [tipo, str(soleira), s.loc, str(s.celula())])
		s.loc = "fazenda"
	print("SOLEIRAS_LOTE21 checks=", n, " falhas=", falhas)
	if falhas == 0:
		print("SOLEIRAS_LOTE21_OK")
	w.free()
	quit(int(falhas > 0))
