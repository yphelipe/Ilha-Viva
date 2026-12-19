extends RefCounted
## M10. Um ciclo de quatro apoios por zebu, tanto no pasto quanto no balcão.
## Todos os deslocamentos vêm do pé da simulação antes de arredondar. A câmera,
## o relógio e a velocidade pretendida não adiantam os cascos.
const Art := preload("res://scripts/art.gd")
const Sombra := preload("res://scripts/world/sombra.gd")
const Rebanho := preload("res://scripts/sim/rebanho.gd")
const ORIGEM := Vector2i(-24, -44)
const PASSADA := 10.0
const APOIO := 5.25
const BATER := [0.0, 2.5, 5.0, 7.5]
const PASTA := "animals/zebu_m10/Idle_rotations_"
## Região íntegra em cima, quatro recortes das patas abaixo da linha de junção.
## Cada recorte é [x inicial, x final exclusivo, x do centro do casco, último y opaco].
## Ordem de pouso 0, 1, 2, 3 = posterior e dianteiro de cada lado, defasados.
const VISTAS := {
	"east": {
		"linha":36, "sombra":Vector2(14,4), "cauda":Rect2(9,36,2,3), "ordem":[2,3,0,1],
		"pernas":[Vector4i(11,15,13,43),Vector4i(23,28,26,43),Vector4i(15,21,19,43),Vector4i(28,32,30,43)]
	},
	"south": {
		"linha":35, "sombra":Vector2(9,5), "cauda":Rect2(31,35,4,4), "ordem":[0,2,1,3],
		"pernas":[Vector4i(21,24,22,41),Vector4i(17,21,18,43),Vector4i(24,26,25,41),Vector4i(26,30,27,43)]
	},
	"north": {
		"linha":36, "sombra":Vector2(9,5), "cauda":Rect2(22,36,4,4), "ordem":[1,3,0,2],
		"pernas":[Vector4i(26,32,28,43),Vector4i(24,26,25,41),Vector4i(16,22,19,43),Vector4i(21,24,22,41)]
	},
}
var rumo := ""
var indice := -1
var andou := 0.0
var cascos: Array[Vector2i] = [Vector2i.ZERO,Vector2i.ZERO,Vector2i.ZERO,Vector2i.ZERO]
var apoios: Array[bool] = [true,true,true,true]
var _anterior := Vector2.ZERO
var _fase := 0.0
var _descanso := 0.0
var _virada := 0.0
var _esperam := [false,false,false,false]
var _inicio := [Vector2i.ZERO,Vector2i.ZERO,Vector2i.ZERO,Vector2i.ZERO]
var _marcas: Array[Vector2i] = [Vector2i.ZERO,Vector2i.ZERO,Vector2i.ZERO,Vector2i.ZERO]
var _pernas: Pernas
static var _icone: AtlasTexture

## Só blits de regiões não escaladas do mesmo PNG PixelLab. O pintor agrupa
## as faixas de igual desvio para preservar a articulação na grade de pixels.
class Pernas extends Node2D:
	var textura: Texture2D
	var vista: Dictionary
	var internas: Texture2D
	var linha: int
	var levantar := 0
	var cabeca := 0
	var perfil := false
	var desvios: Array[Vector2i] = [Vector2i.ZERO,Vector2i.ZERO,Vector2i.ZERO,Vector2i.ZERO]

	func _draw() -> void:
		if perfil:
			var testa := Rect2(30,0,18,linha)
			draw_texture_rect_region(textura,Rect2(testa.position+Vector2.UP*cabeca,testa.size),testa)
		var r: Rect2 = vista.cauda
		draw_texture_rect_region(textura,Rect2(r.position+Vector2.UP*levantar,r.size),r)
		for j in vista.ordem:
			var p: Vector4i = vista.pernas[j]
			# As dianteiras ficam atrás da cauda na vista norte. Ao avançar,
			# usar as duas patas internas inteiras do mesmo lote, vistas ao sul.
			var fonte := internas if internas != null and j in [1,3] else textura
			var d := desvios[j]
			var primeiro := linha - levantar - d.y
			# Manter o rabo inteiro acima das traseiras, mesmo no apoio longo.
			if internas != null and j in [0,2] and primeiro < linha:
				var quadril := Rect2(p.x, linha, p.y-p.x, linha-primeiro)
				draw_texture_rect_region(textura, Rect2(quadril.position + Vector2.UP*levantar, quadril.size), quadril)
				primeiro = linha
			var topo := primeiro
			var dx := 0
			for y in range(primeiro, p.w + 2):
				var u := clampf(float(y - primeiro + 1) / maxi(1, p.w - primeiro), 0.0, 1.0)
				var passo := roundi(d.x * u)
				if passo == dx and y <= p.w:
					continue
				var origem := Rect2(p.x, topo, p.y - p.x, y - topo)
				var alvo := Rect2(origem.position + Vector2(dx, d.y), origem.size)
				draw_texture_rect_region(fonte, alvo, origem)
				topo = y
				dx = passo

static func textura(d: String) -> Texture2D:
	return Art.tex(PASTA + ("east" if d == "west" else d))

static func icone() -> AtlasTexture:
	if _icone == null:
		_icone = AtlasTexture.new()
		_icone.atlas = textura("south")
		var im := _icone.atlas.get_image()
		if im.is_compressed():
			im.decompress()
		_icone.region = Rect2(im.get_used_rect())
	return _icone

func reiniciar() -> void:
	rumo = ""

func _orientar(sp: Sprite2D, sombra: Sombra, novo: String) -> void:
	rumo = novo
	var perfil := rumo in ["east","west"]
	var flip := rumo == "west"
	var vista: Dictionary = VISTAS["east" if perfil else rumo]
	sp.centered = false
	sp.position = ORIGEM + Vector2i(-2 if flip else 2, 0) if perfil else ORIGEM
	sp.texture = textura(rumo)
	sp.flip_h = flip
	if _pernas == null:
		_pernas = Pernas.new()
		_pernas.show_behind_parent = true
		sp.add_child(_pernas)
	_pernas.perfil = perfil
	_pernas.textura = sp.texture
	_pernas.vista = vista
	_pernas.internas = textura("south") if rumo == "north" else null
	_pernas.linha = vista.linha
	_pernas.position.x = sp.texture.get_width() if flip else 0
	_pernas.scale.x = -1 if flip else 1
	sombra.rx = vista.sombra.x
	sombra.ry = vista.sombra.y
	sombra.position.y = -1.0
	sombra.queue_redraw()
	_pernas.queue_redraw()

## Histerese no limite da diagonal. A inversão passa pela vista adjacente.
func _direcao(v: Vector2, olhar: String, dt: float) -> String:
	var d := olhar
	if not v.is_zero_approx():
		d = Rebanho.direcao_de(v, olhar)
		if absf(absf(v.x) - absf(v.y)) < 0.14:
			if rumo == ("east" if v.x > 0 else "west") or rumo == ("south" if v.y > 0 else "north"):
				d = rumo
	if _virada > 0:
		_virada = maxf(0.0, _virada - dt)
		if _virada > 0:
			return rumo
	if rumo != d:
		if d in ["west", "east"] and rumo in ["west", "east"]:
			_virada = 0.10
			return "north" if v.y < 0 else "south"
		if d in ["north", "south"] and rumo in ["north", "south"]:
			_virada = 0.10
			return "east" if v.x > 0 else "west"
	return d

func _caminhar(j: int, pos: Vector2, dir: Vector2, ganho: float, entrada: bool) -> Vector2i:
	var fase := fposmod(_fase - BATER[j], PASSADA)
	var d: Vector2i
	if fase < APOIO:
		# O casco pousa uma vez. A origem pode andar e a câmera pode
		# rolar, mas o ponto de apoio no mapa permanece até levantar.
		if entrada or not apoios[j] or ganho > fase + 0.0001:
			_marcas[j] = Vector2i((pos + dir * (0.5 * APOIO - fase)).round())
		apoios[j] = true
		d = _marcas[j] - Vector2i(pos.round())
	else:
		apoios[j] = false
		var t := (fase - APOIO) / (PASSADA - APOIO)
		var arco := dir * APOIO * (smoothstep(0.0, 1.0, t) - 0.5)
		arco.y -= (1.6 if _pernas.perfil else 0.8) * sin(PI * t)
		d = Vector2i(arco.round())
	if _pernas.perfil:
		d.y -= int(j >= 2)
		d.x += [-1,-1,0,1][j] * (-1 if rumo == "west" else 1)
	return d

## Na parada, pousar as patas suspensas e acomodar um par de cada vez.
## O ritmo do passo já está congelado e não é reiniciado na próxima saída.
func _assentar(j: int) -> Vector2i:
	var origem: Vector2i = _inicio[j]
	var atraso := 0.1 if _esperam[j] else 0.0
	var t := clampf((_descanso - atraso) / 0.1, 0.0, 1.0)
	if t == 0:
		return origem
	apoios[j] = t >= 1.0 or origem == Vector2i.ZERO
	if apoios[j]:
		return Vector2i.ZERO
	return Vector2i((Vector2(origem) * (1.0 - t) + Vector2.UP * sin(PI * t)).round())

func animar(sp: Sprite2D, sombra: Sombra, pos: Vector2, olhar: String, dt: float) -> void:
	var passo := pos - _anterior
	_anterior = pos
	var reinicio := rumo == "" or passo.length() > 1.0 + Rebanho.VEL_AFASTAR * dt
	if reinicio:
		passo = Vector2.ZERO
		andou = 0.0
		_virada = 0.0
	elif passo.is_zero_approx() and dt <= 0:
		return
	var move := not passo.is_zero_approx()
	var parado := indice == -1
	var dir := passo.normalized()
	var novo := olhar if reinicio else _direcao(dir, olhar, dt)
	var virou := novo != rumo
	if virou:
		_orientar(sp, sombra, novo)
	if not move and (virou or reinicio):
		_descanso = 0.20
	elif not move and not parado:
		_inicio.assign(_pernas.desvios)
		# Duas patas ficam plantadas até que as suspensas voltem a tocar.
		var fixas := 0
		for j in 4:
			_esperam[j] = apoios[j] and fixas < 2
			fixas += int(_esperam[j])
	elif not move and _descanso >= 0.20:
		return
	var ganho := passo.length()
	andou += ganho
	_fase = fposmod(andou, PASSADA)
	indice = floori(8.0 * _fase / PASSADA) if move else -1
	_descanso = 0.0 if move else _descanso + minf(dt,0.05)
	var articulada := move or _descanso < 0.20 or rumo == "north"
	# O focinho acompanha o peso com um único pixel de atraso em relação ao dorso.
	var levantar := int(move and fposmod(_fase, PASSADA * 0.5) >= 2.75)
	var cabeca := int(move and 1.25 < _fase and _fase < 6.25)
	var redesenhar := virou or _pernas.levantar != levantar or _pernas.cabeca != cabeca
	_pernas.cabeca = cabeca
	_pernas.levantar = levantar
	for j in 4:
		var p: Vector4i = _pernas.vista.pernas[j]
		var base := Vector2i(p.z, p.w)
		var d := _caminhar(j,pos,dir,ganho,parado or virou) if move else _assentar(j)
		if sp.flip_h:
			base.x = sp.texture.get_width() - 1 - base.x
			if move:
				d.x = -d.x
		cascos[j] = Vector2i(sp.position) + base + Vector2i(-d.x if sp.flip_h else d.x, d.y)
		if _pernas.desvios[j] != d:
			_pernas.desvios[j] = d
			redesenhar = true
	sp.offset.x = 18 if sp.flip_h and articulada else 0
	sp.region_enabled = articulada
	_pernas.visible = articulada
	if articulada and redesenhar:
		sp.region_rect = Rect2(0, levantar, 30 if _pernas.perfil else 48, _pernas.linha - levantar)
		_pernas.queue_redraw()
