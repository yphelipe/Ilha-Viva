extends RefCounted
## MM15-S | Save de salas revisionadas. Não conhece renderer, relógio ou inventário.
## Migração deliberada por região funcional, nunca escala posição de sprite.
const Defs = preload("res://scripts/sim/defs.gd")

static func revisoes(lay: Object) -> Dictionary:
	var r: Dictionary = {}
	var ids: Array = ["casa"]
	ids.append_array(lay.salas.keys())
	for id in ids:
		var sd: Dictionary = lay.sala_dados(String(id))
		var v: int = int(sd.get("revisao_planta", 0))
		if v > 0:
			r[String(id)] = v
	return r

static func registrar(lay: Object, d: Dictionary) -> void:
	var r: Dictionary = revisoes(lay)
	if not r.is_empty():
		d.versao = Defs.SAVE_VERSION_PLANTAS
		d.revisoes_salas = r

static func _inteiro(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v) == floorf(float(v))

static func validar_metadados(d: Dictionary) -> String:
	if int(d.versao) < Defs.SAVE_VERSION_PLANTAS:
		return "revisoes_salas em versao antiga" if d.has("revisoes_salas") else ""
	var r: Variant = d.get("revisoes_salas", null)
	if not r is Dictionary or r.is_empty():
		return "revisoes_salas ausentes ou invalidas"
	for id in r:
		if not id is String or not (id == "casa" or id in Defs.SALAS_EXTRAS):
			return "sala de revisao desconhecida"
		var v: Variant = r[id]
		if not _inteiro(v) or float(v) < 1.0 or float(v) > 2147483647.0:
			return "revisao de planta invalida"
	return ""

static func _celula(p: Vector2) -> Vector2i:
	return Vector2i(int(floorf(p.x / Defs.TILE)), int(floorf((p.y - 1.0) / Defs.TILE)))

static func _centro(c: Vector2i) -> Vector2:
	return Vector2(c * Defs.TILE) + Vector2(Defs.TILE * 0.5, Defs.TILE - 2)

static func _pe_livre(lay: Object, loc: String, p: Vector2) -> bool:
	var sd: Dictionary = lay.sala_dados(loc)
	if sd.is_empty() or p.x < 0 or p.y < 0 or p.x > float(sd.w) * Defs.TILE or p.y > float(sd.h) * Defs.TILE + 1.0:
		return false
	var c: Vector2i = _celula(p)
	if lay.sala_bloqueada(c, loc):
		return false
	for dx in [-5.0, 4.99]:
		for dy in [-5.0, -0.01]:
			var q: Vector2i = _celula(p + Vector2(dx, dy + 1.0))
			if lay.sala_bloqueada(q, loc):
				var fora: Vector2i = lay.exterior_da_soleira(loc, q)
				if fora.x < 0 or lay.bloqueada(fora):
					return false
	return true

static func _destino_seguro(lay: Object, loc: String, xy: Variant) -> bool:
	if not xy is Array or xy.size() != 2 or not _inteiro(xy[0]) or not _inteiro(xy[1]):
		return false
	var sd: Dictionary = lay.sala_dados(loc)
	if float(xy[0]) < 0 or float(xy[1]) < 0 or float(xy[0]) >= float(sd.w) or float(xy[1]) >= float(sd.h):
		return false
	var c := Vector2i(int(xy[0]), int(xy[1]))
	if lay.sala_saida(c,loc) or not _pe_livre(lay,loc,_centro(c)):
		return false
	# Garante caminho real até uma saída, mesmo se houver piso livre isolado.
	var vistos: Dictionary = {c:true}
	var fila: Array[Vector2i] = [c]
	var i: int = 0
	while i < fila.size():
		var de: Vector2i = fila[i]
		i += 1
		if lay.sala_saida(de,loc):
			return true
		for dir in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var v: Vector2i = de + dir
			if not vistos.has(v) and not lay.sala_bloqueada(v,loc):
				vistos[v] = true
				fila.append(v)
	return false

static func preparar(lay: Object, d: Dictionary) -> Dictionary:
	var atual: Dictionary = revisoes(lay)
	var loc: String = String(d.loc)
	var posicao := Vector2(float(d.pos[0]),float(d.pos[1]))
	if int(d.versao) == Defs.SAVE_VERSION_PLANTAS:
		var salvas: Dictionary = d.revisoes_salas
		if salvas.size() != atual.size():
			return {"erro":"plantas do save incompativeis com este mapa"}
		for id in salvas:
			if not atual.has(id) or int(salvas[id]) != int(atual[id]):
				return {"erro":"revisao de planta incompativel: " + String(id)}
		if atual.has(loc) and not _pe_livre(lay,loc,posicao):
			return {"erro":"posicao invalida na planta revisada"}
		return {"erro":"","pos":posicao}
	# O mapa atual sem revisão mantém v9 e não muda nenhuma posição legada.
	if not atual.has(loc):
		return {"erro":"","pos":posicao}
	var sd: Dictionary = lay.sala_dados(loc)
	var migracao: Dictionary = sd.get("migracoes_planta",{}).get("0",{})
	var fallback: Variant = migracao.get("fallback",[])
	if not _destino_seguro(lay,loc,fallback):
		return {"erro":"planta sem migracao legada segura: " + loc}
	var alvo: Array = fallback
	var anterior: Vector2i = _celula(posicao)
	for zona in migracao.get("zonas",[]):
		if not zona is Dictionary:
			return {"erro":"zona de migracao invalida"}
		var rect: Variant = zona.get("rect",[])
		if not rect is Array or rect.size() != 4 or not _destino_seguro(lay,loc,zona.get("destino",[])):
			return {"erro":"zona de migracao invalida"}
		for n in rect:
			if not _inteiro(n):
				return {"erro":"retangulo de migracao invalido"}
		if int(rect[0]) > int(rect[2]) or int(rect[1]) > int(rect[3]):
			return {"erro":"retangulo de migracao invertido"}
		if anterior.x >= int(rect[0]) and anterior.x <= int(rect[2]) and anterior.y >= int(rect[1]) and anterior.y <= int(rect[3]):
			alvo = zona.destino
	return {"erro":"","pos":_centro(Vector2i(int(alvo[0]),int(alvo[1])))}
