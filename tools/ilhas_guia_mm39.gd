extends SceneTree
## Procura locais isolados no guia e percorre a componente física local de cada um.
## Pegada real de 10 x 5, passos de 1 px, sem atores móveis. Não grava partida.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const G = preload("res://scripts/sim/guia_mundo.gd")

func _medir(s: Object, g: Object, c: Vector2i) -> void:
	var centro := Vector2i(s._centro(c))
	var fila: Array[Vector2i] = [centro]
	var vistos := {centro:true}
	var celulas := {}
	var i := 0
	print("CELULA ", c, " centro_livre=", s._pe_livre(Vector2(centro), []))
	for d in G.RUMOS:
		var viz: Vector2i = c + d
		var obj: String = s.lay.objeto_em(viz)
		print("  ", G.RUMOS[d], " ", viz, " terreno=", s.lay.terreno(viz), " objeto=", obj, " bloqueada=", s.lay.bloqueada(viz))
	if not s._pe_livre(Vector2(centro), []):
		return
	while i < fila.size() and i < 50000:
		var pos: Vector2i = fila[i]
		i += 1
		var cel := F.cell_of(Vector2(pos))
		celulas[cel] = true
		if g.distancias.has(cel) and Vector2i(s._centro(cel)) == pos:
			print("  CONEXAO com centro do guia ", cel)
			return
		for d in G.RUMOS:
			var v: Vector2i = pos + d
			if vistos.has(v):
				continue
			vistos[v] = true
			if s._pe_livre(Vector2(v), []):
				fila.append(v)
	print("  ", "ISOLADA" if i == fila.size() else "INCONCLUSIVO", " posicoes=", i, " celulas=", celulas.keys())

func _coleta(c: Vector2i) -> void:
	var s := F.nova_carreira_configurada(P.criar("historia", "classico", true))
	var g := G.new()
	g.marcar(s,s.lay.spawn)
	var alvo := c + Vector2i.RIGHT
	var obj: String = s.lay.objeto_em(alvo)
	if s.lay.recurso_de(obj).is_empty():
		return
	# Preparação local para testar a ação real a partir de uma célula alcançável.
	for face in s.Defs.DIRS:
		var de: Vector2i = alvo - s.Defs.DIRS[face]
		if not g.distancias.has(de) or not s._pe_livre(s._centro(de)):
			continue
		s.pos = s._centro(de)
		s.facing = face
		s.tool_idx = s.Defs.TOOLS.find("mao")
		var ctx: Dictionary = s.contexto()
		if ctx.get("recurso","") != obj:
			continue
		var resultado: Dictionary = s.usar()
		g.marcar(s, s.lay.spawn)
		print("  RETIRADA ", obj, " de=", de, " ok=", resultado.get("ok"), " passos_apos=", g.distancias.get(c,-1), " rebrota=", s.lay.recurso_de(obj).get("rebrota",0))
		return
	print("  SEM_ACESSO_AO_RECURSO ", obj)

func _init() -> void:
	var s := F.nova_carreira_configurada(P.criar("historia", "classico", true))
	var g := G.new()
	g.marcar(s, s.celula())
	var n := 0
	for y in range(s.lay.h):
		for x in range(s.lay.w):
			var c := Vector2i(x, y)
			if g.distancias.has(c) or s.lay.bloqueada(c):
				continue
			var acao: String = s.lay.gatilho(c).get("tipo", "")
			if acao == "entrar_casa" or acao.begins_with("sala:"):
				continue
			n += 1
			_medir(s, g, c)
			_coleta(c)
	print("ILHAS_GUIA total=", n)
	var ok := _regresso()
	print("REGRESSO_APOS_REBROTA ok=",ok)
	quit(0 if ok else 1)

func _regresso() -> bool:
	var s := F.nova_carreira_configurada(P.criar("historia", "classico", true))
	var g := G.new()
	var c := Vector2i(103, 29)
	var de := Vector2i(104, 28)
	var planta := Vector2i(104, 29)
	var id := "mb_aloe_227"
	g.marcar(s, s.lay.spawn)
	if not g.distancias.has(de) or g.distancias.has(c):
		return false
	# Preparação local. Entrada e saída imediatas usam o movimento do jogo.
	s.pos = s._centro(de)
	s.facing = "baixo"
	s.tool_idx = s.Defs.TOOLS.find("mao")
	if s.contexto().get("recurso", "") != id or not s.usar().ok:
		return false
	for passo in [[Vector2.DOWN, planta], [Vector2.LEFT, c], [Vector2.RIGHT, planta], [Vector2.UP, de]]:
		s.mover(passo[0], 0.25, 64.0)
		if s.celula() != passo[1]:
			return false
	if s.celula() != de:
		return false
	for n in 6:
		s.dormir(true)
	g.marcar(s, s.lay.spawn)
	if s.day != 7 or not g.distancias.has(c) or s.lay.bloqueada(planta):
		return false
	s.loc = "fazenda"
	s.pos = s._centro(de)
	for d in [Vector2.DOWN, Vector2.LEFT]:
		s.mover(d, 0.25, 64.0)
	if s.celula() != c:
		return false
	print("DIA_7 interior=", s.celula(), " guia=", g.distancias.get(c,-1))
	# Testar a virada tardia de dia com os pés no trecho isolado.
	s.dormir(true)
	g.marcar(s, s.lay.spawn)
	print("DIA_8 loc=", s.loc, " livre=", s._pe_livre(s.pos), " planta=", s.lay.objeto_em(planta), " guia=", g.distancias.get(c,-1))
	if s.day != 8 or s.loc != "casa" or not s._pe_livre(s.pos) or s.lay.objeto_em(planta) != id or g.distancias.has(c):
		return false
	s.loc = "fazenda"
	s.pos = s._centro(de)
	s.facing = "baixo"
	if not s.usar().ok:
		return false
	g.marcar(s, s.lay.spawn)
	print("REABERTA dia=", s.day, " guia=", g.distancias.get(c,-1))
	return g.distancias.has(c) and not s.lay.bloqueada(planta)
