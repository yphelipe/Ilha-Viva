extends RefCounted
## Marcas de data em progresso.stats, sem histórico ilimitado ou novo inventário.
const D = preload("res://scripts/sim/defs.gd")
const MEDIDA := "medida_praca"
const VOLTAS := {
	0: {"pontos":["horta_plantar","horta_colher","horta_ovos"],"local":"mercearia","id":"lucia",
		"item":"adubo","qtd":2,"marca":"volta_horta",
		"fala":"Meu primeiro canteiro ficava atrás do galinheiro. Até hoje aproveito a cama das aves. Leve dois adubos."},
	1: {"pontos":["mesa_fruta","mesa_mar","mesa_servico"],"local":"oficina","id":"bento",
		"item":"pedra","qtd":3,"marca":"volta_verao",
		"fala":"Fruta do vale, peixe do mar e almoço na praça. Até larguei a plaina! Separei três pedras para sua obra."},
	2: {"pontos":["folhas_pasto","folhas_vila","folhas_pomar"],"local":"mercearia","id":"lucia",
		"item":"semente_batata_doce","qtd":2,"marca":"volta_folhas",
		"fala":"Você juntou folhas nos três cantos! Guarde estas duas sementes de batata-doce para a primavera."},
	3: {"pontos":["frio_lagoa","frio_mata","frio_enseada"],"local":"oficina","id":"bento",
		"item":"madeira","qtd":4,"marca":"volta_aguas",
		"fala":"Peixe de três águas em pleno inverno! Leve quatro madeiras da oficina para os reparos da fazenda."}
}

const TAREFAS := [
	["Plante uma semente","Colha uma cultura","Recolha ovos no galinheiro"],
	["Colha fruta no pomar","Pesque no mar","Sirva um vizinho na praça"],
	["Junte folhas no pasto","Junte folhas na vila","Junte folhas no pomar"],
	["Pesque na lagoa ou na fonte","Pesque na Mata","Pesque no mar"]
]
const PREMIOS := ["2 adubos","3 pedras","2 sementes de batata-doce","4 madeiras"]

static func registrar(s: Object, acao: String) -> void:
	if s.estacao() == 0 and acao in ["plantar","colher","ovos"]:
		s.prog.stats["horta_"+acao] = s.day
	elif s.estacao() == 1 and acao in ["fruta","mar","servico"]:
		s.prog.stats["mesa_"+acao] = s.day

static func selos(st: Dictionary) -> int:
	var n := 0
	for e in VOLTAS:
		if st.has(VOLTAS[e].marca):
			n += 1
	return n

static func mesma(data: int, dia: int) -> bool:
	return data > 0 and (data-1)/D.DIAS_ESTACAO == (dia-1)/D.DIAS_ESTACAO

static func progresso(s: Object) -> String:
	var v: Dictionary = VOLTAS.get(s.estacao(),{})
	if v.is_empty():
		return ""
	if mesma(int(s.prog.stats.get(v.marca,0)),s.day):
		return "Volta completa · presente recebido"
	var n := 0
	for k in v.pontos:
		if mesma(int(s.prog.stats.get(k,0)),s.day):
			n += 1
	if s.estacao() < 2:
		return "Volta %d/3 · %s" % [n,"Lúcia na mercearia" if s.estacao()==0 else "Bento na oficina"]
	return ("Folhas %d/3 · fale com Lúcia na mercearia" if s.estacao()==2 else "Pesque em cada região %d/3 · fale com Bento na oficina") % n

static func conversar(s: Object, id: String, fala: Dictionary) -> void:
	var v: Dictionary = VOLTAS.get(s.estacao(),{})
	if v.is_empty() or id != v.id or s.loc != v.local or fala.get("mesa",false):
		return
	if s.feira_aberta() or not s.lay.sala_aberta(s.loc,s.minute) or not s._perto_do_morador(id):
		return
	var stats: Dictionary = s.prog.stats
	if mesma(int(stats.get(v.marca,0)),s.day):
		return
	for k in v.pontos:
		if not mesma(int(stats.get(k,0)),s.day):
			return
	if not s._receber(v.item,v.qtd):
		fala.texto = "Guardei seu presente. Abra espaço e volte antes da troca da estação."
		return
	stats[v.marca] = s.day
	fala.texto = v.fala
	if selos(stats) == 4 and not stats.has(MEDIDA):
		fala.texto += " Com os quatro selos, use o torno à esquerda da oficina."

static func validar(stats: Dictionary, dia: int) -> bool:
	if stats.has(MEDIDA) and (selos(stats) != 4 or int(stats[MEDIDA]) < 85 or int(stats[MEDIDA]) > dia):
		return false
	for e in VOLTAS:
		var v: Dictionary = VOLTAS[e]
		for k in v.pontos + [v.marca]:
			if not stats.has(k):
				continue
			var d := int(stats[k])
			if d < 1 or d > dia or ((d-1)/D.DIAS_ESTACAO)%4 != e:
				return false
		for k in v.pontos:
			if int(stats.get(k,0)) < int(stats.get(v.marca,0)) and not mesma(int(stats.get(k,0)),int(stats.get(v.marca,0))):
				return false
	return true
