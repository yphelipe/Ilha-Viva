extends RefCounted
## MM15-R: montagem de interiores no mesmo canvas do exterior. Nunca cria
## arte substituta. O piso permanece atrás dos volumes; cada móvel/parede
## tem grupo atômico ordenado pelo apoio, não pela altura do sprite.
static func montar(portal: Dictionary, sala: Dictionary, raiz: Node2D, mundo: Node2D, carregar: Callable) -> Dictionary:
	if portal.is_empty() or not portal.pendencias.is_empty():
		return {}
	var spec: Dictionary = sala.get("arte_continua", {})
	var piso_id: String = String(spec.get("piso", ""))
	var pecas: Array = spec.get("pecas", [])
	if piso_id.is_empty() or pecas.is_empty():
		return {}
	var area: Vector2i = Vector2i(portal.projecao.size)
	var tx: Texture2D = carregar.call(piso_id)
	if tx == null or Vector2i(tx.get_size()) != area:
		return {}
	# Valida tudo antes de criar qualquer nó ou ocultar a fachada.
	var ids: Dictionary = {}
	var planos: Array = []
	var paredes: int = 0
	for q in pecas:
		if not q is Dictionary:
			return {}
		var id: String = String(q.get("id", ""))
		var arte: String = String(q.get("arte", ""))
		var papel: String = String(q.get("papel", ""))
		if id.is_empty() or arte.is_empty() or ids.has(id) or not papel in ["movel","parede"]:
			return {}
		if not _par_int(q.get("base", [])) or not _par_int(q.get("offset", [])) or not _par_int(q.get("tamanho", [])):
			return {}
		var base := Vector2i(int(q.base[0]), int(q.base[1]))
		var off := Vector2i(int(q.offset[0]), int(q.offset[1]))
		var tamanho := Vector2i(int(q.tamanho[0]), int(q.tamanho[1]))
		if base.x < 0 or base.y < 0 or base.x >= area.x or base.y > area.y or tamanho.x <= 0 or tamanho.y <= 0:
			return {}
		if not Rect2i(Vector2i.ZERO, area).encloses(Rect2i(base + off, tamanho)):
			return {}
		var img: Texture2D = carregar.call(arte)
		if img == null or Vector2i(img.get_size()) != tamanho:
			return {}
		ids[id] = papel
		if papel == "parede":
			paredes += 1
		planos.append({"id":id,"base":base,"offset":off,"tx":img})
	for o in sala.get("objetos", []):
		if String(ids.get(String(o.id), "")) != "movel":
			return {}
	if paredes < 2:
		return {}
	var piso := Sprite2D.new()
	piso.name = "PisoContinuo_" + String(portal.id)
	piso.texture = tx
	piso.centered = false
	piso.position = portal.origem
	piso.z_index = -9
	piso.visible = false
	raiz.add_child(piso)
	var nos: Array[Node2D] = []
	for plano in planos:
		var no := Node2D.new()
		no.name = "Interior_" + String(portal.id) + "_" + String(plano.id)
		no.position = Vector2(portal.origem) + Vector2(plano.base)
		no.y_sort_enabled = false
		no.visible = false
		var sp := Sprite2D.new()
		sp.texture = plano.tx
		sp.centered = false
		sp.position = Vector2(plano.offset)
		no.add_child(sp)
		mundo.add_child(no)
		nos.append(no)
	return {"portal":portal,"piso":piso,"pecas":nos}

static func exibir(lote: Dictionary, vis: bool) -> void:
	lote.piso.visible = vis
	for no in lote.pecas:
		no.visible = vis

static func _par_int(a: Variant) -> bool:
	if not a is Array or a.size() != 2:
		return false
	for n in a:
		if not (n is int or n is float) or not is_finite(float(n)) or float(n) != floorf(float(n)):
			return false
	return true
