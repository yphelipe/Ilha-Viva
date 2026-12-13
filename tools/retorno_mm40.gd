extends SceneTree
## Deslocamento só por passos. O início de cada cenário prepara lugar e calendário.
const F = preload("res://scripts/sim/farm_sim.gd")
const G = preload("res://scripts/sim/guia_mundo.gd")
var s := F.new()

func trilha(fim:Vector2i) -> void:
	var g := G.new()
	g.marcar(s,fim)
	for i in 200:
		if s.celula()==fim:
			print("CHEGADA ",fim," passos=",i)
			return
		var dica := g.indicar(s)
		var dir := Vector2i.ZERO
		for d in G.RUMOS:
			if dica.contains(" · "+G.RUMOS[d]+" · "):
				dir = d
				break
		for j in 8:
			s.tick_mundo(1.0/32)
			s.mover(Vector2(dir),1.0/32,64)
		assert(s.loc=="fazenda" and s._pe_livre(s.pos))
	push_error("Sem chegada a "+str(fim)+" em "+str(s.celula())+" "+g.indicar(s))
	quit(2)

func _init() -> void:
	s.day = 13
	s.minute = 720
	s.pos = F._centro(Vector2i(18,10))
	s.facing = "dir"
	s.tool_idx = 3
	assert(s.feira_aberta() and s.usar().ok)
	trilha(Vector2i(56,21))
	s.facing = "dir"
	assert(s.contexto().tipo=="conversar")
	var dados: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	s = F.new()
	assert(s.de_dict(dados)=="" and s.lay.porteira_aberta)
	trilha(Vector2i(18,10))
	s.facing = "dir"
	assert(s.usar().ok and not s.lay.porteira_aberta)
	trilha(Vector2i(20,10))
	trilha(Vector2i(18,10))
	for c in s.lay.CERCAS+[s.lay.PORTEIRA]:
		dados.progresso.stats.erase("porteira_aves")
		dados.pos = [c.x*16+8,c.y*16+14]
		var novo := F.new()
		assert(novo.de_dict(dados)=="" and novo._pe_livre(novo.pos) and novo.celula()!=c)
	print("RETORNO_MM40_OK")
	quit()
