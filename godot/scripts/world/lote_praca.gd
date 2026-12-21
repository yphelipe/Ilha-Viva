extends RefCounted
## Usa o mesmo id do objeto após carregar uma partida e preserva a espécie visual.
const TIPOS = ["capim_alto","flor","flor2","samambaia","pervinca","junco","taboa","aloe","hibisco","cafeeiro","girassol","salina","duna","arbusto","pedra"]
const PRACA = {
	"vpoco":"poco_barro", "vbanco1":"banco_ipe", "vbanco2":"banco_ipe",
	"vlenha1":"toras", "vlenha2":"toras", "vcaixote2":"toras",
	"v21_reserva_lenha":"toras", "vcaixote1":"caixa_feira",
	"vvaral":"varal_brisa", "vbarril3":"tonel", "vcerca":"divisa_caida"
}

static func chave(o:Dictionary, anterior:String)->String:
	if PRACA.has(o.id):
		return "sprites/r21_"+String(PRACA[o.id])
	if o.tipo in TIPOS and o.id not in ["capim_p1","mb_mangueira_037","tutor_leste"]:
		var variante := String(o.id).hash() % 2
		return "sprites/r21_ilha_%s_%d" % [o.tipo,variante]
	return anterior
