extends RefCounted
## Um único conjunto de recortes PixelLab por mundo. O plantio usa a cor
## da semente, a água vem do reservatório e os torrões do próprio sulco.
## Tudo é transitório. Só o resultado confirmado de usar() dispara o gesto.
const Art = preload("res://scripts/art.gd")
const D = preload("res://scripts/sim/defs.gd")
const DURACAO := {"lavrar": 0.27, "plantar": 0.24, "regar": 0.33, "colher": 0.54}
const TERRA := "terrain/sulco_m09/uuuu"
const AGUA := "sprites/reservatorio_cheio"
# Amostras opacas de 2×2 do pacote correspondente da mochila.
const GRAOS := {"nabo":Vector2(7,17), "tomate":Vector2(20,17), "milho":Vector2(10,9),
	"mandioca":Vector2(5,11), "abobora":Vector2(9,12), "batata_doce":Vector2(3,17)}
const PONTOS := [Vector2(-6,1), Vector2(6,2), Vector2(-2,-3), Vector2(3,4),
	Vector2(4,-3), Vector2(-5,4), Vector2(1,-2), Vector2(-1,3)]
const ALTURAS := [6, 5, 8, 4, 7, 3, 5, 6]
var grupo: Node2D
var pecas: Array[Sprite2D] = []
var tipo := ""
var tempo := 0.0
var _dia := -1
var _sessao := -1
var _mao := Vector2.ZERO

func _montar(mundo: Node2D) -> void:
	grupo = Node2D.new()
	grupo.name = "GestoHorta"
	mundo.add_child(grupo)
	for i in PONTOS.size():
		var sp := Sprite2D.new()
		sp.centered = false
		grupo.add_child(sp)
		pecas.append(sp)

func confirmar(mundo: Node2D, sim: Object, ctx: Dictionary) -> void:
	var acao := String(ctx.get("tipo",""))
	if sim.loc != "fazenda" or not DURACAO.has(acao) or not ctx.get("ok", false):
		return
	var arte := TERRA
	var amostra := Vector2.ZERO
	match acao:
		"regar": arte = AGUA
		"plantar":
			var plantio := String(ctx.get("cultura",""))
			if not GRAOS.has(plantio):
				return
			arte = "sprites/icone32_" + D.CROPS[plantio].semente_item
			amostra = GRAOS[plantio]
		"colher":
			var cultura := String(ctx.get("cultura_colhida",""))
			if not D.CROPS.has(cultura):
				return
			arte = "sprites/icone32_" + D.CROPS[cultura].item
	var tx := Art.tex(arte)
	if tx == null:
		return
	if grupo == null:
		_montar(mundo)
	tipo = acao
	_dia = sim.day
	_sessao = sim.get_instance_id()
	tempo = 0.0
	# A ordenação do impacto é a da célula, jamais a do topo da gota.
	grupo.position = Vector2(sim.alvo() * D.TILE) + Vector2(8,13)
	_grupo_iniciar(sim, tx, amostra)
	_apresentar(sim)

func _grupo_iniciar(sim: Object, tx: Texture2D, amostra: Vector2) -> void:
	_mao = (Vector2(sim.pos) - grupo.position) * 0.65 + Vector2.UP * 10
	grupo.z_index = 1 if tipo == "colher" else 0
	grupo.show()
	for i in pecas.size():
		var sp := pecas[i]
		sp.hide()
		sp.modulate = Color.WHITE
		sp.texture = tx
		sp.region_enabled = tipo != "colher"
		match tipo:
			"lavrar": sp.region_rect = Rect2(6, 3, 3, 2) if i < 3 else Rect2(8, 7, 2, 2)
			"regar": sp.region_rect = Rect2(7, 5, 2, 2) if i % 2 == 0 else Rect2(9, 5, 1, 2)
			"plantar": sp.region_rect = Rect2(amostra,Vector2(2,2))

func atualizar(sim: Object, dt: float) -> void:
	if tipo == "":
		return
	tempo += dt
	if tempo >= DURACAO[tipo] or sim.day != _dia or sim.loc != "fazenda" or sim.get_instance_id() != _sessao:
		tipo = ""
		grupo.hide()
		return
	_apresentar(sim)

func _apresentar(sim: Object) -> void:
	var fase: float = tempo / DURACAO[tipo]
	if tipo == "colher":
		# Ícone de recebimento no tamanho nativo da mochila, acima do
		# chapéu. Acompanha o jogador se ele sair da fileira imediatamente.
		var produto := pecas[0]
		var tam := produto.texture.get_size()
		grupo.position = Vector2(sim.pos).round()
		produto.position = Vector2(-tam.x * 0.5, -33 - tam.y - 7 * smoothstep(0.0,0.5,fase)).round()
		produto.modulate.a = 1.0 - smoothstep(0.67,1.0,fase)
		produto.show()
		return
	var qtd := 3 if tipo == "plantar" else pecas.size()
	for i in qtd:
		var sp := pecas[i]
		var atraso := float(i) * (0.10 if tipo == "plantar" else 0.036)
		var t := (fase - atraso) / (0.8 + 0.2 * float(i) / (qtd - 1) - atraso)
		sp.visible = t >= 0.0 and t < 1.0
		if not sp.visible:
			continue
		var inicio := Vector2.ZERO
		var altura := float(ALTURAS[i])
		var fim: Vector2 = PONTOS[i]
		if tipo == "plantar":
			inicio = _mao
			fim *= 0.55
			altura *= 0.50
		elif tipo == "regar":
			# Primeiro o respingo no contato. Depois o restante do jato.
			if i >= 3:
				inicio = _mao * 0.7
				altura *= 0.24
			else:
				altura *= 0.7
		var arco := Vector2.UP * (4.0 * altura * t * (1.0 - t))
		sp.position = (inicio.lerp(fim,t) + arco).round() - Vector2(1,5)
		sp.modulate.a = 1.0 - smoothstep(0.73,1.0,t)
