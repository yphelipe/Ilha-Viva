extends RefCounted
## MM33: previsão derivada do estado real, sem mudar simulação ou save.
const D = preload("res://scripts/sim/defs.gd")
const Solo = preload("res://scripts/sim/manejo_solo.gd")
const Irrigacao = preload("res://scripts/sim/irrigacao.gd")
const Obras = preload("res://scripts/sim/obras_prop.gd")
const HORIZONTE := 7

static func somar(d: Dictionary,id: String,n: int = 1) -> void:
	d[id]=int(d.get(id,0))+n

static func total(d: Dictionary) -> int:
	var n: int=0
	for v in d.values():
		n+=int(v)
	return n

static func _registra(solo: Dictionary,vistos: Dictionary,prontas: Dictionary) -> void:
	for c in solo:
		var p: Dictionary=solo[c]
		var id: String=String(p.get("cultura",""))
		if D.CROPS.has(id) and not vistos.has(c) and int(p.idade)>=int(D.CROPS[id].dias):
			vistos[c]=true
			somar(prontas,id)

## Contabiliza só o primeiro dia em que cada canteiro pode ser colhido.
## Perdas são de plantas que não chegaram a amadurecer no cenário.
static func _cenario(s: Object,manual: bool) -> Array[Dictionary]:
	var solo: Dictionary=s.soil.duplicate(true)
	var reservatorio: Dictionary=s.irrigacao.duplicate(true)
	var vistos: Dictionary={}
	var dias: Array[Dictionary]=[]
	var hoje: Dictionary={}
	_registra(solo,vistos,hoje)
	dias.append({"prontas":hoje,"perdidas":{}})
	var nivel: int=s.prog.nivel_mel("irrigacao")
	for passo in range(1,HORIZONTE+1):
		var data: int=int(s.day)+passo
		var est: int=s.estacao(data)
		var clima: String=s.clima_forcado if s.clima_forcado!="" else s.clima_do_dia(data)
		var perdas: Dictionary={}
		for c in solo:
			var p: Dictionary=solo[c]
			var id: String=String(p.get("cultura",""))
			if manual and D.CROPS.has(id) and int(p.idade)<int(D.CROPS[id].dias) and not bool(p.molhado):
				Solo.regar(p)
			Solo.noite(p,est,clima)
			# Mesma ordem do amanhecer: crescimento, perda sazonal, rega pela chuva.
			if est!=s.estacao(data-1) and D.CROPS.has(id) and not est in D.CROPS[id].estacoes:
				if not vistos.has(c):
					somar(perdas,id)
				p.cultura=""
				p.idade=0
				p.adubado=false
			if clima=="chuva" and bool(p.get("lavrado",false)):
				Solo.regar(p)
		Irrigacao.amanhecer(reservatorio,solo,s.lay,nivel,est,clima)
		var prontas: Dictionary={}
		_registra(solo,vistos,prontas)
		dias.append({"prontas":prontas,"perdidas":perdas})
	return dias

static func consultar(s: Object) -> Dictionary:
	var manual: Array[Dictionary]=_cenario(s,true)
	var auto: Array[Dictionary]=_cenario(s,false)
	var dias: Array[Dictionary]=[]
	var plantadas: int=0
	var regar: int=0
	for p in s.soil.values():
		var id: String=String(p.get("cultura",""))
		if D.CROPS.has(id):
			plantadas+=1
			if int(p.idade)<int(D.CROPS[id].dias) and not bool(p.molhado):
				regar+=1
	var saldo: Array[int]=[plantadas,plantadas]
	for i in range(HORIZONTE+1):
		var data: int=int(s.day)+i
		var vasos: Dictionary={}
		for e in s.estufa:
			if maxi(int(s.day),int(e.pronto))==data:
				somar(vasos,String(e.c))
		var produtos: Dictionary={}
		for e in s.beneficio:
			if maxi(int(s.day),int(e.pronto))==data:
				somar(produtos,String(e.r),Obras.ben_saida(e))
		var nascimentos: int=0
		for restantes in s.chocando:
			if int(restantes)==i and i>0:
				nascimentos+=1
		saldo[0]-=total(manual[i].prontas)+total(manual[i].perdidas)
		saldo[1]-=total(auto[i].prontas)+total(auto[i].perdidas)
		dias.append({"data":data,"manual":manual[i],"auto":auto[i],"vasos":vasos,"produtos":produtos,"nascimentos":nascimentos})
	return {"dias":dias,"plantadas":plantadas,"regar":regar,"pendentes_manual":saldo[0],"pendentes_auto":saldo[1]}

static func nomes(d: Dictionary) -> String:
	var partes:=PackedStringArray()
	for id in D.ITENS:
		if d.has(id):
			partes.append("%d %s" % [int(d[id]),D.ITENS[id].nome])
	return ", ".join(partes) if not partes.is_empty() else "nenhum"
