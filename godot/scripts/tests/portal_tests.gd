extends SceneTree
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Layout = preload("res://scripts/sim/layout.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool, m: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	var s = FarmSim.new()
	for id in ["casa", "mercearia", "teo", "oficina"]:
		var p: Dictionary = s.lay.portal_sala(id)
		check(not p.is_empty(), id + ": portal registrado")
		if p.is_empty():
			continue
		check(Layout.portal_para_mundo(p, p.ancora_interna) == p.ancora_externa, id + ": soleiras alinhadas pelo centro")
		var pos: Vector2 = FarmSim._centro(p.entrada)
		check(Layout.portal_para_sala(p, Layout.portal_para_mundo(p, pos)) == pos, id + ": inversa exata")
		check(Layout.portal_para_mundo(p, pos + Vector2(16, 0)) - Layout.portal_para_mundo(p, pos) == Vector2(16, 0), id + ": escala nativa")
		print("PORTAL ", id, " envelope=", p.envelope.size, " interior=", p.projecao.size, " pendencias=", p.pendencias)
		check("sala_excede_envelope" in p.pendencias, id + ": incompatibilidade atual registrada")
		for porta in p.portas:
			var a = FarmSim.new()
			a.minute = 600.0
			a.pos = FarmSim._centro(porta + Vector2i.DOWN)
			check(a._pe_livre(a.pos), id + ": acesso externo " + str(porta))
			for i in range(180):
				a.mover(Vector2.UP, 0.02)
				if a.loc != "fazenda":
					break
			check(a.loc == id and a.celula() == p.entrada, id + ": entrada por movimento " + str(porta))
			check(a.log.count("entrou_" + id) == 1, id + ": evento unico")
		for saida in p.saidas:
			var b = FarmSim.new()
			b.minute = 600.0
			b.loc = id
			b.pos = FarmSim._centro(saida + Vector2i.UP)
			check(b._pe_livre(b.pos), id + ": acesso interno " + str(saida))
			for i in range(180):
				b.mover(Vector2.DOWN, 0.02)
				if b.loc == "fazenda":
					break
			check(b.loc == "fazenda" and b.celula() == p.retorno and b._pe_livre(b.pos), id + ": saida por movimento " + str(saida))
			check(b.log.count("saiu_" + id) == 1, id + ": evento unico de saida")
	# Não basta a porta ser livre: um corpo pode ocupar o destino da troca.
	var ob = FarmSim.new()
	var p_ob: Dictionary = ob.lay.portal_sala("casa")
	ob.loc = "casa"
	ob.pos = FarmSim._centro(p_ob.saidas[0] + Vector2i.UP)
	var bento: Dictionary = ob.vizinhos.estado.bento
	bento.presente = true
	bento.pos = FarmSim._centro(p_ob.retorno)
	for i in range(80):
		ob.mover(Vector2.DOWN, 0.02)
	check(ob.loc == "casa" and ob._pe_livre(ob.pos) and ob.log.count("saiu_casa") == 0, "saída ocupada mantém jogador seguro dentro da casa")
	bento.presente = false
	for i in range(80):
		ob.mover(Vector2.DOWN, 0.02)
		if ob.loc == "fazenda":
			break
	check(ob.loc == "fazenda" and ob.celula() == p_ob.retorno and ob._pe_livre(ob.pos), "liberar retorno permite atravessar")
	check(ob.log.count("saiu_casa") == 1, "transição de saída confirmada uma única vez")
	var en = FarmSim.new()
	var p_en: Dictionary = en.lay.portal_sala("teo")
	en.minute = 600.0
	en.pos = FarmSim._centro(p_en.portas[0] + Vector2i.DOWN)
	en.vizinhos.estado.teo.casa = {"pos": FarmSim._centro(p_en.entrada)}
	for i in range(80):
		en.mover(Vector2.UP, 0.02)
	check(en.loc == "fazenda" and en._pe_livre(en.pos) and en.log.count("entrou_teo") == 0, "entrada ocupada não atravessa o morador")
	en.vizinhos.estado.teo.casa = {"pos": FarmSim._centro(Vector2i(8,4))}
	for i in range(80):
		en.mover(Vector2.UP, 0.02)
		if en.loc == "teo":
			break
	check(en.loc == "teo" and en._pe_livre(en.pos) and en.log.count("entrou_teo") == 1, "liberar entrada confirma transição segura")
	# Fixture geométrica, não é arte nem mapa jogável.
	var l = Layout.new()
	l.w = 8
	l.h = 8
	for y in range(l.h):
		l.rows.append("gggggggg")
	l.interior = {"w":3,"h":3,"rows":["fff","fff","#f#"],"objetos":[],
		"saida":[[1,2]],"spawn":[1,1],"fora":[3,5]}
	l.objects = [{"id":"casa","tipo":"casa","x":2,"y":4,
		"bloqueia":[[0,-2],[1,-2],[2,-2],[0,-1],[1,-1],[2,-1],[0,0],[2,0]],
		"gatilhos":[{"dx":1,"dy":0,"tipo":"entrar_casa"}]}]
	l._indexar()
	var valido: Dictionary = l.portal_sala("casa")
	check(not valido.is_empty() and valido.pendencias.is_empty(), "fixture 1:1 passa as precondicoes")
	# Piso de chegada e porta livres, mas separados por uma parede.
	l.interior = {"w":3,"h":4,"rows":["fff","fff","###","#f#"],"objetos":[],"saida":[[1,3]],"spawn":[1,1],"fora":[3,5]}
	check(l.portal_sala("casa").is_empty(), "recusa interior com chegada isolada da saída")
	l.interior = {"w":3,"h":3,"rows":["fff","fff","#f#"],"objetos":[],"saida":[[1,2]],"spawn":[1,1],"fora":[3,5]}
	l.interior.saida = [[0,2],[1,2]]
	check(l.portal_sala("casa").is_empty(), "recusa soleira bloqueada")
	l.interior.saida = [[1,2]]
	l.interior.fora = [3,4]
	check(l.portal_sala("casa").is_empty(), "recusa retorno sobre gatilho")
	l.interior.fora = [3,5]
	l.objects.append({"id":"duplicada","tipo":"casa","x":6,"y":5,"bloqueia":[],"gatilhos":[{"dx":0,"dy":0,"tipo":"entrar_casa"}]})
	l._indexar()
	check(l.portal_sala("casa").is_empty(), "recusa duas construcoes para a mesma sala")
	check(s.lay.portal_sala("inexistente").is_empty(), "recusa sala inexistente")
	_piloto_teo()
	print("PORTAIS checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("PORTAIS_OK")
	quit(0 if falhas == 0 else 1)

## Usa a implantação REAL da casa do Teo, mas troca a sala somente nesta fixture.
## Não é um novo mapa publicado e não introduz nenhum PNG provisório.
func _piloto_teo() -> void:
	var l = Layout.carregar()
	check(l.portal_continuo("teo").is_empty() and l.portal_continuo("mercearia").is_empty() and l.portal_continuo("oficina").is_empty(), "MM16-A: mapa publicado sem sala continua (engenharia so na fixture)")
	var plano: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/pilotos/teo_continuo.json"))
	l.salas.teo = plano.room.duplicate(true)
	var s = FarmSim.new(l)
	var p: Dictionary = l.portal_continuo("teo")
	check(not p.is_empty(), "planta piloto alinhada ao lote atual")
	if p.is_empty():
		return
	check(p.origem == Vector2(928,80) and p.projecao == p.envelope, "planta nativa 112x112 coincide com envelope")
	var conflitos: int = 0
	for o in l.objects:
		if String(o.id) == String(p.obj):
			continue
		for b in o.bloqueia:
			var c := Vector2i(int(o.x) + int(b[0]), int(o.y) + int(b[1]))
			if p.projecao.has_point(c * 16):
				conflitos += 1
	check(conflitos == 0, "projecao sem solidos vizinhos")
	for y in range(5,12):
		for x in range(58,65):
			check(l.terreno(Vector2i(x,y)) not in ["w","f"], "planta nao invade agua ou cultivo")
	var sd: Dictionary = l.sala_dados("teo")
	var inicio := Vector2i(2,5)
	var livres: Dictionary = _alcance(l, inicio, Vector2i(-1,-1))
	check(livres.size() >= 16, "planta compacta conserva area util")
	for o in sd.objetos:
		var acessivel: bool = false
		for b in o.bloqueia:
			for dir in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				if livres.has(Vector2i(int(b[0]),int(b[1])) + dir):
					acessivel = true
		check(acessivel, "acesso a " + String(o.id))
	for xy in sd.residente.lugares:
		var ocupado := Vector2i(int(xy[0]),int(xy[1]))
		check(livres.has(ocupado), "posto do Teo acessivel " + str(ocupado))
		check(_alcance(l,inicio,ocupado).has(Vector2i(2,6)), "NPC nao bloqueia a saida " + str(ocupado))
	s.minute = 600.0
	s.pos = FarmSim._centro(Vector2i(60,12))
	var maior: float = 0.0
	for i in range(100):
		var antes: Vector2 = s.pos_no_mundo()
		s.mover(Vector2.UP, 0.02)
		maior = maxf(maior, antes.distance_to(s.pos_no_mundo()))
		if s.loc == "teo" and s.celula() == inicio:
			break
	check(s.loc == "teo" and s.celula() == inicio, "entra andando ate piso interno")
	check(s.log.count("entrou_teo") == 1, "evento de entrada unico")
	check(s.bloqueada(Vector2i(1,7)) and not s.bloqueada(Vector2i(2,7)), "apenas faixa da porta permite atravessar parede sul")
	for i in range(100):
		var antes: Vector2 = s.pos_no_mundo()
		s.mover(Vector2.DOWN, 0.02)
		maior = maxf(maior, antes.distance_to(s.pos_no_mundo()))
		if s.loc == "fazenda":
			break
	check(s.loc == "fazenda" and s.celula() == Vector2i(60,12), "retorno pelo mesmo limiar")
	check(s.log.count("saiu_teo") == 1, "evento de saida unico")
	check(maior <= 1.41, "sem teletransporte em coordenadas globais: %.4f px" % maior)
	var z = FarmSim.new(l)
	z.minute = 600.0
	z.pos = FarmSim._centro(Vector2i(60,12))
	z.vizinhos.estado.teo.casa = {"pos":FarmSim._centro(Vector2i(2,6))}
	for i in range(100):
		z.mover(Vector2.UP,0.02)
	check(z.loc == "fazenda" and not z.log.has("entrou_teo"), "NPC na soleira impede entrada sem sobreposicao")
	# Colocar uma porta interior lateralmente deslocada não pode ativar o piloto.
	l.salas.teo.saida = [[3,6]]
	check(l.portal_continuo("teo").is_empty(), "recusa soleira desalinhada")

func _alcance(l: Object, de: Vector2i, evitar: Vector2i) -> Dictionary:
	var vistos: Dictionary = {de:true}
	var fila: Array[Vector2i] = [de]
	var i: int = 0
	while i < fila.size():
		var c: Vector2i = fila[i]
		i += 1
		for dir in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var v: Vector2i = c + dir
			if v != evitar and not vistos.has(v) and not l.sala_bloqueada(v,"teo"):
				vistos[v] = true
				fila.append(v)
	return vistos
