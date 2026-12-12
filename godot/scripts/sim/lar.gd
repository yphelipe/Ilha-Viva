extends RefCounted
## A moradia é consentida separadamente dos votos. A guarda não depende da relação.
const Solo = preload("res://scripts/sim/manejo_solo.gd")
const Tx = preload("res://scripts/sim/estoque_tx.gd")
const MUDANCA := "lar_mudanca"
const PEDIDO := "lar_pedido"
const FILHA := "lar_filha"
const TEMPO := "lar_tempo"
const HORTA := "lar_horta"
const TROCA := "lar_troca"
const MESA := "lar_mesa"
const VOTOS := "laco_teo_casamento"
const CUIDADOS := ["cantar","brincar","plantar"]
const FASES := ["Bebê","Primeiros passos","Na horta"]
const ROTINA := {"id":"teo","lugares":[[10,6],[6,8],[11,8],[6,5]],
	"rotina":[{"de":360,"cell":[10,6]},{"de":390,"cell":[6,8]},{"de":510,"cell":[11,8]},
		{"de":1080,"cell":[6,8]},{"de":1200,"cell":[10,6]},{"de":1290,"cell":[6,5]}]}

static func juntos(s: Object) -> bool:
	return s.prog.stats.has(MUDANCA) and s.prog.stats[MUDANCA]<s.day

static func fase(s: Object) -> int:
	var idade := int(s.day)-int(s.prog.stats.get(FILHA,s.day+1))
	return -1 if idade<0 else (0 if idade<14 else (1 if idade<28 else 2))

static func mesa(s: Object) -> bool:
	return s.loc=="casa" and s.tool_name()=="mao" and s.alvo() in [Vector2i(2,6),Vector2i(1,9),Vector2i(2,9)]

static func separar(st: Dictionary) -> void:
	st.erase(MUDANCA)
	st.erase(PEDIDO)

static func amanhecer(s: Object) -> void:
	var st: Dictionary = s.prog.stats
	if st.get(MUDANCA,-1)==s.day-1:
		s.log.append("aviso:Teo trouxe o cesto de pesca. Procure-o em casa ao amanhecer.")
	if st.has(PEDIDO) and s.day-st[PEDIDO]>=7:
		st.erase(PEDIDO)
		st[FILHA] = s.day
		s._ev("chegada_mialy")
		s.log.append("aviso:A pequena Mialy chegou! Use a mão na mesa de casa.")
	if st.has(FILHA) and s.day-st[FILHA] in [14,28]:
		s.log.append("aviso:Mialy aprendeu algo novo. Visite a mesa de casa.")

static func pode_trocar(s: Object) -> bool:
	if fase(s)<2 or not mesa(s):
		return false
	var st: Dictionary=s.prog.stats
	var safra: int=st.get(s.Hortas.chave("casa","colheita"),0)
	return safra>=st[FILHA]+28 and safra>st.get(TROCA,0) and st.get(TEMPO,0)!=s.day

static func propor(s: Object, acao: String) -> String:
	var st: Dictionary = s.prog.stats
	if acao=="morar" and st.has(VOTOS) and not st.has(MUDANCA) and s.prog.nivel_mel("casa")>=1:
		st[MUDANCA] = s.day
		return "Teo aceitou. Amanhã ele traz o cesto do cais."
	if acao=="cancelar" and st.has(PEDIDO):
		st.erase(PEDIDO)
		return "O pedido foi retirado. Vocês podem conversar de novo."
	if acao=="sair" and st.has(MUDANCA) and not st.has(PEDIDO):
		separar(st)
		s.vizinhos.morar(false)
		if s.loc=="teo":
			s.vizinhos.preparar_residencia(s.loc,s._celulas_do_pe())
		return "Teo volta à casa do cais. Os votos continuam."
	if not mesa(s):
		return ""
	if acao=="adotar" and st.has(MUDANCA) and s.day-st[MUDANCA]>=7 and not st.has(PEDIDO) and not st.has(FILHA) and not s.vizinhos.residente("casa").is_empty():
		st[PEDIDO] = s.day
		return "Pedido entregue. A chegada está prevista em sete dias."
	if acao=="ceia" and juntos(s) and not s.vizinhos.residente("casa").is_empty() and st.get(MESA,0)!=s.day and s.energy<s.energia_max():
		if not Tx.lotes(s,["inv"],[{"laranja":1}],[{}]).ok:
			return ""
		st[MESA] = s.day
		s.energy = mini(s.energia_max(),s.energy+20)
		return "Teo descasca a fruta numa espiral só. Vocês descansam."
	if acao=="trocar" and pode_trocar(s):
		if not Tx.lotes(s,["inv"],[{"nabo":1}],[{"semente_nabo":2}]).ok:
			return ""
		st[TEMPO]=s.day
		st[TROCA]=s.day
		s._ev("troca_mialy")
		return "Mialy conta as sementes de Soa. Uma para cada um plantar!"
	var n := fase(s)
	if n<0 or acao!=CUIDADOS[n] or st.get(TEMPO,0)==s.day:
		return ""
	if n==2:
		var alvo: Variant = null
		for c in s.soil:
			var p: Dictionary = s.soil[c]
			if p.cultura!="" and not p.molhado and p.idade<s.Defs.CROPS[p.cultura].dias:
				alvo = c
				break
		if alvo==null:
			return ""
		Solo.regar(s.soil[alvo])
		st[HORTA] = s.day
	st[TEMPO] = s.day
	return ["Você canta baixinho. Os dedos de Mialy apertam o seu.","Mialy faz um barco de folhas. Hoje a mesa virou rio.","Vocês regaram uma muda. Mialy quer medir a folha amanhã."][n]

static func fala(s: Object) -> String:
	if fase(s)>=0:
		return ["O barulho das ondas acalma Mialy. Já reparou?","Achei uma folha na bota. Mialy anda fazendo barcos.","Ela mede as mudas com meu fio de pesca."][fase(s)]
	if s.prog.stats.has(PEDIDO):
		return "Separei a canção que meu pai cantava no barco."
	if s.minute<420:
		return "Pus água no fogo. Ainda dá tempo de comer antes da maré."
	if s.clima in ["chuva","neve"]:
		return "Hoje vou remendar a rede aqui. Senta comigo?"
	return "Guardei duas conchas da volta. Uma para cada lado da cama."

static func validar(st: Dictionary, dia: int, carreira: bool) -> bool:
	for k in st:
		if k.begins_with("lar_") and (not carreira or k not in [MUDANCA,PEDIDO,FILHA,TEMPO,HORTA,MESA,TROCA] or not Solo.inteiro(st[k],1,dia)):
			return false
	if st.has(MUDANCA) and (not st.has(VOTOS) or st[MUDANCA]<st[VOTOS]):
		return false
	if st.has(PEDIDO) and (st.has(FILHA) or not st.has(MUDANCA) or st[PEDIDO]<st[MUDANCA]+7 or dia-st[PEDIDO]>=7):
		return false
	if st.has(TEMPO) and (not st.has(FILHA) or st[TEMPO]<st[FILHA]):
		return false
	if st.has(TROCA):
		var safra: int=st.get("horta_vila_colheita_casa",0)
		if not st.has(TEMPO) or st[TROCA]>st[TEMPO] or st[TROCA]<st[FILHA]+28 or safra<st[FILHA]+28:
			return false
	return not st.has(HORTA) or (st.has(TEMPO) and st[HORTA]<=st[TEMPO] and st[HORTA]>=st[FILHA]+28)
