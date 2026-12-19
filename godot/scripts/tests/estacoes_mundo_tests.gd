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

func primavera_verao() -> void:
	s.clima_forcado = "sol"
	apontar(Vector2i(8,12),"baixo","enxada")
	exigir(s.usar().ok,"Lavrar")
	s.tool_idx = 2
	exigir(s.usar().ok,"Semear")
	s.tool_idx = 3
	exigir(not s.usar().ok and not s.prog.stats.has("horta_colher"),"Colheita precoce")
	for i in 4:
		apontar(Vector2i(8,12),"baixo","regador")
		exigir(s.usar().ok,"Regar")
		s.dormir(false)
	apontar(Vector2i(8,12),"baixo","mao")
	exigir(s.usar().ok,"Colher")
	apontar(Vector2i(18,8),"cima","mao")
	s.ovos_prontos = 2
	exigir(s.usar().ok and s.Voltas.progresso(s).contains("3/3"),"Ovos")
	recarregar()
	s.loc = "mercearia"
	s.pos = Farm._centro(Vector2i(4,8))
	s.minute = 600
	s.inv.adubo = 2147483647
	s.conversar_com("lucia")
	exigir(not s.prog.stats.has("volta_horta"),"Prêmio pendente")
	s.inv.adubo = 0
	s.loc = "fazenda"
	presente("lucia","mercearia",Vector2i(4,8),"adubo",2)
	s.day = 31
	apontar(Vector2i(19,41),"cima","mao")
	exigir(s.usar().ok,"Pomar")
	apontar(Vector2i(93,27),"baixo","mao")
	exigir(s.usar().ok and s.pescar_resolver(true).ok,"Pesca no mar")
	apontar(Vector2i(54,19),"cima","mao")
	s.inv.tomate = 2
	s.inv.nabo = 1
	exigir(s.Mesa.servir(s,"lucia") and s.Voltas.progresso(s).contains("3/3"),"Sopa da praça")
	presente("bento","oficina",Vector2i(8,7),"pedra",3)
	var falso: Dictionary = s.para_dict()
	falso.progresso.stats.medida_praca = 31
	exigir(not Farm.new().de_dict(falso).is_empty(),"Sem torno adiantado")

func bancada() -> void:
	s.loc = "oficina"
	s.pos = Farm._centro(Vector2i(2,5))
	s.facing = "cima"
	s.minute = 1080
	exigir(s.contexto().tipo == "ler","Torno fechado")
	s.minute = 600
	exigir(s.usar().tipo == "medida","Medida no torno")
	recarregar()
	exigir(s.contexto().tipo == "ler" and s.Mesa.racoes(s) == 7,"Medida permanente")
	s.day = 113
	exigir(s.Voltas.progresso(s).contains("0/3") and s.Voltas.selos(s.prog.stats)==4,"Selos entre anos")
	s.conversar_com("bento")
	s.loc = "mercearia"
	s.pos = Farm._centro(Vector2i(4,8))
	s.conversar_com("lucia")
	var antes := int(s.inv.racao)
	for id in ["lucia","bento","teo"]:
		apontar(Vector2i(54,19),"cima","mao")
		for item in s.Mesa.R.receita(s.Mesa.MENU[id][0]).ing:
			s.inv[item] = 5
		exigir(s.Mesa.servir(s,id),"Trio "+id)
		s.day += 1
	exigir(s.inv.racao == antes+7,"Rendimento real do trio")
	recarregar()

func conferir_bacias(gelo: int) -> void:
	# Reconstrua a geometria publicada antes das trilhas em outra simulação.
	var anterior = Farm.new()
	preload("res://scripts/tests/malha_ilha.gd").reverter(anterior)
	var antes := {"riacho_mata": 0, "lagoa_fazenda": 0}
	var depois := antes.duplicate()
	var novas: Array[Vector2i] = []
	var removidas: Array[Vector2i] = []
	for y in s.lay.h:
		for x in s.lay.w:
			var c := Vector2i(x,y)
			var a: String = anterior.lay.corpo_agua(c).id if anterior.lay.congela(c) else ""
			var b: String = s.lay.corpo_agua(c).id if s.lay.congela(c) else ""
			if not a.is_empty():
				antes[a] += 1
			if not b.is_empty():
				depois[b] += 1
			if a == b:
				continue
			if a.is_empty() and b == "lagoa_fazenda":
				novas.append(c)
			elif b.is_empty() and a == "riacho_mata":
				removidas.append(c)
			else:
				exigir(false, "Mudança de bacia inesperada em " + str(c))
	exigir(antes == {"lagoa_fazenda": 43, "riacho_mata": 68}, "Bacias históricas de 43 e 68 células")
	exigir(novas == [Vector2i(36,13), Vector2i(37,13), Vector2i(38,13),
		Vector2i(41,13), Vector2i(41,14), Vector2i(41,15), Vector2i(41,16),
		Vector2i(41,17), Vector2i(42,17), Vector2i(42,18), Vector2i(42,19),
		Vector2i(43,19), Vector2i(42,22), Vector2i(43,22), Vector2i(42,23),
		Vector2i(43,23), Vector2i(42,24)], "Calha e canal da Praça do Poço")
	exigir(removidas == [Vector2i(111,5), Vector2i(112,5), Vector2i(113,5)], "Ponte da Serra")
	exigir(depois == {"lagoa_fazenda": 60, "riacho_mata": 65}, "Bacias da ilha")
	exigir(gelo == 125 and gelo == 111 + novas.size() - removidas.size(), "Gelo nas duas bacias")

func _init() -> void:
	primavera_verao()
	s.day = 68
	s.minute = 600
	s.clima = "sol"
	recarregar()
	var residuos := int(s.composto.residuos)
	for c in Farm.FOLHAS:
		apontar(c+Vector2i.UP if c.x == 16 else c+Vector2i.DOWN,"baixo" if c.x == 16 else "cima","mao")
		exigir(s.contexto().tipo == "folhas","Alvo "+str(c)+" "+str(s.contexto()))
		exigir(s.usar().ok and not s.folhas_em(c),"Coleta única")
		recarregar()
		exigir(not s.folhas_em(c),"Persistência do ponto")
	exigir(s.composto.residuos == residuos + 3,"Rendimento da rota")
	s.loc = "mercearia"
	s.pos = Farm._centro(Vector2i(4,8))
	s.facing = "cima"
	exigir(s.conversar_com("lucia").get("mesa",false) and not s.prog.stats.has("volta_folhas"),"Memória de verão antes do presente")
	s.loc = "fazenda"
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
	conferir_bacias(gelo)
	presente("bento","oficina",Vector2i(8,7),"madeira",4)
	bancada()
	s.day = 203
	exigir(s.Voltas.progresso(s).contains("0/3"),"Ano seguinte")
	print("Gelo ",gelo," margens ",margens)
	exigir(margens.size()==3,"Três habitats no inverno")
	print("ESTACOES_MUNDO_OK" if falhas==0 else "ESTACOES_MUNDO_FALHA")
	quit(1 if falhas else 0)
