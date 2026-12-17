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
const TERRA_UMIDA := Color(0.49, 0.56, 0.73)
const DETALHE_UMIDO := Color(0.88, 0.94, 1.0, 0.23)
var _partida := {}
var _juntas := {}
var _perfis := {}
var _fase := 1.0
var _iniciado := false

func _init() -> void:
	# Ambos os atlas têm grama opaca (G >= R) no exterior da terra.
	# A máscara usa o texel original, antes da modulação de luz do dia.
	var recorte := Shader.new()
	recorte.code = """
shader_type canvas_item;
uniform sampler2D perfil : filter_nearest, repeat_disable;
uniform bool borda = false;
uniform bool vertical = false;

bool grama(vec2 pos) {
	vec3 amostra = texture(perfil, pos).rgb;
	return amostra.g >= amostra.r;
}

void fragment() {
	vec3 fonte = texture(TEXTURE, UV).rgb;
	if (fonte.g >= fonte.r) { discard; }
	// A terra seca já chega ao limite de cada célula. Recortar só
	// o lado externo pelo perfil irregular do segundo atlas, mesmo
	// quando não regado. Luz no lábio e sombra no lado oposto.
	if (borda) {
		vec2 p = vertical ? UV.yx : UV;
		if (grama(p)) { discard; }
		vec2 passo = vec2(0.0, TEXTURE_PIXEL_SIZE.y);
		if (grama(p - passo)) { COLOR.rgb *= 1.22; }
		if (grama(p + passo)) { COLOR.rgb *= 0.74; }
	}
	// O próprio relevo da terra seca forma a crista e a sombra do sulco.
	// Não escurecer as linhas verticais do atlas úmido sobre ele.
	if (fonte.r > 0.45) {
		float relevo = smoothstep(0.45, 0.68, fonte.r);
		COLOR.rgb *= mix(0.77, 1.14, relevo);
	}
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = recorte
	material = mat
	# 3/12 e 5/10 são margens entre dois vizinhos, horizontais e verticais.
	# As outras juntas preservam os cantos nativos, inclusive 6 e 9.
	for chave in [3, 12, 5, 10]:
		var vertical: bool = chave == 5 or chave == 10
		var perfil := Art.tex(ATLAS[1] + Materiais.CHAVES[3 if chave in [3,5] else 12])
		if perfil != null:
			var margem := ShaderMaterial.new()
			margem.shader = recorte
			margem.set_shader_parameter("borda", true)
			margem.set_shader_parameter("vertical", vertical)
			margem.set_shader_parameter("perfil", perfil)
			_perfis[chave] = margem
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
	# A malha guarda os comandos de desenho de cada junta. Na rega de
	# uma célula só suas quatro junções precisam de transição.
	for v: Vector2i in _partida:
		_juntas[v].queue_redraw()
	_partida.clear()
	var proximos := mascaras(celulas)
	for v: Vector2i in vertices:
		if not proximos.has(v):
			var antiga: Node2D = _juntas[v]
			antiga.hide()
			antiga.queue_free()
			_juntas.erase(v)
	for v: Vector2i in proximos:
		var anterior: Vector2i = vertices.get(v, Vector2i.ZERO)
		if anterior == proximos[v]:
			continue
		var junta: Node2D = _juntas.get(v)
		if junta == null:
			junta = Node2D.new()
			junta.position = Vector2(v * T) - Vector2.ONE * (T / 2.0)
			junta.draw.connect(_desenhar_junta.bind(v))
			add_child(junta)
		_juntas[v] = junta
		junta.material = _perfis.get(proximos[v].x, material)
		if _iniciado:
			_partida[v] = anterior
		junta.queue_redraw()
	_fase = 1.0 if _partida.is_empty() else 0.0
	_iniciado = true
	_anterior = celulas.duplicate()
	vertices = proximos

func atualizar(dt: float) -> void:
	if _fase >= 1.0:
		return
	_fase = minf(1.0, _fase + dt / TRANSICAO)
	for v: Vector2i in _partida:
		_juntas[v].queue_redraw()
	if _fase >= 1.0:
		_partida.clear()

func _quadrante(camada: int, chave: int, junta: Node2D, recorte: Rect2, cor: Color) -> void:
	if chave == 0 or cor.a <= 0.0:
		return
	var tx := Art.tex(ATLAS[camada] + Materiais.CHAVES[chave])
	if tx != null:
		junta.draw_texture_rect_region(tx, recorte, recorte, cor)

func _desenhar_junta(v: Vector2i) -> void:
	var junta: Node2D = _juntas[v]
	var t := smoothstep(0.0, 1.0, _fase)
	var tamanho := Vector2.ONE * (T / 2.0)
	for camada in 2:
		var bits: Vector2i = vertices[v]
		var chave := bits[camada]
		if chave == 0:
			continue
		var antes: Vector2i = _partida.get(v, Vector2i.ZERO) if _fase < 1.0 else bits
		if antes == bits and chave == 15 and bits.y in [0, 15]:
			var tx := Art.tex(ATLAS[camada] + Materiais.CHAVES[chave])
			if tx != null:
				var cor := TERRA_UMIDA if bits.y == 15 else Color.WHITE
				junta.draw_texture(tx, Vector2.ZERO, DETALHE_UMIDO if camada == 1 else cor)
			continue
		# Recorte nativo de 8 px, limitado à célula que recebeu a ação.
		for i in 4:
			# A umidade decide se o detalhe existe neste quadrante. O
			# formato vem da terra, para que regar ao lado não redesenhe
			# a faixa já molhada nem a faça pulsar durante a transição.
			var atual := chave_canto(chave, i)
			if atual == 0:
				continue
			var anterior := chave_canto(antes[camada], i)
			if camada == 1:
				atual = chave_canto(bits.x, i)
				if anterior != 0:
					anterior = chave_canto(antes.x, i)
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
				_quadrante(camada, anterior, junta, recorte, velha)
				cor.a *= t
			_quadrante(camada, atual, junta, recorte, cor)
