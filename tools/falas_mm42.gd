extends SceneTree
## O cenário preparado fornece os recursos. Cada mudança passa pela ação do jogo.
const F = preload("res://scripts/sim/farm_sim.gd")
const M = preload("res://scripts/sim/moradores.gd")
const IDS := ["teo","lucia","bento"]
var unicas := {}

func preparar(s: Object, tema: String) -> void:
	s.tool_idx = F.Defs.TOOLS.find("mao")
	match tema:
		"porteira":
			s.pos = F._centro(Vector2i(18,10))
			s.facing = "dir"
			assert(s.usar().ok and s.lay.porteira_aberta)
		"pedra":
			s.pos = F._centro(Vector2i(30,17))
			s.facing = "esq"
			assert(s.usar().ok and not s.lay.ativo("pedra2"))
		"roca","irrigacao":
			s.gold = 5000
			s.ganha_xp("agricultura",2000)
			assert(s.comprar("mel_" + tema).ok)
			s.dormir(false)
			assert(s.prog.nivel_mel(tema) == 1)
		"cabana":
			s.day = 3
			s.gold = 500
			s.inv.madeira = 10
			s.inv.pedra = 6
			s.pos = F._centro(Vector2i(46,9))
			s.facing = "cima"
			assert(F.ObrasProp.encomendar(s,"reforma_cabana").ok)
			for noite in 3:
				s.dormir(false)
			assert(s.lay.ativo("cabana") and not s.lay.ativo("ruina"))
	s.clima = "sol"
	s.loc = "fazenda"

func conferir(tema: String) -> void:
	var s := F.new()
	preparar(s, tema)
	var ouro: int = s.gold
	var itens: Dictionary = s.inv.duplicate(true)
	for id in IDS:
		var fala: String = M.QUINTAL[tema][id]
		assert(fala.length() <= 78 and not unicas.has(fala))
		var primeira := s.conversar_com(id)
		assert(primeira.pontos == 20 and primeira.texto != fala)
		var retorno := s.conversar_com(id)
		assert(retorno.pontos == 0 and retorno.texto == fala, tema+" "+id+" "+str(retorno))
		assert(s.vizinhos.amizades[id].pontos == 20)
		unicas[fala] = true
	assert(s.gold == ouro and s.inv == itens)
	print("QUINTAL_OK ",tema)

func _init() -> void:
	for tema in M.QUINTAL:
		conferir(tema)
	assert(unicas.size() == 15)
	var s := F.new()
	for id in IDS:
		for i in 9:
			assert(not unicas.has(s.conversar_com(id).texto))
	preparar(s,"porteira")
	s.vizinhos.estado.teo.presente = true
	var feira := {"barracas":[{"dono":"teo","fala":"Barraca aberta."}]}
	for i in 6:
		var t: String = s.vizinhos.conversar("teo",1,0,"sol",feira).texto
		assert(not unicas.has(t))
		if i % 2 == 1:
			assert(t == "Barraca aberta.")
	s.inv.bolinho_bagre = 1
	assert("bolinhos de bagre" in s.conversar_com("bento").texto)
	s.day = 3
	assert("Voltas" in s.conversar_com("teo").texto)
	var t := F.new()
	preparar(t,"porteira")
	preparar(t,"pedra")
	assert(t.conversar_com("lucia").pontos == 20)
	assert(t.conversar_com("lucia").texto == M.QUINTAL.porteira.lucia)
	var salvo: Dictionary = JSON.parse_string(JSON.stringify(t.para_dict()))
	assert(t.de_dict(salvo) == "")
	for i in 2:
		assert(not unicas.has(t.conversar_com("lucia").texto))
	assert(t.conversar_com("lucia").texto == M.QUINTAL.pedra.lucia)
	t.pos = F._centro(Vector2i(18,10))
	t.facing = "dir"
	assert(t.usar().ok and not t.lay.porteira_aberta)
	for i in 9:
		assert(t.conversar_com("lucia").texto != M.QUINTAL.porteira.lucia)
	print("FALAS_MM42_OK ",unicas.size())
	quit()
