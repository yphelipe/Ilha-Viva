extends RefCounted
## Uma página de campo por destino. A gravação é uma anotação no diário,
## independente do volume do aparelho e dos arquivos de reprodução.
const Solo = preload("res://scripts/sim/manejo_solo.gd")
const CHAVE := "cancao_ilha_"
const LOCAIS := {
	"pomar": {
		"titulo":"Casca de sol", "inicio":6, "fim":12, "climas":["sol"],
		"pista":"Na primeira luz, procure a sombra da laranjeira.",
		"nota":"Uma laranja caiu no capim. A segunda bateu no cesto. Fiquei esperando a terceira."
	},
	"praca": {
		"titulo":"A volta da feira", "inicio":10, "fim":17, "climas":[],
		"pista":"No quadro da praça, repare no ritmo de quem vai e volta.",
		"nota":"Passo curto, passo longo. Marquei o compasso com a ponta da bota até alguém acompanhar."
	},
	"nascente": {
		"titulo":"Entre raízes", "inicio":7, "fim":18, "climas":["nublado","chuva"],
		"pista":"Quando o céu fechar, siga o fio de água até a nascente.",
		"nota":"De um lado, a água corre sem parar. Do outro, as raízes separam o som gota por gota."
	},
	"lago": {
		"titulo":"Círculos na água", "inicio":12, "fim":19, "climas":["sol","nublado"],
		"pista":"À tarde, observe as ondas pequenas na margem da mata.",
		"nota":"Cada peixe que sobe à tona abre uma roda. Duas delas se cruzaram bem diante dos meus pés."
	},
	"enseada": {
		"titulo":"Sal na canoa", "inicio":16, "fim":21, "climas":[],
		"pista":"No fim da tarde, vá até a curva da costa.",
		"nota":"A onda bate na madeira, volta e arrasta a areia. Deixei um espaço em branco entre os versos."
	},
	"clareira": {
		"titulo":"Vaga-lumes", "inicio":19, "fim":24, "climas":["sol","nublado"],
		"pista":"Na clareira, espere a mata escurecer sem chuva ou neve.",
		"nota":"Primeiro um ponto, depois dois. Cada luz acesa parecia responder à outra no escuro."
	}
}

static func validar(st: Dictionary, dia: int, carreira: bool) -> bool:
	for k in st:
		if String(k).begins_with(CHAVE):
			if not carreira or not LOCAIS.has(String(k).trim_prefix(CHAVE)) or not Solo.inteiro(st[k],1,dia):
				return false
	return true

static func dia_registro(s: Object, id: String) -> int:
	if s.carreira.is_empty() or not LOCAIS.has(id):
		return 0
	var dia: Variant = s.prog.stats.get(CHAVE+id,0)
	return int(dia) if Solo.inteiro(dia,1,s.day) else 0

static func liberada(s: Object, id_audio: String) -> bool:
	return id_audio.begins_with("canto_") and dia_registro(s,id_audio.trim_prefix("canto_"))>0

static func total(s: Object) -> int:
	var n := 0
	for id in LOCAIS:
		n += int(dia_registro(s,id)>0)
	return n

static func perto(s: Object, id: String) -> bool:
	if s.loc!="fazenda" or not LOCAIS.has(id) or not s.lay.mundo.destinos.has(id):
		return false
	var xy: Array = s.lay.mundo.destinos[id]
	var alvo := Vector2i(xy[0],xy[1])
	var c: Vector2i = s.celula()
	if s.lay.bloqueada(c) or s.lay.bloqueada(alvo):
		return false
	var d := alvo-c
	# Até duas casas, sem registrar de trás de uma parede ou da outra margem.
	if absi(d.x)+absi(d.y)>2:
		return false
	if absi(d.x)==1 and absi(d.y)==1:
		return not s.lay.bloqueada(Vector2i(c.x,alvo.y)) or not s.lay.bloqueada(Vector2i(alvo.x,c.y))
	return not s.lay.bloqueada(c+d.sign())

static func condicoes(id: String) -> String:
	var f: Dictionary = LOCAIS[id]
	var tempo := "qualquer tempo"
	if f.climas.size()==1:
		tempo = "sol"
	elif "chuva" in f.climas:
		tempo = "nublado ou chuva"
	elif not f.climas.is_empty():
		tempo = "sem chuva ou neve"
	return "%02dh até %02dh · %s" % [f.inicio,f.fim,tempo]

static func estado(s: Object, id: String) -> String:
	if not LOCAIS.has(id) or s.carreira.is_empty():
		return "Indisponível"
	if dia_registro(s,id)>0:
		return "Anotada"
	if not perto(s,id):
		return "Guiar"
	var f: Dictionary = LOCAIS[id]
	if s.minute<f.inicio*60 or s.minute>=f.fim*60:
		return "Fora do horário"
	if not f.climas.is_empty() and s.clima not in f.climas:
		return "Aguarde o clima"
	return "Anotar"

static func registrar(s: Object, id: String) -> bool:
	if estado(s,id)!="Anotar":
		return false
	s.prog.stats[CHAVE+id] = s.day
	return true
