extends RefCounted
## Orientação opcional da sessão. A rota não move o jogador nem abre portas.
const PARADAS := {"banco_teo":[54,23],"sementes_soa":[121,24]}
const NOMES := {"banco_teo":"Banco de Teo","sementes_soa":"Caixote de Soa","casa":"Casa","mercearia":"Mercearia","oficina":"Oficina","teo":"Casa de Teo",
	"praca":"Quadro","nascente":"Nascente","pasto":"Terras do sul","estrada":"Estrada",
	"clareira":"Clareira","lago":"Lago da mata","enseada":"Enseada","acampamento":"Acampamento",
	"pedral":"Pedral","barril":"Barril","banco":"Banco da mata",
	"rancho":"Rancho da Foz","fonte":"Fonte do vale","curva":"Curva do rio","foz":"Foz","pomar":"Pomar do sul","cozinha":"Cozinha da praça"}
const RUMOS := {Vector2i.UP:"Norte",Vector2i.DOWN:"Sul",Vector2i.LEFT:"Oeste",Vector2i.RIGHT:"Leste"}
var destino := ""
var distancias := {}
var dia := 0

func definir(s: Object, id: String) -> void:
	destino = id
	dia = s.day
	distancias.clear()
	if id == "" or not (PARADAS.has(id) or s.lay.mundo.destinos.has(id)):
		destino = ""
		return
	var xy: Array = PARADAS[id] if PARADAS.has(id) else s.lay.mundo.destinos[id]
	var fim := Vector2i(xy[0],xy[1])
	if s.lay.bloqueada(fim):
		return
	var portas := {}
	for o in s.lay.objects:
		if not s.lay.ativo(o.id):
			continue
		for g in o.get("gatilhos",[]):
			if g.tipo == "entrar_casa" or g.tipo.begins_with("sala:"):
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

func indicar(s: Object) -> String:
	if destino == "" or s.loc != "fazenda":
		return ""
	if dia != s.day:
		definir(s,destino)
	var c: Vector2i = s.celula()
	var passos := int(distancias.get(c,-1))
	if passos == 0:
		return "Chegou · Mão para cima" if PARADAS.has(destino) else "Chegou · " + NOMES[destino]
	for d in RUMOS:
		if distancias.get(c+d,-1) == passos-1:
			return "%s · %s · %d" % [NOMES[destino],RUMOS[d],passos]
	return "Volte à trilha"
