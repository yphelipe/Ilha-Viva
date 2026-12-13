extends SceneTree
## MM57: prova do passeio real de Teo e da conquista social da Ponta.
const F = preload("res://scripts/sim/farm_sim.gd")
const Ponta = preload("res://scripts/sim/ponta_costa.gd")
const Agenda = preload("res://scripts/sim/agenda_npc.gd")
var checks := 0
var falhas := 0

func check(cond: bool, nome: String) -> void:
	checks += 1
	if not cond:
		falhas += 1
		push_error("PONTA_FALHA: " + nome)

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	var s = F.new()
	var regras: Dictionary = s.vizinhos.agendas
	check(regras.has("teo_ponta"), "agenda do Teo carregada")
	check(Agenda.selecionar(regras,"teo",7,"sol") == "teo_ponta", "visita programada")
	check(Agenda.selecionar(regras,"teo",7,"chuva") == "", "sem excursao com chuva")
	check(Agenda.selecionar(regras,"teo",91,"sol") == "teo_domingo_inverno", "inverno preservado")
	var metas := [Vector2i(102,60),Vector2i(110,56),Vector2i(110,65)]
	var porta: Vector2i = s.vizinhos._porta("teo")
	for m in metas:
		check(not s.lay.bloqueada(m), "parada livre: " + str(m))
		check(not s.vizinhos._bfs(porta,m).is_empty(), "caminho fisico desde a casa: " + str(m))
	s.day = 7
	s.clima = "sol"
	s.minute = 600.0
	# A prova usa a locomocao real, nao altera a posicao do NPC.
	var chegou := false
	for i in range(1400):
		s.vizinhos.tick(0.25,600.0,"sol",6,[],{},s.day)
		if s.vizinhos.presente("teo") and s.vizinhos.celula("teo") == metas[0] and not s.vizinhos.andando("teo"):
			chegou = true
			break
	check(chegou,"Teo alcanca a Ponta sem teleporte")
	if not chegou:
		print("PONTA_COSTA checks=%d falhas=%d" % [checks,falhas])
		quit(1)
		return
	check(s.vizinhos.estado.teo.tipo_rotina=="especial:teo_ponta","rotina costeira selecionada")
	var pe: Vector2i = s.vizinhos.celula("teo")
	var aproximou := false
	for op in [
		{"c":pe+Vector2i.DOWN,"facing":"cima"},
		{"c":pe+Vector2i.UP,"facing":"baixo"},
		{"c":pe+Vector2i.LEFT,"facing":"dir"},
		{"c":pe+Vector2i.RIGHT,"facing":"esq"}
	]:
		if s.lay.bloqueada(op.c):
			continue
		s.pos = F._centro(op.c)
		s.facing = op.facing
		if s._pe_livre(s.pos) and s._perto_do_morador("teo"):
			aproximou=true
			break
	check(aproximou,"jogador pode conversar de perto")
	if not aproximou:
		print("PONTA_COSTA checks=%d falhas=%d" % [checks,falhas])
		quit(1)
		return
	check(Ponta.conversar(s).contains("Faltam 3"),"Teo orienta a descoberta sem recompensa")
	check(not s.prog.stats.has(Ponta.CHAVE),"nao habilita conclusao antes da exploracao")
	for id in Ponta.NOTAS:
		s.prog.stats["memoria_lugar_"+id] = 6
	s.prog.stats["ler"] = 3
	check(Ponta.lidas(s.prog.stats)==3,"tres placas descobertas")
	var resposta: Dictionary=s.conversar_com("teo")
	check(resposta.get("ponta",false) and String(resposta.texto).contains("15 pontos"),"conversa conclui o encontro")
	check(int(s.prog.stats.get(Ponta.CHAVE,0))==7,"conquista grava data")
	var pontos: int=int(s.vizinhos.amizades.teo.pontos)
	resposta=s.conversar_com("teo")
	check(String(resposta.texto).contains("descansar"),"dialogo apos conclusao")
	check(int(s.vizinhos.amizades.teo.pontos)==pontos,"sem premio repetido")
	var salvamento: Dictionary=s.para_dict()
	check(F.validar(salvamento)=="","save novo e valido")
	var t=F.new()
	check(t.de_dict(salvamento)=="" and t.prog.stats.has(Ponta.CHAVE),"carrega a conquista em save")
	var registro: Dictionary=t.para_dict()
	var ruim:Dictionary=salvamento.duplicate(true)
	ruim.progresso.stats[Ponta.CHAVE]=s.day+1
	check(t.de_dict(ruim)!="" and t.para_dict()==registro,"data futura rejeitada sem mutacao")
	ruim=salvamento.duplicate(true)
	ruim.progresso.stats.erase("memoria_lugar_pc_placa_bosque")
	check(t.de_dict(ruim)!="" and t.para_dict()==registro,"premio sem as tres memórias e rejeitado")
	print("PONTA_COSTA checks=%d falhas=%d" % [checks,falhas])
	print("PONTA_COSTA_OK" if falhas==0 else "PONTA_COSTA_FALHA")
	quit(1 if falhas>0 else 0)
