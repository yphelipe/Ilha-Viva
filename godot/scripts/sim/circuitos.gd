extends RefCounted
## Duas encomendas permanentes. O endereço vem da própria rota da ilha.
const Tx = preload("res://scripts/sim/estoque_tx.gd")
const Gado = preload("res://scripts/sim/gado.gd")
const Solo = preload("res://scripts/sim/manejo_solo.gd")
const Lar = preload("res://scripts/sim/lar.gd")
const CHAVE := "circuito_"
const DEBULHA := "circuito_debulha"
const PAUSA := "circuito_descanso"
const ROTAS := [["casa","pasto","pomar","rancho","cozinha"],["nascente","lago","clareira","enseada","acampamento"]]
# título, hora inicial/final, materiais, resposta, clima aberto
const POSTOS := {
	"casa":["Separar grãos · 1 milho",6,26,{"milho":1},"Vola pesa as espigas secas na mão. Esta serve para a mistura.",false],
	"pasto":["Montar saleiro · 2 pedras",6,26,{"pedra":2},"A base alta mantém o sal longe do barro.",false],
	"pomar":["Testar a polpa · 1 laranja",6,26,{"laranja":1},"Vola separa a casca. O bagaço vai secar numa peneira.",false],
	"rancho":["Ajustar cocho · 2 madeiras",6,26,{"madeira":2},"Uma tábua mais baixa deixa espaço para as crias.",false],
	"cozinha":["Ensinar a mistura",8,18,{},"Vola abriu a ronda. Use este caderno perto de casa.",false],
	"nascente":["Escutar a rã-tomate",17,23,{},"Um chamado grave vem da lama. Deixe as folhas por cima.",false],
	"lago":["Seguir a martim-pescadora",6,11,{},"Um mergulho azul. O galho sobre a água é seu poleiro.",true],
	"clareira":["Localizar o fody vermelho",6,10,{},"O fody sacode a haste. As sementes caem junto ao capim.",true],
	"enseada":["Ver a garça na maré rasa",14,19,{},"Ela ergue o pé devagar. Até os peixes perdem seu rastro.",true],
	"acampamento":["Entregar caderno de campo",6,20,{},"Tovo marcou quatro pontos de descanso junto aos animais.",false]
}

static func total(s: Object, rota: int) -> int:
	var n := 0
	for id in ROTAS[rota]:
		n += int(s.prog.stats.has(CHAVE+id))
	return n

static func perto(s: Object,id: String) -> bool:
	if s.loc!="fazenda" or not POSTOS.has(id):
		return false
	var p: Array = s.lay.mundo.destinos[id]
	var d: Vector2i = s.celula()-Vector2i(p[0],p[1])
	return absi(d.x)+absi(d.y)<=2

static func motivo(s: Object,id: String) -> String:
	if s.carreira.is_empty() or not POSTOS.has(id):
		return "Indisponível"
	if s.prog.stats.has(CHAVE+id):
		return "Feito"
	for r in 2:
		if ROTAS[r].back()==id and total(s,r)<4:
			return "Faltam %d" % (4-total(s,r))
	if not perto(s,id):
		return "Guiar"
	var a: Array = POSTOS[id]
	if s.minute<a[1]*60 or s.minute>=a[2]*60:
		return "Fora de hora"
	if a[5] and s.clima in ["chuva","neve"]:
		return "Aguarde o sol"
	for k in a[3]:
		if s.inv.get(k,0)<a[3][k]:
			return "Sem material"
	return "Fazer" if not a[3].is_empty() else ("Entregar" if id in ["cozinha","acampamento"] else "Observar")

static func executar(s: Object,id: String) -> bool:
	if motivo(s,id) not in ["Fazer","Observar","Entregar"]:
		return false
	if not Tx.lotes(s,["inv"],[POSTOS[id][3]],[{}]).ok:
		return false
	s.prog.stats[CHAVE+id] = s.day
	if id=="cozinha":
		s._ev("mistura_vola")
	elif id=="acampamento":
		s._ev("abrigos_tovo")
	return true

static func debulhar(s: Object) -> bool:
	if not perto(s,"cozinha") or total(s,0)!=5 or s.minute<480 or s.minute>=1080:
		return false
	if s.prog.stats.get(DEBULHA,0)==s.day:
		return false
	if not Tx.lotes(s,["inv"],[{"milho":1}],[{"semente_milho":3}]).ok:
		return false
	s.prog.stats[DEBULHA]=s.day
	return true

static func racoes(s: Object) -> int:
	var n: int = s.racao_pendente_aves()
	for z in s.gado:
		if not Gado.alimentada(z,s.day):
			n += Gado.RACAO_POR_ZEBU
	return n

static func ronda(s: Object,previsto: int) -> bool:
	if not perto(s,"casa") or total(s,0)!=5 or previsto<=0 or previsto!=racoes(s):
		return false
	if not Tx.lotes(s,["inv"],[{"racao":previsto}],[{}]).ok:
		return false
	if s.alimentar_bando(s.racao_pendente_aves())>0:
		s._ev("alimentar")
	for z in s.gado:
		if not Gado.alimentada(z,s.day):
			Gado.alimentar(z,s.day)
			s._ev("alimentou_zebu")
	return true

static func descansar(s: Object) -> String:
	if total(s,1)!=5 or s.prog.stats.get(PAUSA,0)==s.day or s.energy>=s.energia_max():
		return ""
	for id in ROTAS[1].slice(0,4):
		if perto(s,id):
			s.prog.stats[PAUSA] = s.day
			s.energy = mini(s.energy+15,s.energia_max())
			if Lar.fase(s)>=2:
				return "Mialy desenha a trilha com um graveto enquanto vocês descansam."
			return "Você fica em silêncio e escuta a água e as folhas."
	return ""

static func validar(st: Dictionary,dia: int,carreira: bool) -> bool:
	for k in st:
		if not String(k).begins_with(CHAVE):
			continue
		if not carreira or not Solo.inteiro(st[k],1,dia):
			return false
		if k==DEBULHA:
			if st.get(CHAVE+"cozinha",dia+1)>st[k]:
				return false
		elif k==PAUSA:
			if st.get(CHAVE+"acampamento",dia+1)>st[k]:
				return false
		elif not POSTOS.has(String(k).trim_prefix(CHAVE)):
			return false
	for rota in ROTAS:
		var fim: String = CHAVE+rota.back()
		if st.has(fim):
			for id in rota.slice(0,4):
				if st.get(CHAVE+id,dia+1)>st[fim]:
					return false
	return true
