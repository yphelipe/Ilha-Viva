extends SceneTree
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Audio = preload("res://scripts/audio/audio_manager.gd")
var s = Farm.new()
var falhas := 0

func exigir(ok: bool, msg: String) -> void:
	if not ok:
		push_error(msg)
		falhas += 1

func apontar(c: Vector2i, lado: String, ferramenta: String) -> void:
	s.loc = "fazenda"
	s.pos = Farm._centro(c)
	s.facing = lado
	s.tool_idx = Defs.TOOLS.find(ferramenta)
	exigir(s._pe_livre(s.pos),"Pés bloqueados em "+str(c))

func recarregar() -> void:
	var novo = Farm.new()
	var erro: String = novo.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))
	exigir(erro.is_empty(),erro)
	s = novo

func presente(id: String, sala: String, pe: Vector2i, item: String, qtd: int) -> void:
	var n := int(s.inv.get(item,0))
	s.conversar_com(id)
	exigir(int(s.inv.get(item,0))==n,"Sem prêmio remoto")
	s.loc = sala
	s.minute = 600
	s.pos = Farm._centro(pe)
	s.facing = "cima"
	s.conversar_com(id)
	exigir(int(s.inv.get(item,0))==n+qtd,"Presente "+id)
	recarregar()
	s.conversar_com(id)
	exigir(int(s.inv.get(item,0))==n+qtd,"Sem duplicar "+id)
	s.loc = "fazenda"

func _init() -> void:
	s.day = 68
	s.minute = 600
	s.clima = "sol"
	recarregar()
	for c in Farm.FOLHAS:
		apontar(c+Vector2i.UP if c.x == 16 else c+Vector2i.DOWN,"baixo" if c.x == 16 else "cima","mao")
		exigir(s.contexto().tipo == "folhas","Alvo "+str(c)+" "+str(s.contexto()))
		exigir(s.usar().ok and not s.folhas_em(c),"Coleta única")
		recarregar()
		exigir(not s.folhas_em(c),"Persistência do ponto")
	exigir(s.composto.residuos == 3,"Rendimento da rota")
	presente("lucia","mercearia",Vector2i(4,8),"semente_batata_doce",2)
	apontar(Vector2i(17,42),"cima","mao")
	var adulterado: Dictionary = s.para_dict()
	adulterado.progresso.stats.folhas_pomar = 69
	exigir(not Farm.new().de_dict(adulterado).is_empty(),"Data futura inválida")
	s.day += 4
	exigir(not s.folhas_em(s.alvo()),"Reposição precoce")
	s.day += 1
	s.composto.residuos = 12
	exigir(s.folhas_em(s.alvo()) and s.usar().motivo == "residuos_cheios" and s.folhas_em(s.alvo()),"Capacidade sem perda")
	var audio = Audio.new()
	audio.iniciar({},s.lay)
	for par in [[Vector2i(30,17),"cima",Vector2.UP],[Vector2i(108,10),"dir",Vector2.RIGHT]]:
		apontar(par[0],par[1],"mao")
		s.day = 84
		exigir(audio._dist_agua(s) == 1.0,"Som de água no outono")
		s.day = 85
		exigir(audio._dist_agua(s) > 2.0,"Som desligado no gelo")
		for ferramenta in ["mao","regador"]:
			apontar(par[0],par[1],ferramenta)
			s.water = 0
			var antes: Dictionary = s.para_dict()
			exigir(s.usar().motivo == "lago_congelado" and s.para_dict()==antes,"Gelo sem gasto "+ferramenta)
		for i in 12:
			s.mover(par[2],0.10)
		exigir(s.celula()==par[0],"Colisão no gelo")
		s.day = 113
		exigir(s.usar().ok and s.water>0 and audio._dist_agua(s)==1.0,"Degelo e som")
	audio.free()
	s.day = 91
	exigir(not s.folhas_em(Vector2i(16,21)),"Sem folhas no inverno")
	var margens := {}
	var gelo := 0
	for y in s.lay.h:
		for x in s.lay.w:
			var c := Vector2i(x,y)
			if s.lay.congela(c):
				gelo += 1
				continue
			var habitat: String = s.lay.habitat(c)
			if habitat.is_empty() or margens.has(habitat):
				continue
			for lado in ["cima","baixo"]:
				var pe := c + (Vector2i.DOWN if lado=="cima" else Vector2i.UP)
				if not s._pe_livre(Farm._centro(pe)):
					continue
				apontar(pe,lado,"mao")
				if s.contexto().tipo == "pescar" and s.contexto().ok:
					exigir(s.usar().ok,"Lançar em "+habitat)
					exigir(s.pescar_resolver(true).ok,"Captura em "+habitat)
					apontar(pe,lado,"regador")
					s.water = 0
					exigir(s.usar().ok and s.water>0,"Encher em "+habitat)
					margens[habitat] = pe
					break
	exigir(gelo == 111,"Bacias de 43 e 68 células")
	presente("bento","oficina",Vector2i(8,7),"madeira",4)
	s.day += 112
	exigir(s.Voltas.progresso(s).contains("0/3"),"Ano seguinte")
	print("Gelo ",gelo," margens ",margens)
	exigir(margens.size()==3,"Três habitats no inverno")
	print("ESTACOES_MUNDO_OK" if falhas==0 else "ESTACOES_MUNDO_FALHA")
	quit(1 if falhas else 0)
