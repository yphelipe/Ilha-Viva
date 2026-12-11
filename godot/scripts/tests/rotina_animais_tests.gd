extends SceneTree
## Rotinas climáticas, navegação real por pegada e estados consultáveis.
const F = preload("res://scripts/sim/farm_sim.gd")
const R = preload("res://scripts/sim/rotina_animais.gd")
const B = preload("res://scripts/sim/chicken_flock.gd")
const Z = preload("res://scripts/sim/rebanho.gd")
const P = preload("res://scripts/sim/pegada.gd")
const G = preload("res://scripts/sim/gado.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	check(R.aves(720,"sol",0) == "pasto" and R.aves(720,"chuva",0) == "chuva","aves respondem ao clima")
	check(R.aves(720,"neve",3) == "frio","neve interrompe atividade")
	check(R.aves(390,"sol",3) == "noite" and R.aves(390,"sol",0) == "pasto","inverno encurta atividade")
	check(R.aves(1500,"sol") == R.aves(60,"sol"),"relógio até 26h")
	check(R.zebus(750,"sol",1) == "calor" and R.zebus(750,"sol",0) == "pasto","descanso no calor do verão")
	check(R.zebus(720,"chuva",1) == "chuva" and R.zebus(1320,"sol",1) == "noite","chuva e noite são fases distintas")
	var s = F.new()
	var b = B.new(s.lay)
	check(b.sync(1),"uma ave cabe no terreiro")
	if b.birds.is_empty():
		quit(1)
		return
	var ave: Dictionary = b.birds[0]
	var home: Vector2 = B.centro(ave.home)
	var longe: Vector2 = home
	for c in b.cells:
		var p: Vector2 = B.centro(c)
		if b.pe_livre(p) and home.distance_to(p) > home.distance_to(longe):
			longe = p
	ave.pos = longe
	check(longe.distance_to(home) >= 16.0,"fixture em piso real, afastada do repouso")
	var ocupadas: Array = P.celulas(P.ave(home))
	var seguro: bool = true
	var andou: bool = false
	for i in range(100):
		var antes: Vector2 = ave.pos
		b.tick(0.1,720,"chuva",ocupadas,0)
		seguro = seguro and b.pe_livre(ave.pos) and not P.conflita(P.ave(ave.pos),ocupadas) and antes.distance_to(ave.pos) <= 2.0
	check(seguro and ave.pos.distance_to(home) > 0.01 and ave.fase == "chuva","destino ocupado não permite sobreposição ou teleporte")
	for i in range(1800):
		var antes: Vector2 = ave.pos
		b.tick(0.1,720,"chuva",[],0)
		andou = andou or antes.distance_to(ave.pos) > 0.01
		seguro = seguro and b.pe_livre(ave.pos) and antes.distance_to(ave.pos) <= 2.0
		if ave.estado == "descansando":
			break
	check(seguro and andou and ave.estado == "descansando" and ave.pos.distance_to(home) < 0.01,"liberar destino permite voltar andando")
	andou = false
	for i in range(300):
		var antes: Vector2 = ave.pos
		b.tick(0.1,720,"sol",[],0)
		andou = andou or antes.distance_to(ave.pos) > 0.01
	check(ave.fase == "pasto" and andou,"sol retoma circulação")
	var pe := Vector2(20,24)
	var humano: Rect2 = P.humano(Vector2(31,27))
	check(P.conflita(P.ave(pe),P.celulas(humano)) and b._livre_dinamico(pe,[],[humano]),"mesmo tile sem contato físico não congela ave")
	check(not b._livre_dinamico(pe,[],[P.humano(Vector2(26,27))]),"contato físico continua bloqueado")

	# Um proprietário isolado permite observar retorno físico sem a interferência
	# de outro animal, usando a mesma campina publicada (sem novo mapa).
	var rb = Z.new(s.lay,0)
	rb.sync_donos([{"id":0}])
	var a: Dictionary = rb.donos[0]
	check(bool(a.ativo) and not rb.pontos_descanso.is_empty(),"pontos de descanso derivados de árvores existentes")
	var partida: Vector2 = Vector2(Vector2i(70,21) * 16) + Vector2(8,8)
	check(rb.pe_livre(partida) and Vector2i(70,21) not in rb.pontos_descanso,"partida fora do repouso")
	a.pos = partida
	a.alvo = partida
	a.estado = "pastar"
	var jogador := Vector2(-9999,-9999)
	seguro = true
	andou = false
	for i in range(1200):
		var antes: Vector2 = a.pos
		rb.tick(0.1,750,jogador,[],"sol",1)
		andou = andou or antes.distance_to(a.pos) > 0.01
		seguro = seguro and bool(a.ativo) and rb.pe_livre(a.pos) and antes.distance_to(a.pos) <= 1.41
		if rb.estado_rotina(a) == "Descanso":
			break
	check(seguro and andou and rb.estado_rotina(a) == "Descanso","zebu busca repouso no calor por movimento real")
	check(a.has("alvo_descanso") and Vector2i(floori(a.pos.x/16),floori(a.pos.y/16)) in rb.pontos_descanso,"destino próximo de árvore e válido")
	var repouso: Vector2 = a.pos
	for i in range(100):
		rb.tick(0.1,750,jogador,[],"sol",1)
	check(a.pos == repouso and rb.quadro(a) == -1,"repouso não desliza nem toca animação de caminhada")
	rb.tick(0.1,600,jogador,[],"sol",1)
	check(a.fase == "pasto" and not a.has("alvo_descanso"),"fim do calor libera pasto e reserva")
	# Integração: FarmSim transmite clima/estação sem a UI dirigir animais.
	s.obras["celeiro"] = {"estado":"pronta","lote":"sul_a","pedido":1,"pronta":1}
	s.gado = [G.novo(0,s.day)]
	s._sincroniza_gado()
	s.minute = 720.0
	s.clima = "chuva"
	s.tick_mundo(0.1)
	check(s.bando.birds[0].fase == "chuva" and s.rebanho.donos[0].fase == "chuva","clima chega aos dois motores no tick real")
	check(s.status_aves()[0].rotina != "Pasto" and s.status_gado().animais[0].rotina != "Pasto","ficha consulta estado climático real")
	var salvo: Dictionary = s.para_dict()
	check(not salvo.has("fase") and not salvo.has("alvo_descanso"),"estado transitório de rota não altera save")
	print("ROTINA_ANIMAIS checks=%d falhas=%d" % [checks,falhas])
	if falhas == 0:
		print("ROTINA_ANIMAIS_OK")
	quit(0 if falhas == 0 else 1)
