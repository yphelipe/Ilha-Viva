extends RefCounted
## Toque curto no chão com a mão livre. Apenas deslocamento local:
## nunca atravessar automaticamente um portal, colher ou acionar um serviço.
const Passos = preload("res://scripts/sim/guia_mundo.gd")
var pontos: Array[Vector2] = []

func planejar(s: Object, destino: Vector2i) -> void:
	pontos.clear()
	var inicio: Vector2i = s.celula()
	if inicio == destino or s.loc != "fazenda" or s.tool_name() != "mao":
		return
	var fila: Array[Vector2i] = [inicio]
	var pais := {inicio:inicio}
	var corpos: Array = s._corpos_exteriores()
	var guia := Passos.new()
	var i := 0
	while i < fila.size() and i < 1024 and not pais.has(destino):
		var c := fila[i]
		i += 1
		for d: Vector2i in Passos.RUMOS:
			var v := c+d
			if pais.has(v) or s.lay.bloqueada(v) or not guia._livre(s,c,v,corpos):
				continue
			var tipo: String = s.lay.gatilho(v).get("tipo","")
			if tipo == "entrar_casa" or tipo.begins_with("sala:"):
				continue
			pais[v] = c
			fila.append(v)
	if not pais.has(destino):
		return
	var alvo := destino
	while alvo != inicio:
		pontos.push_front(s._centro(alvo))
		alvo = pais[alvo]
	pontos.push_front(s._centro(inicio))

func direcao(pos: Vector2, dt: float) -> Vector2:
	while not pontos.is_empty() and pos.distance_to(pontos[0]) < 0.05:
		pontos.pop_front()
	if pontos.is_empty() or dt <= 0:
		return Vector2.ZERO
	return ((pontos[0]-pos)/(70.0*minf(dt,0.25))).limit_length()
