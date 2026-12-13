extends RefCounted
## Memória de presentes entregues. Não altera gosto, amizade, inventário ou limite semanal.
const Defs = preload("res://scripts/sim/defs.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
const PREFIXO := "presente_mem_"
const REACOES := ["adora","gosta","neutro","nao_gosta"]
const NOMES := {"adora":"Adorou","gosta":"Gostou","neutro":"Neutro","nao_gosta":"Não gostou"}

static func permitido(item: String) -> bool:
	return Defs.ITENS.has(item) and not String(Defs.ITENS[item].get("tipo","")) in ["semente","racao"]

static func chave(id: String, item: String) -> String:
	return PREFIXO + id + "_" + item

## Somente após o consumo e o evento de presente bem-sucedido.
static func registrar(stats: Dictionary, id: String, item: String, reacao: String, dia: int) -> void:
	if not Moradores.DADOS.has(id) or not permitido(item) or not reacao in REACOES or dia < 1:
		return
	var k := chave(id,item)
	stats[k+"_n"] = int(stats.get(k+"_n",0))+1
	stats[k+"_dia"] = dia
	stats[k+"_r"] = REACOES.find(reacao)+1

static func registro(stats: Dictionary, id: String, item: String) -> Dictionary:
	var k := chave(id,item)
	var n := int(stats.get(k+"_n",0))
	var r := int(stats.get(k+"_r",0))
	if n <= 0 or r < 1 or r > REACOES.size():
		return {}
	return {"item":item,"n":n,"dia":int(stats.get(k+"_dia",0)),"reacao":REACOES[r-1]}

static func conhecidos(stats: Dictionary, id: String) -> int:
	var n := 0
	for item in Defs.ITENS:
		if not registro(stats,id,String(item)).is_empty():
			n += 1
	return n

## As dicas de gosto já expostas em Amigos continuam disponíveis, mas nunca
## são apresentadas como presentes entregues. Os outros gostos se descobrem jogando.
static func linhas(stats: Dictionary, id: String) -> Array:
	var out: Array = []
	if not Moradores.DADOS.has(id):
		return out
	for item in Defs.ITENS:
		var reg := registro(stats,id,String(item))
		if not reg.is_empty():
			out.append(reg)
	out.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		return String(a.item) < String(b.item) if int(a.dia)==int(b.dia) else int(a.dia)>int(b.dia))
	for item in Moradores.DADOS[id].gosta:
		if permitido(String(item)) and registro(stats,id,String(item)).is_empty():
			out.append({"item":String(item),"n":0,"dia":0,"reacao":""})
	return out

## Campos opcionais, limitados ao catálogo e aos moradores conhecidos.
## Saves antigos não ganham registros fictícios.
static func validar(stats: Dictionary, dia: int) -> bool:
	var permitidas := {}
	for id in Moradores.DADOS:
		var total := 0
		for item in Defs.ITENS:
			if not permitido(String(item)):
				continue
			var k := chave(String(id),String(item))
			var ks := [k+"_n",k+"_dia",k+"_r"]
			for campo in ks:
				permitidas[campo] = true
			var tem := stats.has(ks[0]) or stats.has(ks[1]) or stats.has(ks[2])
			if not tem:
				continue
			if not stats.has_all(ks):
				return false
			var n := int(stats[ks[0]])
			var d := int(stats[ks[1]])
			var r := int(stats[ks[2]])
			if n < 1 or d < 1 or d > dia or r < 1 or r > REACOES.size():
				return false
			total += n
		if total > int(stats.get("presenteou_"+String(id),0)):
			return false
	for k in stats:
		if String(k).begins_with(PREFIXO) and not permitidas.has(k):
			return false
	return true

## Chamado apenas na primeira conversa presencial do dia, depois dos eventos.
## O próprio falou_hoje impede repetir a lembrança, inclusive após recarga.
static func reencontro(stats: Dictionary, id: String, dia: int, normal: String) -> String:
	if dia < 2 or Moradores.Prosa.ANIVERSARIO.get(id) == normal:
		return normal
	var pares: Dictionary = Moradores.Prosa.PRESENTES.get(id, {})
	for item in pares:
		var recebido := registro(stats, id, item)
		if not recebido.is_empty() and recebido.dia == dia - 1:
			return pares[item][1]
	return normal
