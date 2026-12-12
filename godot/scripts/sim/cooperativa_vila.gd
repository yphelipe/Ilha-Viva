extends RefCounted
## Cooperação de longo prazo: entregas independentes e trocas semanais.
## As doações não expiram, não geram dinheiro/amizade e não contam como presentes.
const D = preload("res://scripts/sim/defs.gd")
const Tx = preload("res://scripts/sim/estoque_tx.gd")
const PREFIXO := "coop_vila_"
const INTERVALO := 7
const PROJETOS := {
	"horta": {
		"nome":"Horta partilhada",
		"slots":[
			[{"item":"nabo","qtd":3},{"item":"mandioca","qtd":2}],
			[{"item":"milho","qtd":2},{"item":"tomate","qtd":2}],
			[{"item":"flor","qtd":3},{"item":"laranja","qtd":2}]
		],
		"entrada":{"nabo":2},"saida":{"semente_nabo":5},
		"troca":"2 nabos por 5 sementes de nabo"
	},
	"reserva": {
		"nome":"Reserva de alimentos",
		"slots":[
			[{"item":"ovo","qtd":4},{"item":"leite","qtd":2}],
			[{"item":"mandioca","qtd":2},{"item":"milho","qtd":2}],
			[{"item":"omelete","qtd":1},{"item":"ensopado","qtd":1}]
		],
		"entrada":{"ovo":3},"saida":{"racao":12},
		"troca":"3 ovos por 12 rações"
	},
	"oficios": {
		"nome":"Rede de ofícios",
		"slots":[
			[{"item":"madeira","qtd":8},{"item":"pedra","qtd":5}],
			[{"item":"caldo_peixe","qtd":1},{"item":"omelete","qtd":1}],
			[{"item":"farinha","qtd":2},{"item":"fuba","qtd":2}]
		],
		"entrada":{"madeira":4},"saida":{"pedra":3},
		"troca":"4 madeiras por 3 pedras"
	}
}

static func chave(id: String, slot: int) -> String:
	return PREFIXO+id+"_"+str(slot)

static func ultima_chave(id: String) -> String:
	return PREFIXO+id+"_troca"

static func escolha(stats: Dictionary, id: String, slot: int) -> int:
	return int(stats.get(chave(id,slot),0))-1

static func total(stats: Dictionary, id: String) -> int:
	if not PROJETOS.has(id):
		return 0
	var n := 0
	for i in PROJETOS[id].slots.size():
		if escolha(stats,id,i)>=0:
			n += 1
	return n

static func concluido(stats: Dictionary, id: String) -> bool:
	return PROJETOS.has(id) and total(stats,id)==PROJETOS[id].slots.size()

static func acesso(s: Object) -> bool:
	return s.loc=="fazenda" and s.tool_name()=="mao" and s.minute>=480 and s.minute<1080 and s._pe_livre(s.pos) and not s.feira_aberta() and s.contexto().get("tipo","")=="quadro"

static func _opcao(id: String, slot: int, opcao: int) -> Dictionary:
	if not PROJETOS.has(id) or slot<0 or slot>=PROJETOS[id].slots.size():
		return {}
	var alternativas: Array = PROJETOS[id].slots[slot]
	return alternativas[opcao] if opcao>=0 and opcao<alternativas.size() else {}

static func motivo_doar(s: Object,id: String,slot: int,opcao: int) -> String:
	var o := _opcao(id,slot,opcao)
	if o.is_empty():
		return "Opção inválida"
	if not acesso(s):
		return "Quadro: 8h–18h, fora da feira"
	if escolha(s.prog.stats,id,slot)>=0:
		return "Entrega concluída"
	if int(s.inv.get(o.item,0))<int(o.qtd):
		return "Faltam itens"
	return ""

static func doar(s: Object,id: String,slot: int,opcao: int) -> bool:
	if motivo_doar(s,id,slot,opcao)!="":
		return false
	var o := _opcao(id,slot,opcao)
	var item: String = o.item
	var qtd: int = o.qtd
	if not Tx.lotes(s,["inv"],[{item:qtd}],[{}]).ok:
		return false
	var k := chave(id,slot)
	s.prog.stats[k] = opcao+1
	s.prog.stats[k+"_dia"] = s.day
	return true

static func faltam_dias(s: Object,id: String) -> int:
	var ultimo: int = int(s.prog.stats.get(ultima_chave(id),0))
	return maxi(0,ultimo+INTERVALO-s.day) if ultimo>0 else 0

static func motivo_trocar(s: Object,id: String) -> String:
	if not concluido(s.prog.stats,id):
		return "Conclua as três entregas"
	if not acesso(s):
		return "Quadro: 8h–18h, fora da feira"
	var faltam := faltam_dias(s,id)
	if faltam>0:
		return "Volte em %d dia(s)" % faltam
	var p: Dictionary = PROJETOS[id]
	var plano: Dictionary = Tx.planejar([s.inv],[p.entrada],[p.saida])
	if not plano.ok:
		return "Faltam itens" if plano.motivo=="sem_item" else "Libere espaço na mochila"
	return ""

static func trocar(s: Object,id: String) -> bool:
	if motivo_trocar(s,id)!="":
		return false
	var p: Dictionary = PROJETOS[id]
	if not Tx.lotes(s,["inv"],[p.entrada],[p.saida]).ok:
		return false
	s.prog.stats[ultima_chave(id)] = s.day
	return true

## Um conjunto fixo de chaves em stats; preserva saves anteriores sem esses campos.
static func validar(stats: Dictionary,dia: int) -> bool:
	var conhecidas := {}
	for id in PROJETOS:
		var ultimo := 0
		for i in PROJETOS[id].slots.size():
			var k := chave(String(id),i)
			var kd := k+"_dia"
			conhecidas[k] = true
			conhecidas[kd] = true
			if stats.has(k)!=stats.has(kd):
				return false
			if not stats.has(k):
				continue
			var opt: Variant = stats[k]
			var data: Variant = stats[kd]
			if not Tx.quantidade_valida(opt) or int(opt)<1 or int(opt)>PROJETOS[id].slots[i].size():
				return false
			if not Tx.quantidade_valida(data) or int(data)<1 or int(data)>dia:
				return false
			ultimo = maxi(ultimo,int(data))
		var t := ultima_chave(String(id))
		conhecidas[t] = true
		if stats.has(t):
			var data: Variant = stats[t]
			if not concluido(stats,String(id)) or not Tx.quantidade_valida(data) or int(data)<ultimo or int(data)>dia:
				return false
	for k in stats:
		if String(k).begins_with(PREFIXO) and not conhecidas.has(k):
			return false
	return true
