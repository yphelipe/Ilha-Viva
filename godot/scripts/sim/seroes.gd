extends RefCounted
## As páginas seguem os contadores históricos da carreira. Ler o álbum
## não cria chaves, consome itens ou altera o relacionamento com ninguém.
const Solo = preload("res://scripts/sim/manejo_solo.gd")
const Viveiro = preload("res://scripts/sim/viveiro_comunitario.gd")
const Mares = preload("res://scripts/sim/feira_mares.gd")

const CAPITULOS := {
	"roca": {
		"titulo":"Terra molhada", "pista":"Regue um canteiro com o regador.",
		"autor":"Almir", "requer":["regar"],
		"bilhete":"Aquele amassado no regador foi a curva da cerca. Antes de sair com ele amanhã, veja se a chuva já fez a sua parte."
	},
	"aves": {
		"titulo":"O último poleiro", "pista":"Recolha ovos na porta do galinheiro.",
		"autor":"Lúcia", "requer":["ovos"],
		"bilhete":"A mais quietinha sempre me engana. Quando vou embora, lá vem o cacarejo. Confira o cocho antes de escurecer."
	},
	"pesca": {
		"titulo":"Linha de prata", "pista":"Fisgue um peixe e traga para a margem.",
		"autor":"Teo", "requer":["pescou"],
		"bilhete":"Vi a linha brilhar de longe. Quando a margem ficar quieta, troque de lugar. Tem outro cardume no baixio."
	},
	"cozinha": {
		"titulo":"Fogo baixo", "pista":"Cozinhe um prato com os seus ingredientes.",
		"autor":"Bento", "requer":["cozinhou"],
		"bilhete":"O cheiro chegou antes de você. Guarde dois ovos na despensa. Amanhã dá pra fazer uma omelete antes de sair."
	},
	"pomar": {
		"titulo":"Doce de sol", "pista":"Colha laranjas no verão ou no outono.",
		"autor":"Lúcia", "requer":["colher_fruta"],
		"bilhete":"Deixei uma casca secando na janela. Agora a sala inteira cheira ao seu pomar. Daqui a uns dias, olhe os galhos de novo."
	},
	"vila": {
		"titulo":"Varanda acesa", "pista":"Converse com Teo e com Lúcia.",
		"autor":"Teo", "requer":["conversou_teo","conversou_lucia"],
		"bilhete":"A Lúcia disse que você passou lá também. A gente puxou mais uma cadeira pra varanda. Guarda um tempinho pra nós?"
	},
	"viveiro": {
		"titulo":"Folha nova", "pista":"Entregue à vila um lote de mudas do viveiro.",
		"autor":"Lúcia", "requer":[Viveiro.TOTAL],
		"bilhete":"Hoje distribuí a última das suas mudas. Se quiser plantar as próximas em casa, recolha o lote no próprio canteiro."
	},
	"mares": {
		"titulo":"Lanternas no cais", "pista":"Retire sua parte na banca da Feira das Marés.",
		"autor":"Teo", "requer":[Mares.TOTAL],
		"bilhete":"A última canoa já voltou. Amanhã, quando a água baixar, procure nossas marcas nas pedras. Vou deixar a lanterna acesa."
	}
}

static func liberado(s: Object, id: String) -> bool:
	if s == null or not CAPITULOS.has(id) or s.carreira.is_empty():
		return false
	for chave in CAPITULOS[id].requer:
		if not Solo.inteiro(s.prog.stats.get(chave),1,1000000000):
			return false
	return true

static func total(s: Object) -> int:
	var n := 0
	for id in CAPITULOS:
		n += int(liberado(s,id))
	return n
