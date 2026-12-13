extends RefCounted
## Toque curto no chão com a mão livre. Apenas deslocamento local:
## nunca atravessar automaticamente um portal, colher ou acionar um serviço.
const Passos = preload("res://scripts/sim/guia_mundo.gd")
var pontos: Array[Vector2] = []

## Quando um corpo ocupa o centro da célula, ainda pode haver uma saída
## pela faixa livre sob os pés. Verifica os dois trechos, sem mover o jogador.
static func trecho(s: Object, a: Vector2, b: Vector2, corpos: Array) -> bool:
	var d := b-a
	var n := maxi(1,ceili(maxf(absf(d.x),absf(d.y))))
	var anterior := a
	for i in range(1,n+1):
		var p := a.lerp(b,float(i)/n)
		if not s._pe_livre(Vector2(p.x,anterior.y),corpos) or not s._pe_livre(p,corpos):
			return false
		anterior = p
	return true

static func lateral(s: Object, v: Vector2i, corpos: Array) -> Variant:
	var c: Vector2i = s.celula()
	if s.loc!="fazenda" or not (v-c) in Passos.RUMOS or s.lay.bloqueada(v):
		return null
	var tipo := String(s.lay.gatilho(v).get("tipo",""))
	if tipo=="entrar_casa" or tipo.begins_with("sala:"):
		return null
	var fim: Vector2 = s._centro(v)
	var curva := Vector2(fim.x,s.pos.y) if c.y==v.y else Vector2(s.pos.x,fim.y)
	if trecho(s,s.pos,curva,corpos) and trecho(s,curva,fim,corpos):
		return curva
	return null

func planejar(s: Object, destino: Vector2i) -> void:
	pontos.clear()
	var inicio: Vector2i = s.celula()
	if inicio == destino or s.loc != "fazenda" or s.tool_name() != "mao":
		return
	var fila: Array[Vector2i] = [inicio]
	var pais := {inicio:inicio}
	var corpos: Array = s._corpos_exteriores()
	var guia := Passos.new()
	var saidas := {}
	if not trecho(s,s.pos,s._centro(inicio),corpos):
		# As primeiras arestas nascem na posição real, inclusive quando a
		# célula contém uma ave. Uma célula ocupada não vira passagem.
		fila.clear()
		for d: Vector2i in Passos.RUMOS:
			var v := inicio+d
			var curva: Variant = lateral(s,v,corpos)
			if curva != null:
				saidas[v] = curva
				pais[v] = inicio
				fila.append(v)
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
		if saidas.has(alvo):
			pontos.push_front(saidas[alvo])
			return
		alvo = pais[alvo]
	pontos.push_front(s._centro(inicio))

func direcao(pos: Vector2, dt: float) -> Vector2:
	while not pontos.is_empty() and pos.distance_to(pontos[0]) < 0.05:
		pontos.pop_front()
	if pontos.is_empty() or dt <= 0:
		return Vector2.ZERO
	return ((pontos[0]-pos)/(70.0*minf(dt,0.25))).limit_length()
