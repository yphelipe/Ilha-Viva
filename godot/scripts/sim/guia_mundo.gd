extends RefCounted
## Orientação opcional da sessão. A rota não move o jogador nem abre portas.
const PARADAS := {"banco_teo":[54,23],"sementes_soa":[121,24]}
const NOMES := {"banco_teo":"Banco de Teo","sementes_soa":"Caixote de Soa","casa":"Casa","mercearia":"Mercearia","oficina":"Oficina","teo":"Casa de Teo",
	"praca":"Quadro","nascente":"Nascente","pasto":"Terras do sul","estrada":"Estrada",
	"clareira":"Clareira","lago":"Lago da mata","enseada":"Enseada","acampamento":"Acampamento",
	"pedral":"Pedral","barril":"Barril","banco":"Banco da mata",
	"rancho":"Rancho da Foz","fonte":"Fonte do vale","curva":"Curva do rio","foz":"Foz","estufim":"Casa das Mudas","entreposto":"Entreposto da Mata","orquideas":"Encosta da Baunilha","cura":"Casa de Cura","terreiro_cura":"Terreiro de Secagem","cume":"Mirante da Mata","colmeias":"Colmeias de urze","apiario":"Casa de Apicultura","mangue":"Raízes da Foz","salina":"Banco da salicórnia","pomar":"Pomar do sul","cozinha":"Cozinha da praça",
	"travessia":"Travessia alta","viveiro":"Viveiro da Foz","entregas":"Entregas da Foz",
	"baixio":"Baixio","banca_mares":"Banca da feira","mesa_mares":"Mesa da maré",
	"casa_redes":"Casa das Redes","secador":"Secador do cais",
	"ponta":"Ponta da Costa","mirante":"Mirante","bosque_ponta":"Bosque da Ponta","ponte_fibras":"Ponte das Fibras","moinho":"Moinho do Ribeirão","padaria":"Padaria da Praça","secagem":"Galpão de secagem","trancado":"Casa de trançado","juncal":"Juncal","tinturaria":"Tinturaria","cabo":"Cabo das Flores"}
const MARES := ["baixio","banca_mares","mesa_mares"]
const COSTA := ["travessia","viveiro","entregas"]
const RUMOS := {Vector2i.UP:"Norte",Vector2i.DOWN:"Sul",Vector2i.LEFT:"Oeste",Vector2i.RIGHT:"Leste"}
const MARCA := "@marcacao"
var marca := Vector2i(-1,-1)
var nome_marca := "Marcação"
var ao_chegar := ""
var destino := ""
var caderno := ""
var distancias := {}
var dia := 0
var desvio: Array[Vector2i] = []

func nome() -> String:
	return String(NOMES.get(destino, nome_marca))

func marcar(s: Object, c: Vector2i, titulo: String = "Marcação", chegada: String = "") -> void:
	marca = c
	nome_marca = titulo
	ao_chegar = chegada
	definir(s, MARCA)

func definir(s: Object, id: String, horta: bool = false) -> void:
	if id != MARCA:
		marca = Vector2i(-1,-1)
		nome_marca = "Marcação"
		ao_chegar = ""
	caderno = "horta" if horta and s.Hortas.LOCAIS.has(id) else ""
	destino = id
	dia = s.day
	distancias.clear()
	desvio.clear()
	if id == "" or not (PARADAS.has(id) or s.lay.mundo.destinos.has(id) or (id == MARCA and s.lay.dentro(marca))):
		destino = ""
		return
	var fim := marca
	if id != MARCA:
		var xy: Array = PARADAS[id] if PARADAS.has(id) else s.lay.mundo.destinos[id]
		fim = Vector2i(xy[0],xy[1])
	if caderno=="horta":
		fim=s.Hortas.LOCAIS[id][0]
	if s.lay.bloqueada(fim):
		return
	var portas := {}
	for o in s.lay.objects:
		if not s.lay.ativo(o.id):
			continue
		for g in o.get("gatilhos",[]):
			if g.tipo in ["entrar_casa","galinheiro"] or g.tipo.begins_with("sala:"):
				portas[Vector2i(o.x+g.dx,o.y+g.dy)] = true
	var fila: Array[Vector2i] = [fim]
	distancias[fim] = 0
	var i := 0
	while i < fila.size():
		var c := fila[i]
		i += 1
		for d in RUMOS:
			var v: Vector2i = c+d
			if not distancias.has(v) and not portas.has(v) and not s.lay.bloqueada(v):
				distancias[v] = distancias[c]+1
				fila.append(v)

func indicar(s: Object, considerar_atores: bool = true) -> String:
	if destino == "" or s.loc != "fazenda":
		return ""
	if caderno=="primeira_vara":
		if s.pesca_liberada():
			definir(s,"")
			return ""
		if dia!=s.day or marca!=s.Primeiros.local_teo(s):
			s.Primeiros.guiar(s)
	if dia != s.day:
		if caderno=="semana":
			preload("res://scripts/sim/roteiro_semana.gd").avancar(s)
			if destino=="":
				return ""
		else:
			definir(s,destino,caderno=="horta")
	var c: Vector2i = s.celula()
	var passos := int(distancias.get(c,-1))
	if caderno=="horta" and passos in [0,1]:
		if passos==0:
			return "Horta · dê um passo atrás"
		var f: Dictionary=s.Hortas.ficha(s,destino)
		if not f.is_empty():
			var ferramenta := "regador" if f.etapa=="Regar" else "mão"
			return "Horta · "+RUMOS[f.c-c]+" · "+ferramenta
	if passos == 0:
		if destino == "secador":
			return "Chegou · Mão para baixo"
		if destino == MARCA and ao_chegar != "":
			return ao_chegar
		return "Chegou · Mão para cima" if PARADAS.has(destino) or destino in COSTA or destino in MARES or destino in ["casa_redes","cabo"] else "Chegou · " + nome()
	if passos<0:
		return "Volte à trilha"
	var corpos: Array = s._corpos_exteriores() if considerar_atores else []
	if desvio.size()>1 and desvio[1]==c:
		desvio.pop_front()
	if desvio.size()<2 or desvio[0]!=c or not _livre(s,c,desvio[1],corpos):
		desvio.clear()
		for d in RUMOS:
			if distancias.get(c+d,-1)==passos-1 and _livre(s,c,c+d,corpos):
				return "%s · %s · %d" % [nome(),RUMOS[d],passos]
		_contornar(s,c,passos,corpos)
	if desvio.size()<2:
		return "Espere a passagem liberar"
	var falta := desvio.size()-1+int(distancias[desvio.back()])
	return "%s · %s · %d" % [nome(),RUMOS[desvio[1]-c],falta]

const Pegada = preload("res://scripts/sim/pegada.gd")

func _livre(s: Object, de: Vector2i, para: Vector2i, corpos: Array) -> bool:
	# Varre o segmento inteiro. Um zebu ocupa mais de uma célula.
	var pe := Pegada.humano(s._centro(de))
	var faixa := pe.merge(Pegada.humano(s._centro(para)))
	for r in corpos:
		if faixa.intersects(r):
			return false
	return true

func _contornar(s: Object, inicio: Vector2i, passos: int, corpos: Array) -> void:
	# Só busca local quando todos os próximos passos mínimos estão ocupados.
	var pais := {inicio:inicio}
	var fila: Array[Vector2i] = [inicio]
	var i := 0
	# O corredor da nascente fica ocupado por Teo. A volta pela vila
	# exige examinar 345 células no mapa atual. Perto do alvo bloqueado
	# é preferível esperar a procurar uma volta que termina no mesmo lugar.
	var limite := 480 if passos>8 else 96
	while i<fila.size() and i<limite:
		var c := fila[i]
		i += 1
		if distancias[c]<passos:
			while c!=inicio:
				desvio.push_front(c)
				c = pais[c]
			desvio.push_front(inicio)
			return
		for d in RUMOS:
			var v: Vector2i = c+d
			if distancias.has(v) and not pais.has(v) and _livre(s,c,v,corpos):
				pais[v] = c
				fila.append(v)
