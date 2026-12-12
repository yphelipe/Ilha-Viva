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
var _entrada: Dictionary = {}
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

func sincronizar(celulas: Dictionary) -> void:
	if _iniciado and celulas == _anterior:
		return
	_entrada.clear()
	if _iniciado:
		for c in celulas:
			if not _anterior.has(c) or (celulas[c] and not _anterior[c]):
				_entrada[c] = 0.0 if not _anterior.has(c) else 1.0
	_iniciado = true
	_anterior = celulas
	vertices = mascaras(celulas)
	queue_redraw()

func atualizar(dt: float) -> void:
	if _entrada.is_empty():
		return
	for c in _entrada.keys():
		var valor: float = _entrada[c]
		var novo := valor + dt / TRANSICAO
		if novo >= floorf(valor) + 1.0:
			_entrada.erase(c)
		else:
			_entrada[c] = novo
	queue_redraw()

func _draw() -> void:
	for camada in 2:
		for v: Vector2i in vertices:
			var chave: int = vertices[v][camada]
			if chave == 0:
				continue
			var tx := Art.tex(ATLAS[camada] + Materiais.CHAVES[chave])
			if tx == null:
				continue
			var p := Vector2(v * T) - Vector2.ONE * (T / 2.0)
			if chave == 15 and _entrada.is_empty():
				draw_texture(tx, p)
				continue
			# O recorte 1:1 impede que a franja do tile Wang de 16 px
			# invada o quadrante de um vizinho ainda intocado.
			for i in 4:
				if (chave & (1 << i)) == 0:
					continue
				var q := Vector2(CANTOS[3 - i]) * (T / 2.0)
				var tamanho := Vector2.ONE * (T / 2.0)
				var cor := Color.WHITE
				var c: Vector2i = v - CANTOS[i]
				if _entrada.has(c):
					var fase: float = _entrada[c]
					if camada >= floori(fase):
						cor.a = smoothstep(0.0, 1.0, fase - floorf(fase))
				draw_texture_rect_region(tx, Rect2(p + q, tamanho), Rect2(q, tamanho), cor)
