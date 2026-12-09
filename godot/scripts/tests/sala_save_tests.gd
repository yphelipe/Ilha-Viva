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

## MM15-A: o mapa publicado agora e a planta continua (v10); o layout legado (sala 11x9, save v9) vem de fixture.
func _piloto() -> Object:
	return Layout.carregar()

func _legado() -> Object:
	var l = Layout.carregar()
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/pilotos/teo_legado_v9.json"))
	l.salas.teo = d.room.duplicate(true)
	return l

func _init() -> void:
	var antigo = FarmSim.new(_legado())
	var inicial: Dictionary = antigo.para_dict()
	check(inicial.versao == 9 and not inicial.has("revisoes_salas"), "layout legado escreve v9")
	check(FarmSim.new().para_dict().versao == 10, "layout publicado (Teo continuo) escreve v10")
	var piloto = FarmSim.new(_piloto())
	check(piloto.para_dict().versao == 10 and piloto.para_dict().revisoes_salas == {"teo":1}, "mapa revisionado escreve v10")
	check(piloto.de_dict(inicial) == "" and piloto.loc == "fazenda" and piloto.pos == antigo.pos,"save exterior v9 preservado")
	var revisado: Dictionary = piloto.para_dict()
	check(FarmSim.validar(revisado) == "", "v10 valido")
	var legado = FarmSim.new(_legado())
	var antes: Dictionary = legado.para_dict()
	check(legado.de_dict(revisado) != "" and legado.para_dict() == antes,"recusa downgrade antes de mutar")
	var n: int = 0
	antigo.loc = "teo"
	antigo.gold = 743
	antigo.inv.milho = 7
	antigo.despensa.nabo = 3
	antigo.minute = 600.0
	antigo.vizinhos._ganha("teo",100)
	var sd: Dictionary = antigo.lay.sala_dados("teo")
	for y in range(int(sd.h)):
		for x in range(int(sd.w)):
			var c := Vector2i(x,y)
			if antigo.lay.sala_bloqueada(c,"teo"):
				continue
			antigo.pos = FarmSim._centro(c)
			var d: Dictionary = antigo.para_dict()
			var r = FarmSim.new(_piloto())
			var resultado: String = r.de_dict(d)
			check(resultado == "" and r.loc == "teo" and r._pe_livre(r.pos) and not r.lay.sala_saida(r.celula(),"teo"), "migracao piso legado " + str(c))
			var salvo: Dictionary = r.para_dict()
			var copia: Dictionary = salvo.duplicate(true)
			copia.erase("revisoes_salas")
			copia.versao = 9
			copia.pos = d.pos
			check(copia == d, "migracao preserva todos os demais campos " + str(c))
			var z = FarmSim.new(_piloto())
			check(z.de_dict(JSON.parse_string(JSON.stringify(salvo))) == "" and z.pos == r.pos and z.para_dict() == salvo, "v10 reabre sem repetir migracao " + str(c))
			n += 1
	check(n >= 20,"varredura de todas as celulas legadas: %d" % n)
	# Mapeamento semântico explícito, não apenas jogar tudo no spawn.
	for caso in [[[2,4],[3,2]],[[8,4],[4,2]],[[8,6],[4,4]],[[4,7],[2,5]]]:
		antigo.pos = FarmSim._centro(Vector2i(caso[0][0],caso[0][1]))
		var r = FarmSim.new(_piloto())
		check(r.de_dict(antigo.para_dict()) == "" and r.celula() == Vector2i(caso[1][0],caso[1][1]),"zona funcional " + str(caso[0]))
	var correto = FarmSim.new(_piloto())
	correto.loc = "teo"
	correto.pos = FarmSim._centro(Vector2i(3,5)) + Vector2(0.25,-0.5)
	var d10: Dictionary = correto.para_dict()
	var r10 = FarmSim.new(_piloto())
	check(r10.de_dict(d10) == "" and r10.pos == correto.pos,"preserva posicao subpixel da mesma revisao")
	# Publicação real no disco, incluindo o save legado e a reabertura v10.
	var caminho: String = "user://qa_mm15_sala_save.json"
	antigo.pos = FarmSim._centro(Vector2i(8,6))
	check(antigo.salvar(caminho), "grava v9 no disco")
	var disco = FarmSim.new(_piloto())
	check(disco.carregar(caminho) == "" and disco.celula() == Vector2i(4,4), "carrega e migra v9 do disco")
	check(disco.salvar(caminho), "publica v10 atomicamente")
	var reabre = FarmSim.new(_piloto())
	check(reabre.carregar(caminho) == "" and reabre.para_dict() == disco.para_dict(), "reabre v10 real")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	var base: Dictionary = r10.para_dict()
	for meta in [{},{"teo":2},{"teo":1,"oficina":1},{"teo":1.5},{"teo":"1"},{"x":1},{"teo":-1}]:
		var ruim: Dictionary = d10.duplicate(true)
		ruim.revisoes_salas = meta
		check(r10.de_dict(ruim) != "" and r10.para_dict() == base,"recusa revisao invalida sem mutar " + str(meta))
	var ruim: Dictionary = d10.duplicate(true)
	ruim.erase("revisoes_salas")
	check(r10.de_dict(ruim) != "" and r10.para_dict() == base,"recusa v10 sem metadados")
	ruim = d10.duplicate(true)
	ruim.pos = [24,30]
	check(r10.de_dict(ruim) != "" and r10.para_dict() == base,"recusa posicao dentro do fogao")
	ruim = inicial.duplicate(true)
	ruim.revisoes_salas = {"teo":1}
	check(FarmSim.validar(ruim) != "","recusa metadados ambiguos em v9")
	var invalida = FarmSim.new(_piloto())
	invalida.lay.salas.teo.migracoes_planta["0"].fallback = [0,0]
	var original: Dictionary = invalida.para_dict()
	check(invalida.de_dict(antigo.para_dict()) != "" and invalida.para_dict() == original,"recusa migracao sem destino seguro antes de mutar")
	print("SALA_SAVE checks=%d falhas=%d" % [checks,falhas])
	if falhas == 0:
		print("SALA_SAVE_OK")
	quit(0 if falhas == 0 else 1)
