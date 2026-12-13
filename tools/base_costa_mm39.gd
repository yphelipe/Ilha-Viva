extends SceneTree
## Medição da malha exterior. Executar no projeto Godot, sem gravar partidas.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const C = preload("res://scripts/sim/capitulos_origem.gd")
const G = preload("res://scripts/sim/guia_mundo.gd")
const RANCHO := Vector2i(37, 51)
const POMAR := Vector2i(24, 53)

func _nova() -> RefCounted:
	var s := F.nova_carreira_configurada(P.criar("historia", "classico", true))
	var cenario := OS.get_environment("COSTA_MM40")
	if cenario in ["feira","chuva","aves","aberta"]:
		s.day = 13 if cenario=="feira" else 1
		s.minute = 675
		s.clima = "chuva" if cenario=="chuva" else "sol"
		s.clima_forcado = s.clima
		s.galinhas = 2
		s._reconstruir_bando()
		s.lay.porteira_aberta = cenario=="aberta"
		for i in 20:
			s.tick_mundo(0.05)
		assert(cenario!="feira" or s.feira_aberta())
	return s

func _caminhar(fim: Vector2i) -> int:
	var s := _nova()
	var guia := G.new()
	guia.marcar(s, fim)
	for n in range(320):
		var de: Vector2i = s.celula()
		if de == fim:
			return n
		var dica := guia.indicar(s)
		var dir := Vector2i.ZERO
		for d in G.RUMOS:
			if dica.contains(" · " + G.RUMOS[d] + " · "):
				dir = d
				break
		if dir == Vector2i.ZERO:
			printerr("Sem rumo em ", de, " para ", fim, " (", dica, ")")
			return -1
		for i in range(8):
			s.tick_mundo(1.0 / 32.0)
			s.mover(Vector2(dir), 1.0 / 32.0, 64.0)
		if s.loc != "fazenda" or s.celula() != de + dir or not s._pe_livre(s.pos):
			printerr("Parada em ", de, " para ", fim)
			return -1
	return -1

func _init() -> void:
	var s := _nova()
	var g := G.new()
	var inicio: Vector2i = s.celula()
	g.marcar(s, inicio)
	var agua := 0
	var solidos := 0
	var fora := 0
	var portas := 0
	for y in range(s.lay.h):
		for x in range(s.lay.w):
			var c := Vector2i(x, y)
			if s.lay.terreno(c) == "w":
				agua += 1
			elif s.lay.bloqueada(c):
				solidos += 1
			elif not g.distancias.has(c):
				fora += 1
				var acao: String = s.lay.gatilho(c).get("tipo", "")
				if acao == "entrar_casa" or acao.begins_with("sala:"):
					portas += 1
				else:
					print("livre_fora ", c, " piso=", s.lay.terreno(c), " gatilho=", acao)
	print("BASE_COSTA ", s.lay.w, "x", s.lay.h, " inicio=", inicio, " dia=", s.day,
		" clima=", s.clima, " conectadas=", g.distancias.size(), " agua=", agua,
		" solidos_secos=", solidos, " livres_fora_da_busca=", fora, " portas=", portas)
	var falhas := 0
	# Em 5b47f45 eram 4.044 células. As seis brechas sobre a água
	# antiga contam à parte das 16 linhas acrescentadas ao sul.
	if OS.get_environment("COSTA_MM40").is_empty():
		# Reindexar uma instância independente de 9cc7cee, retirando só
		# a bancada. Comparar os conjuntos, e não apenas os totais.
		var mm48 := _nova()
		var ultimo: Dictionary = mm48.lay.objects.pop_back()
		if ultimo.id != "triagem_pomar" or mm48.lay.objects.size() != 942:
			falhas += 1
		mm48.lay._indexar()
		var anterior := G.new()
		anterior.marcar(mm48,inicio)
		var bancada := [Vector2i(25,4),Vector2i(26,4)]
		for c in bancada:
			if s.lay.objeto_em(c)!="triagem_pomar" or not s.lay.bloqueada(c) or not anterior.distancias.has(c):
				falhas += 1
			if not g.distancias.has(c+Vector2i.DOWN):
				falhas += 1
		var solidos_antes := 0
		for y in range(s.lay.h):
			for x in range(s.lay.w):
				var cel := Vector2i(x,y)
				if mm48.lay.terreno(cel)!="w" and mm48.lay.bloqueada(cel):
					solidos_antes += 1
				if g.distancias.has(cel) != (anterior.distancias.has(cel) and cel not in bancada):
					falhas += 1
		print("MALHA_MM49 antes=",anterior.distancias.size()," depois=",g.distancias.size()," solidos=",solidos_antes,"->",solidos)
		if anterior.distancias.size()!=4693 or g.distancias.size()!=4691:
			falhas += 1
		if agua!=3660 or solidos_antes!=851 or solidos!=853:
			falhas += 1
		var costa := 0
		var feira := 0
		var redes := 0
		var primeiro_mar_mm47 := [39,77,77,80,82,83,84,83,80,78,78,79,79,71,70,0]
		var primeiro_mar_mm46 := [39,41,44,49,50,52,53,54,53,51,50,42,44,44,38,0]
		var pontes := 0
		for c in anterior.distancias:
			if c.y >= 56:
				if c.x >= primeiro_mar_mm47[c.y-56]:
					redes += 1
				elif c.x >= primeiro_mar_mm46[c.y-56]:
					feira += 1
				else:
					costa += 1
			elif (c.x == 37 and c.y >= 52) or (c.x == 24 and c.y >= 54):
				pontes += 1
		var antigas := anterior.distancias.size() - costa - pontes - feira - redes
		print("MALHA_MM45 antigas=", antigas, " pontes=", pontes, " costa=", costa)
		if antigas != 4044 or pontes != 6 or costa != 337 or fora != 12 or portas != 7:
			falhas += 1
		print("MALHA_MM47 anteriores=", antigas + pontes + costa, " feira=", feira)
		if antigas + pontes + costa != 4387 or feira != 212:
			falhas += 1
		print("MALHA_MM48 anteriores=", antigas + pontes + costa + feira, " redes=", redes)
		if antigas + pontes + costa + feira != 4599 or redes != 94:
			falhas += 1
		if agua + solidos + fora + g.distancias.size() != 128*72:
			falhas += 1
	var pontos := {"foz_diario": C.PONTOS[1].celula, "entrada_rancho": RANCHO, "entrada_pomar": POMAR}
	var referencia := {"foz_diario":63, "entrada_rancho":72, "entrada_pomar":61, "rancho":73, "foz":62, "pomar":50, "travessia":79, "viveiro":76, "entregas":82, "baixio":105, "banca_mares":115, "mesa_mares":121}
	for id in ["rancho", "foz", "pomar", "travessia", "viveiro", "entregas", "baixio", "banca_mares", "mesa_mares", "casa_redes"]:
		var xy: Array = s.lay.mundo.destinos[id]
		pontos[id] = Vector2i(xy[0], xy[1])
	for id in pontos:
		var fim: Vector2i = pontos[id]
		var volta := G.new()
		volta.marcar(s, fim)
		var passos := int(g.distancias.get(fim, -1))
		var marcha := _caminhar(fim)
		if OS.get_environment("COSTA_MM40").is_empty() and referencia.has(id) and referencia[id] != passos:
			falhas += 1
		if passos < 0 or passos != int(volta.distancias.get(inicio, -1)) or marcha < passos:
			falhas += 1
		print(id, " ", fim, " guia=", passos, " caminhada=", marcha)
	for par in [["rancho", RANCHO], ["pomar", POMAR], ["foz_diario", POMAR], ["entrada_pomar", RANCHO]]:
		var guia := G.new()
		guia.marcar(s, par[1])
		print(par[0], " ate ", par[1], " guia=", guia.distancias.get(pontos[par[0]], -1))
	for entrada in [RANCHO, POMAR]:
		for x in range(entrada.x - 1, entrada.x + 2):
			var borda := Vector2i(x, entrada.y)
			print("margem ", borda, " piso=", s.lay.terreno(borda), " objeto=", s.lay.objeto_em(borda),
				" livre=", g.distancias.has(borda), " agua_ao_sul=", s.lay.terreno(borda + Vector2i.DOWN) == "w")
		var agua_ate_borda := 0
		for y in range(entrada.y + 1, s.lay.h):
			if s.lay.terreno(Vector2i(entrada.x, y)) != "w":
				break
			agua_ate_borda += 1
		print("Sul de ", entrada, " agua_consecutiva=", agua_ate_borda)
	for c in [Vector2i(20, 51), Vector2i(20, 54), Vector2i(27, 51), Vector2i(33, 51), Vector2i(41, 47)]:
		print("referencia ", c, " piso=", s.lay.terreno(c), " objeto=", s.lay.objeto_em(c), " bloqueada=", s.lay.bloqueada(c))
	print("BASE_COSTA_FIM falhas=", falhas)
	quit(falhas)
