extends RefCounted
## Fontes de luz do motor vinculadas a objetos da planta (não são sprites).
## Sem sombra projetada ou normal map nesta fatia: custo limitado por sala.
const Defs = preload("res://scripts/sim/defs.gd")
const ARQUIVO := "res://data/luzes_locais.json"
const LIMITE := 2

static func _num(v: Variant, lo: float, hi: float) -> bool:
	if not (v is int or v is float):
		return false
	return is_finite(float(v)) and float(v) >= lo and float(v) <= hi

static func ancora(lay: Object, sala: String, objeto: String, tipo: String) -> Variant:
	var sd: Dictionary = lay.sala_dados(sala)
	if sd.is_empty():
		return null
	for o in sd.get("objetos", []):
		if String(o.get("id", "")) != objeto:
			continue
		if String(o.get("tipo", "")) != tipo:
			return null
		var cells: Array = o.get("bloqueia", [])
		if cells.is_empty():
			return null
		var soma := Vector2.ZERO
		for xy in cells:
			var c := Vector2i(int(o.x) + int(xy[0]), int(o.y) + int(xy[1]))
			if c.x < 0 or c.y < 0 or c.x >= int(sd.w) or c.y >= int(sd.h):
				return null
			soma += (Vector2(c) + Vector2(0.5, 0.5)) * Defs.TILE
		return (soma / float(cells.size())).round()
	return null

static func validar(d: Variant, lay: Object = null) -> bool:
	if not d is Dictionary or d.get("schema", 0) != 1 or d.get("limite_visiveis") != LIMITE:
		return false
	if not d.get("fontes") is Array or d.fontes.size() > 32:
		return false
	var ids: Dictionary = {}
	var contagem: Dictionary = {}
	var objetos: Dictionary = {}
	for f in d.fontes:
		if not f is Dictionary:
			return false
		for k in ["id", "sala", "objeto", "tipo"]:
			if not f.get(k) is String or String(f[k]).is_empty():
				return false
		if ids.has(f.id) or not f.tipo in ["fogao", "lareira", "lampada"]:
			return false
		var chave: String = "%s/%s" % [f.sala, f.objeto]
		if objetos.has(chave) or (lay != null and ancora(lay, f.sala, f.objeto, f.tipo) == null):
			return false
		ids[f.id] = true
		objetos[chave] = true
		contagem[f.sala] = int(contagem.get(f.sala, 0)) + 1
		if int(contagem[f.sala]) > LIMITE:
			return false
		if not _num(f.get("raio"), 16, 64) or not _num(f.get("energia"), 0.01, 0.2):
			return false
		if not f.get("cor") is Array or f.cor.size() != 3:
			return false
		for n in f.cor:
			if not _num(n, 0, 1):
				return false
	return true

static func textura() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	g.colors = PackedColorArray([Color.WHITE, Color(0.48, 0.48, 0.48, 1), Color.BLACK])
	var t := GradientTexture2D.new()
	t.width = 128
	t.height = 128
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	return t

static func montar(pai: Node2D, lay: Object) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	if not validar(d):
		push_error("Luzes locais: catálogo ou âncora inválida")
		return {}
	var resultado: Dictionary = {}
	var tx: GradientTexture2D = textura()
	for f in d.fontes:
		# Plantas alternativas e reformas podem não conter o objeto: não criar luz fantasma.
		var pos: Variant = ancora(lay, f.sala, f.objeto, f.tipo)
		if pos == null:
			continue
		var l := PointLight2D.new()
		l.name = String(f.id)
		l.texture = tx
		l.texture_scale = float(f.raio) / 64.0
		l.position = Vector2(pos)
		l.color = Color(float(f.cor[0]), float(f.cor[1]), float(f.cor[2]))
		l.shadow_enabled = false
		l.enabled = false
		l.energy = 0.0
		pai.add_child(l)
		resultado[f.id] = {"no": l, "sala": String(f.sala), "energia": float(f.energia)}
	return resultado

static func intensidade(minuto: float) -> float:
	var t: float = fposmod(minuto, 1440.0) if is_finite(minuto) else 720.0
	return (1.0 - smoothstep(330.0, 480.0, t)) + smoothstep(1020.0, 1260.0, t)

static func atualizar(fontes: Dictionary, sala: String, exterior: bool, minuto: float) -> void:
	var f: float = intensidade(minuto)
	for id in fontes:
		var dados: Dictionary = fontes[id]
		var no: PointLight2D = dados.no
		var ativa: bool = not exterior and sala == dados.sala and f > 0.001
		no.enabled = ativa
		no.energy = float(dados.energia) * f if ativa else 0.0
