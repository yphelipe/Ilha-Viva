extends RefCounted
## Planejamento de decoração, independente do PNG e do renderer.
## Prova geométrica antes de liberar compras, móveis persistentes ou arte candidata.
## Área de instalação e células sólidas são máscaras explícitas da orientação escolhida.
const MAX_CELULAS := 64

static func _alcance(lay: Object, sala: String, inicio: Vector2i, bloqueios: Dictionary) -> Dictionary:
	var vistos: Dictionary = {}
	if bloqueios.has(inicio) or lay.sala_bloqueada(inicio, sala):
		return vistos
	var fila: Array[Vector2i] = [inicio]
	vistos[inicio] = true
	var i: int = 0
	while i < fila.size():
		var c: Vector2i = fila[i]
		i += 1
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var v: Vector2i = c + d
			if vistos.has(v) or bloqueios.has(v) or lay.sala_bloqueada(v, sala):
				continue
			vistos[v] = true
			fila.append(v)
	return vistos

static func _falha(motivo: String) -> Dictionary:
	return {"ok": false, "motivo": motivo}

## ocupacao_previa: áreas de outros móveis decoráveis; colisoes_previas: seus sólidos.
## Ambas usam coordenadas locais absolutas. Nenhuma alteração no estado atual.
static func planejar(lay: Object, sala: String, origem: Vector2i, area: Array, solidos: Array, ocupacao_previa: Array = [], colisoes_previas: Array = []) -> Dictionary:
	var sd: Dictionary = lay.sala_dados(sala)
	if sd.is_empty() or not sd.has("spawn") or not sd.has("saida"):
		return _falha("sala_invalida")
	if area.is_empty() or area.size() > MAX_CELULAS or solidos.size() > area.size():
		return _falha("mascara_invalida")
	var spawn := Vector2i(int(sd.spawn[0]), int(sd.spawn[1]))
	var ocupacao: Array[Vector2i] = []
	var colisao: Array[Vector2i] = []
	var relativo: Dictionary = {}
	for v in area:
		if not v is Vector2i or relativo.has(v):
			return _falha("mascara_invalida")
		relativo[v] = true
		var c: Vector2i = origem + v
		if c == spawn or lay.sala_saida(c, sala):
			return _falha("acesso_reservado")
		if lay.sala_bloqueada(c, sala) or c in ocupacao_previa or c in colisoes_previas:
			return _falha("espaco_ocupado")
		ocupacao.append(c)
	var vistos: Dictionary = {}
	for v in solidos:
		if not v is Vector2i or not relativo.has(v) or vistos.has(v):
			return _falha("mascara_solida_invalida")
		vistos[v] = true
		colisao.append(origem + v)
	var antes: Dictionary = {}
	for c in colisoes_previas:
		if not c is Vector2i:
			return _falha("estado_anterior_invalido")
		antes[c] = true
	var depois: Dictionary = antes.duplicate()
	for c in colisao:
		depois[c] = true
	var caminhos: Dictionary = _alcance(lay, sala, spawn, antes)
	var novos: Dictionary = _alcance(lay, sala, spawn, depois)
	for xy in sd.saida:
		var porta := Vector2i(int(xy[0]), int(xy[1]))
		if not novos.has(porta):
			return _falha("saida_bloqueada")
	# Não cortar corredor que já servia aos móveis/locais existentes.
	# Regra conservadora: pode ocupar um piso, mas não isolar outros pisos livres.
	for c in caminhos:
		if not depois.has(c) and not novos.has(c):
			return _falha("circulacao_bloqueada")
	return {"ok": true, "motivo": "", "ocupacao": ocupacao, "colisao": colisao}
