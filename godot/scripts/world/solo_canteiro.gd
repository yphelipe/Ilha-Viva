extends Node2D
## Cada vértice recebe dois índices Wang. Lavrado é a base contínua,
## molhado é a cobertura. Nenhum deles recompõe o chão da fazenda.
const Art = preload("res://scripts/art.gd")
const Materiais = preload("res://scripts/world/materiais_terreno.gd")
const T: int = preload("res://scripts/sim/defs.gd").TILE
const CANTOS := [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]
const ATLAS := ["terrain/solo_seco/", "terrain/solo_molhado/"]
const TRANSICAO := 0.13
var vertices: Dictionary = {}
var _anterior: Dictionary = {}
# O sulco original permanece visível quando a água escurece a terra.
# O atlas úmido contribui com detalhe, sem substituir a textura por faixas.
const TERRA_UMIDA := Color(0.68, 0.69, 0.68)
const DETALHE_UMIDO := Color(1.0, 1.0, 1.0, 0.22)
var _partida := {}
var _fase := 1.0
var _iniciado := false

func _init() -> void:
	# Ambos os atlas têm grama opaca (G >= R) no exterior da terra.
	# A máscara usa o texel original, antes da modulação de luz do dia.
	var recorte := Shader.new()
	recorte.code = """
shader_type canvas_item;
void fragment() {
	vec3 fonte = texture(TEXTURE, UV).rgb;
	if (fonte.g >= fonte.r) { discard; }
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = recorte
	material = mat
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

static func mascaras(celulas: Dictionary) -> Dictionary:
	var saida := {}
	for c: Vector2i in celulas:
		for i in 4:
			var v: Vector2i = c + CANTOS[i]
			var bits: Vector2i = saida.get(v, Vector2i.ZERO)
			bits.x |= 1 << i
			if celulas[c]:
				bits.y |= 1 << i
			saida[v] = bits
	return saida

## Os cantos de dois canteiros em diagonal são independentes. No atlas,
## as variantes 6 e 9 fecham o vértice mesmo sem um vizinho lateral.
static func chave_canto(mascara: int, i: int) -> int:
	var bit := 1 << i
	if (mascara & bit) == 0:
		return 0
	return bit if mascara == 6 or mascara == 9 else mascara

func sincronizar(celulas: Dictionary) -> void:
	if _iniciado and celulas == _anterior:
		return
	_partida = vertices
	_fase = 0.0 if _iniciado else 1.0
	_iniciado = true
	_anterior = celulas.duplicate()
	vertices = mascaras(celulas)
	queue_redraw()

func atualizar(dt: float) -> void:
	if _fase >= 1.0:
		return
	_fase = minf(1.0, _fase + dt / TRANSICAO)
	if _fase >= 1.0:
		_partida = {}
	queue_redraw()

func _quadrante(camada: int, chave: int, p: Vector2, recorte: Rect2, cor: Color) -> void:
	if chave == 0 or cor.a <= 0.0:
		return
	var tx := Art.tex(ATLAS[camada] + Materiais.CHAVES[chave])
	if tx != null:
		draw_texture_rect_region(tx, Rect2(p + recorte.position, recorte.size), recorte, cor)

func _draw() -> void:
	var t := smoothstep(0.0, 1.0, _fase)
	var tamanho := Vector2.ONE * (T / 2.0)
	for camada in 2:
		for v: Vector2i in vertices:
			var bits: Vector2i = vertices[v]
			var chave := bits[camada]
			if chave == 0:
				continue
			var p := Vector2(v * T) - tamanho
			var antes: Vector2i = _partida.get(v, Vector2i.ZERO) if _fase < 1.0 else bits
			if antes == bits and chave == 15 and bits.y in [0, 15]:
				var tx := Art.tex(ATLAS[camada] + Materiais.CHAVES[chave])
				if tx != null:
					var cor := TERRA_UMIDA if bits.y == 15 else Color.WHITE
					draw_texture(tx, p, DETALHE_UMIDO if camada == 1 else cor)
				continue
			# Recorte nativo de 8 px, limitado à célula que recebeu a ação.
			for i in 4:
				var atual := chave_canto(chave, i)
				if atual == 0:
					continue
				var anterior := chave_canto(antes[camada], i)
				var recorte := Rect2(Vector2(CANTOS[3 - i]) * tamanho, tamanho)
				var cor := DETALHE_UMIDO
				if camada == 0:
					var inicio := TERRA_UMIDA if antes.y & (1 << i) else Color.WHITE
					var fim := TERRA_UMIDA if bits.y & (1 << i) else Color.WHITE
					cor = inicio.lerp(fim, t)
				# Ao estender a fileira, a junta muda junto com a enxadada.
				# O quadrante vizinho não troca de textura antes do contato.
				if atual != anterior:
					var velha := cor
					if camada == 1:
						velha.a *= 1.0 - t
					_quadrante(camada, anterior, p, recorte, velha)
					cor.a *= t
				_quadrante(camada, atual, p, recorte, cor)
