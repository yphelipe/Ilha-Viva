extends SceneTree
## MM15-S | Compatibilidade do save com planta nova, sem ativar arte piloto.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Layout = preload("res://scripts/sim/layout.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const SalaSave = preload("res://scripts/sim/sala_save.gd")
var checks: int = 0
var falhas: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

## MM16-A: o mapa publicado tem o Teo SEPARADO em revisao 4. Fixtures: legado v9 (11x9 sem revisao) e piloto continuo (7x7, revisao 1).
func _publicado() -> Object:
	return Layout.carregar()

func _legado() -> Object:
	var l = Layout.carregar()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/pilotos/teo_legado_v9.json"))
	l.salas.teo = d.room.duplicate(true)
	for anexo in ["secagem","remendos","oficina","mercearia"]:
		l.salas[anexo].erase("revisao_planta")
		l.salas[anexo].erase("migracoes_planta")
	return l

func _rev1() -> Object:
	var l = Layout.carregar()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/pilotos/teo_continuo.json"))
	l.salas.teo = d.room.duplicate(true)
	for anexo in ["secagem","remendos","oficina","mercearia"]:
		l.salas[anexo].erase("revisao_planta")
		l.salas[anexo].erase("migracoes_planta")
	return l

func _celulas_piso(lay: Object) -> Array:
	var sd: Dictionary = lay.sala_dados("teo")
	var r: Array = []
	for y in range(int(sd.h)):
		for x in range(int(sd.w)):
			if not lay.sala_bloqueada(Vector2i(x,y),"teo"):
				r.append(Vector2i(x,y))
	return r

func _init() -> void:
	var antigo = FarmSim.new(_legado())
	var inicial: Dictionary = antigo.para_dict()
	check(inicial.versao == 9 and not inicial.has("revisoes_salas"), "layout legado escreve v9")
	var pub = FarmSim.new()
	check(pub.para_dict().versao == 10 and pub.para_dict().revisoes_salas == {"teo":4,"secagem":1,"remendos":1,"oficina":1,"mercearia":1}, "layout publicado (Teo separado) escreve v10 revisao 4")
	check(pub.lay.portal_continuo("teo").is_empty(), "publicado: Teo nao e continuo")
	var piloto = FarmSim.new(_rev1())
	check(piloto.para_dict().versao == 10 and piloto.para_dict().revisoes_salas == {"teo":1}, "piloto continuo escreve v10 revisao 1")
	check(pub.de_dict(inicial) == "" and pub.loc == "fazenda" and pub.pos == antigo.pos,"save exterior v9 preservado")
	var revisado: Dictionary = pub.para_dict()
	check(FarmSim.validar(revisado) == "", "v10 rev4 valido")
	# Downgrade e revisao futura: recusa antes de mutar.
	var legado = FarmSim.new(_legado())
	var antes: Dictionary = legado.para_dict()
	check(legado.de_dict(revisado) != "" and legado.para_dict() == antes,"recusa v10 num mapa legado antes de mutar")
	var p1 = FarmSim.new(_rev1())
	var antes1: Dictionary = p1.para_dict()
	check(p1.de_dict(revisado) != "" and p1.para_dict() == antes1,"recusa revisao futura (2 > 1) antes de mutar")
	# v9 -> rev 2: geometria identica, toda posicao de piso valida e MANTIDA.
	antigo.loc = "teo"
	antigo.gold = 743
	antigo.inv.milho = 7
	antigo.despensa.nabo = 3
	antigo.minute = 600.0
	antigo.vizinhos._ganha("teo",100)
	var n: int = 0
	for c in _celulas_piso(antigo.lay):
		antigo.pos = FarmSim._centro(c)
		var d: Dictionary = antigo.para_dict()
		var r = FarmSim.new(_publicado())
		check(r.de_dict(d) == "" and r.loc == "teo" and r._pe_livre(r.pos) and r.pos == antigo.pos, "v9->rev4 preserva posicao " + str(c))
		var salvo: Dictionary = r.para_dict()
		check(salvo.versao == 10 and salvo.revisoes_salas == {"teo":4,"secagem":1,"remendos":1,"oficina":1,"mercearia":1}, "v9->rev4 publica v10 rev4 " + str(c))
		var copia: Dictionary = salvo.duplicate(true)
		copia.erase("revisoes_salas")
		copia.versao = 9
		check(copia == d, "v9->rev4 preserva todos os demais campos " + str(c))
		var z = FarmSim.new(_publicado())
		check(z.de_dict(JSON.parse_string(JSON.stringify(salvo))) == "" and z.pos == r.pos and z.para_dict() == salvo, "rev4 reabre sem migrar de novo " + str(c))
		n += 1
	check(n >= 25,"varredura de todas as celulas legadas: %d" % n)
	# v10 rev 1 (piloto continuo 7x7) -> rev 2: TODA celula de piso da rev 1 cai em piso seguro e acessivel da planta nova.
	var fonte = FarmSim.new(_rev1())
	fonte.loc = "teo"
	fonte.gold = 311
	# "peixe" é categoria, nunca ID de produto. Comprove a recusa antes
	# de testar a mesma migração com uma espécie preservada integralmente.
	fonte.inv.peixe = 4
	var recusa = FarmSim.new(_publicado())
	var snapshot: Dictionary = recusa.para_dict()
	check(recusa.de_dict(fonte.para_dict()).begins_with("inventario invalido") and recusa.para_dict() == snapshot, "rev1 não descarta ID desconhecido")
	fonte.inv.erase("peixe")
	fonte.inv.carpa = 4
	var m: int = 0
	for c in _celulas_piso(fonte.lay):
		fonte.pos = FarmSim._centro(c)
		var d1: Dictionary = fonte.para_dict()
		var r = FarmSim.new(_publicado())
		check(r.de_dict(d1) == "" and r.loc == "teo" and r._pe_livre(r.pos) and not r.lay.sala_saida(r.celula(),"teo"), "rev1->rev4 piso seguro " + str(c))
		var salvo: Dictionary = r.para_dict()
		check(salvo.revisoes_salas == {"teo":4,"secagem":1,"remendos":1,"oficina":1,"mercearia":1}, "rev1->rev4 grava rev4 " + str(c))
		var copia: Dictionary = salvo.duplicate(true)
		copia.erase("revisoes_salas")
		copia.pos = d1.pos
		var base: Dictionary = d1.duplicate(true)
		base.erase("revisoes_salas")
		check(copia == base, "rev1->rev4 preserva demais campos " + str(c))
		var z = FarmSim.new(_publicado())
		check(z.de_dict(JSON.parse_string(JSON.stringify(salvo))) == "" and z.pos == r.pos and z.para_dict() == salvo, "rev1->rev4 reabre sem repetir " + str(c))
		m += 1
	check(m >= 16,"varredura de todas as celulas da rev 1: %d" % m)
	# Mapeamento funcional explicito (regioes da rev 1 -> piso novo), nunca um teleporte generico para o spawn.
	for caso in [[[4,2],[8,5]],[[5,3],[8,5]],[[2,2],[2,4]],[[3,1],[2,4]],[[2,4],[2,6]],[[3,5],[2,6]],[[5,5],[4,7]]]:
		fonte.pos = FarmSim._centro(Vector2i(caso[0][0],caso[0][1]))
		var r = FarmSim.new(_publicado())
		check(r.de_dict(fonte.para_dict()) == "" and r.celula() == Vector2i(caso[1][0],caso[1][1]),"zona funcional rev1 " + str(caso[0]) + " -> " + str(r.celula()))
	# Exterior com save rev 1: nada de posicao muda, so a revisao sobe.
	var ext1 = FarmSim.new(_rev1())
	ext1.pos = Vector2(500,300)
	var rext = FarmSim.new(_publicado())
	check(rext.de_dict(ext1.para_dict()) == "" and rext.loc == "fazenda" and rext.pos == ext1.pos and rext.para_dict().revisoes_salas == {"teo":4,"secagem":1,"remendos":1,"oficina":1,"mercearia":1}, "exterior rev1 preservado e sobe para rev4")
	var correto = FarmSim.new(_publicado())
	correto.loc = "teo"
	correto.pos = FarmSim._centro(Vector2i(2,5)) + Vector2(0.25,-0.5)
	var d10: Dictionary = correto.para_dict()
	var r10 = FarmSim.new(_publicado())
	check(r10.de_dict(d10) == "" and r10.pos == correto.pos,"preserva posicao subpixel da mesma revisao")
	# Publicacao real no disco: v9 legado, rev 1 e reabertura da rev 2.
	var caminho: String = "user://qa_mm16_sala_save.json"
	antigo.pos = FarmSim._centro(Vector2i(8,6))
	check(antigo.salvar(caminho), "grava v9 no disco")
	var disco = FarmSim.new(_publicado())
	check(disco.carregar(caminho) == "" and disco.celula() == Vector2i(8,6), "carrega e migra v9 do disco")
	check(disco.salvar(caminho), "publica v10 rev4 atomicamente")
	var reabre = FarmSim.new(_publicado())
	check(reabre.carregar(caminho) == "" and reabre.para_dict() == disco.para_dict(), "reabre v10 rev4 real")
	fonte.pos = FarmSim._centro(Vector2i(4,2))
	check(fonte.salvar(caminho), "grava rev1 no disco")
	var disco1 = FarmSim.new(_publicado())
	check(disco1.carregar(caminho) == "" and disco1.celula() == Vector2i(8,5), "carrega e migra rev1 do disco")
	check(disco1.salvar(caminho), "publica rev4 apos migrar a rev1")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	# Revisoes invalidas/desconhecidas: recusa sem mutar.
	var base2: Dictionary = r10.para_dict()
	for meta in [{},{"teo":5},{"teo":0},{"teo":2,"oficina":2},{"teo":1.5},{"teo":"1"},{"x":1},{"teo":-1},{"teo":2147483647}]:
		var ruim: Dictionary = d10.duplicate(true)
		ruim.revisoes_salas = meta
		check(r10.de_dict(ruim) != "" and r10.para_dict() == base2,"recusa revisao invalida/futura sem mutar " + str(meta))
	var ruim: Dictionary = d10.duplicate(true)
	ruim.erase("revisoes_salas")
	check(r10.de_dict(ruim) != "" and r10.para_dict() == base2,"recusa v10 sem metadados")
	ruim = d10.duplicate(true)
	ruim.pos = [48,52]
	check(r10.de_dict(ruim) != "" and r10.para_dict() == base2,"recusa posicao dentro do fogao (rev4)")
	ruim = inicial.duplicate(true)
	ruim.revisoes_salas = {"teo":2}
	check(FarmSim.validar(ruim) != "","recusa metadados ambiguos em v9")
	# Migracao sem destino seguro / ausente: recusa antes de mutar, para ambas as revisoes de origem.
	for origem in ["0","1"]:
		var invalida = FarmSim.new(_publicado())
		invalida.lay.salas.teo.migracoes_planta[origem].fallback = [0,0]
		var original: Dictionary = invalida.para_dict()
		var fonte_d: Dictionary = antigo.para_dict() if origem == "0" else fonte.para_dict()
		check(invalida.de_dict(fonte_d) != "" and invalida.para_dict() == original,"recusa migracao rev" + origem + " sem destino seguro antes de mutar")
		var ausente = FarmSim.new(_publicado())
		ausente.lay.salas.teo.migracoes_planta.erase(origem)
		var original2: Dictionary = ausente.para_dict()
		check(ausente.de_dict(fonte_d) != "" and ausente.para_dict() == original2,"recusa migracao rev" + origem + " ausente antes de mutar")
	print("SALA_SAVE checks=%d falhas=%d" % [checks,falhas])
	if falhas == 0:
		print("SALA_SAVE_OK")
	quit(0 if falhas == 0 else 1)
