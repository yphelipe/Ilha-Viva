extends SceneTree
## Posições controladas para casos-limite. A marcha contínua é medida em
## rotas_oito_ilha.gd. Nenhuma escrita em slot pessoal.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/pistas_ilha.gd")
const HIPOTESES := [
	[3,Vector2i(102,10),"dir","madeira",2,1],
	[4,Vector2i(107,4),"cima","pedra",3,2],
	[7,Vector2i(123,65),"baixo","madeira",5,0],
]
var checks := 0
var falhas := 0

func conferir(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error(msg)

func caminhar(s: Object, fim: Vector2i, hz: int) -> bool:
	var alvo: Vector2 = F._centro(fim)
	var delta := Vector2(fim - s.celula()) * 16
	assert(delta.x == 0 or delta.y == 0)
	var dt := 1.0 / hz
	for passo in roundi(delta.length() * hz / 64):
		if not s.mover(delta.normalized(),dt,64.0) or not s._pe_livre(s.pos):
			return false
	return s.pos.distance_to(alvo) < 0.05

func pinguela(s: Object) -> void:
	# Da boca da gruta até à trilha a nordeste da mata e volta,
	# sem reiniciar a pose entre curvas e sem sair da área externa.
	for hz in [20,60]:
		s.pos = F._centro(Vector2i(107,4))
		for c in [Vector2i(107,5),Vector2i(116,5),Vector2i(116,3),
				Vector2i(116,5),Vector2i(107,5),Vector2i(107,4)]:
			conferir(caminhar(s,c,hz) and s.loc=="fazenda","Pinguela · %s a %d Hz" % [c,hz])
	for dir in [Vector2.UP,Vector2.DOWN]:
		s.pos = F._centro(Vector2i(112,5))
		for quadro in 20:
			s.mover(dir,0.05)
		conferir(s.celula()==Vector2i(112,5) and s._pe_livre(s.pos),"Não caminhar pela cascata ou pelo lago")

func carreira(modo: String, avatar: String) -> void:
	var s = F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.avatar = avatar
	s.loc = "fazenda"
	s.tool_idx = F.Defs.TOOLS.find("mao")
	s.minute = 600
	var slot := "user://prova_pistas_%s.json" % avatar
	for caso in HIPOTESES:
		var i: int = caso[0]
		var marco: String = P.MARCAS[i][0]
		s.pos = F._centro(caso[1])
		s.facing = caso[2]
		conferir(s._pe_livre(s.pos),marco+" · apoio válido")
		s.inv[caso[3]] = caso[4]
		var falta: String = P.pista(s,i)
		conferir(s.usar().get("texto","")==falta and not s.prog.stats.has(marco),marco+" · falta perícia ou vara")
		if i == P.CAIS:
			s.prog.stats.vara_entregue = 1
		else:
			s.xp.coleta = F.Defs.XP_NIVEL[caso[5]]
		s.inv[caso[3]] -= 1
		conferir(s.usar().get("texto","")==P.pista(s,i) and not s.prog.stats.has(marco),marco+" · falta uma unidade")
		s.inv[caso[3]] += 1
		if i == P.CAIS:
			s.minute = 720
			conferir(s.usar().get("texto","").contains("maré baixa") and not s.prog.stats.has(marco),"Cais · cheia")
			s.minute = 1080
		s.tool_idx = F.Defs.TOOLS.find("regador")
		conferir(not s.contexto().has("marca_ilha"),marco+" · só a mão")
		s.tool_idx = F.Defs.TOOLS.find("mao")
		var antes: Dictionary = s.inv.duplicate(true)
		var energia: int = s.energy
		var a: Dictionary = s.usar()
		conferir(a.get("marca_ilha","")==marco and a.ok and a.texto.begins_with("Pista registrada"),marco+" · primeira vez")
		var b: Dictionary = s.usar()
		conferir(b.ok and not b.texto.begins_with("Pista registrada") and s.prog.stats.get(marco)==1,marco+" · anotação única")
		conferir(antes==s.inv and energia==s.energy,marco+" · sem custo")
		conferir(s.salvar(slot),marco+" · salvar")
		var salvo: Vector2 = s.pos
		s = F.new()
		conferir(s.carregar(slot)=="" and s.pos==salvo and s.avatar==avatar,marco+" · reabrir")
		conferir(s.prog.stats.get(marco)==1 and P.pista(s,i).begins_with("Pista registrada"),marco+" · mapa")
		var ruim: Dictionary = s.para_dict()
		ruim.progresso.stats[marco] = 2
		conferir(F.validar(ruim)=="registro de trilha inválido",marco+" · rejeitar duplicata")
	for alvo in [[Vector2i(123,66),["esq","dir"],"Encaixes no cais"], [Vector2i(99,11),["dir"],"Clareira"], [Vector2i(104,11),["cima"],"Casca riscada"]]:
		s.pos = F._centro(alvo[0])
		for lado in alvo[1]:
			s.facing = lado
			conferir(s.contexto().rotulo==alvo[2],"Leitura da posição indicada no guia")
	s.pos = F._centro(Vector2i(123,66))
	s.facing = "baixo"
	for hora in [600,750]:
		s.minute = hora
		conferir(s.contexto().tipo=="pescar" and s.contexto().ok, "Borda navegável · pesca em cada maré")
	s.pos = F._centro(Vector2i(107,4))
	s.mover(Vector2.UP,0.4)
	conferir(s.celula()==Vector2i(107,4) and s._pe_livre(s.pos),"A gruta é um marco, sem passagem oculta")
	conferir(s.mover(Vector2.DOWN,0.25),"Saída livre na volta da serra")
	pinguela(s)
	# O acesso da pesca continua livre. Só o apoio sob a ravenala migra.
	for celula in [Vector2i(36,15),Vector2i(41,19),Vector2i(91,9),Vector2i(100,10),Vector2i(102,10),Vector2i(106,10)]:
		s.pos = F._centro(celula) + Vector2(1.5,-1.25)
		var pos_livre := F.new()
		conferir(s._pe_livre(s.pos) and pos_livre.de_dict(s.para_dict())=="" and pos_livre.pos==s.pos,"Preservar posição livre %s" % celula)
	for celula in [Vector2i(33,11),Vector2i(46,23),Vector2i(42,19),Vector2i(42,22),Vector2i(107,3),Vector2i(103,2),Vector2i(103,10),Vector2i(104,10),Vector2i(105,10),Vector2i(28,37),Vector2i(54,1),Vector2i(84,2),Vector2i(116,2),Vector2i(45,26),Vector2i(60,1)]:
		s.pos = F._centro(celula)
		var d: Dictionary = s.para_dict()
		var novo = F.new()
		conferir(novo.de_dict(d)=="" and novo._pe_livre(novo.pos) and novo.pos!=s.pos,"Apoio legado %s" % celula)
		conferir(novo.inv==s.inv and novo.prog.stats==s.prog.stats,"Preserva inventário e pistas")
		var repetido: Vector2 = novo.pos
		var outro = F.new()
		conferir(outro.de_dict(novo.para_dict())=="" and repetido==outro.pos,"Posição estável na segunda abertura")

func _init() -> void:
	carreira("historia","feminino")
	carreira("vida_livre","masculino")
	print("PISTAS_ILHA checks=",checks," falhas=",falhas)
	quit(0 if falhas==0 else 1)
