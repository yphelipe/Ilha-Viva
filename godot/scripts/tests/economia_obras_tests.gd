extends SceneTree
## MM17: regressões do bot empreendedor. Sem injeção de recursos nas
## partidas comparativas; fixture isolada somente para exercitar a política.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const Bot = preload("res://scripts/tests/bot_jogador.gd")
const Emp = preload("res://scripts/tests/bot_empreendedor.gd")
const Obras = preload("res://scripts/sim/obras_prop.gd")
var falhas: int = 0
var checks: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, m: String) -> void:
	checks+=1
	if not ok:
		falhas+=1
		push_error("FALHA: "+m)

func novo():
	return FarmSim.nova_carreira_configurada(Perfis.criar("vida_livre","classico",true))

func rodar() -> void:
	# Política vazia não pode mudar uma trajetória histórica.
	var a = novo()
	var b = novo()
	var ba = Bot.new(a,true,true)
	var bb = Emp.new(b,true,true)
	for i in range(28):
		ba.dia()
		bb.dia()
		check(a.para_dict()==b.para_dict(),"baseline sem obras dia "+str(i+1))
	# Fixture de recursos só para garantir que a política percorra todas
	# as operações; as partidas de longo prazo abaixo começam do zero.
	var s = novo()
	s.day=8
	s.gold=5000
	s.inv.madeira=40
	s.inv.pedra=30
	var e = Emp.new(s,false,true)
	e.alvos.append("reforma_cabana")
	e.alvos.append("estufa")
	e._planejar_obras()
	check(Obras.em_andamento(s.obras,"reforma_cabana") and s.gold==4520,"ordem física da reforma, cobrança única")
	e._planejar_obras()
	check(Obras.em_andamento(s.obras,"estufa") and s.gold==3120,"ordem física de estufa em lote válido")
	check(int(s.inv.madeira)==12 and int(s.inv.pedra)==14,"materiais consumidos pelas obras")
	for i in range(5):
		s.dormir(false)
	check(Obras.pronta(s.obras,"reforma_cabana") and Obras.pronta(s.obras,"estufa"),"prazos reais das obras")
	s.inv.milho=6
	s.inv.semente_abobora=6
	s.inv.semente_mandioca=6
	s.inv.semente_tomate=6
	s.inv.semente_nabo=12
	e.gasto=0.0
	e._operar_obras()
	check(e.indicadores.lotes_processados>0 and s.beneficio.size()>0,"beneficiamento usa matéria-prima real")
	check(e.indicadores.vasos_plantados>0 and s.estufa.size()>0,"estufa usa sementes reais")
	check(s.loc=="fazenda" and e.indicadores.falhas_rotas==0,"entrada, operação e saída física da estufa")
	var d: Dictionary = s.para_dict()
	var r = novo()
	check(r.de_dict(d)=="" and r.para_dict()==d,"save preserva filas, vasos e obras")
	for i in range(8):
		s.dormir(false)
	e.gasto=0.0
	e._operar_obras()
	check(e.indicadores.processados_recolhidos>0 and e.indicadores.vasos_colhidos>0,"produtos e cultivos recolhidos")
	check(s.loc=="fazenda" and e.indicadores.falhas_rotas==0,"retorno após colheita")
	# Materiais só são comprados quando há orçamento para obra e reserva.
	var pobre = novo()
	pobre.day=3
	var ep = Emp.new(pobre,false,true)
	ep.alvos.append("reforma_cabana")
	var antes: Dictionary = pobre.para_dict()
	ep._planejar_obras()
	check(pobre.para_dict()==antes,"sem recursos não compra material às cegas")
	# Candidatos comparáveis, uma estação e inverno: não impor lucro
	# desejado à hipótese. Reportar o resultado e preservar invariantes.
	for politica in ["base","beneficio","estufa","ambos"]:
		var f = novo()
		var bot = Emp.new(f,true,true)
		bot.diversificado=true
		bot.acerto=0.7
		if politica in ["beneficio","ambos"]:
			bot.alvos.append("reforma_cabana")
		if politica in ["estufa","ambos"]:
			bot.alvos.append("estufa")
		for i in range(112):
			bot.dia()
			if f.loc!="fazenda" or bot.indicadores.falhas_rotas!=0:
				check(false,"rota de serviço "+politica+" dia "+str(i+1))
				break
			if i in [6,27,111]:
				check(f.gold>=0 and FarmSim.validar(f.para_dict())=="","economia e save "+politica+" dia "+str(i+1))
				print("ECONOMIA_OBRAS "+JSON.stringify({"politica":politica,"dia":f.day,"ouro":f.gold,"obras":f.obras,"stats":f.prog.stats,"indicadores":bot.indicadores}))
		check(f.day==113,"ano simulado "+politica)
	print("ECONOMIA_OBRAS checks=%d falhas=%d" % [checks,falhas])
	if falhas==0:
		print("ECONOMIA_OBRAS_OK")
	quit(1 if falhas else 0)
