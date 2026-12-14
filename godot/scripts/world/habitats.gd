extends RefCounted
## Composição visual sobre as âncoras do mapa. Preserva os identificadores
## de coleta, a altura de ordenação e a categoria física de cada apoio.
const PLANTIO={
	# Restinga. Copa na faixa abrigada, moita e espigas junto ao sal.
	"pc_coqueiro_1":"tamarindo", "pc_pervinca_2":"salina", "pc_capim_alto_2":"duna",
	# Mata. Flores silvestres baixas e colhíveis no corredor sombreado.
	"mb_girassol_313":"pervinca","mb_girassol_314":"pervinca",
	"mb_girassol_315":"pervinca","mb_girassol_316":"pervinca",
	"mb_girassol_317":"pervinca","mb_arbusto_110":"samambaia",
	"mb_arbusto_113":"samambaia","mb_hibisco_119":"cafeeiro",
	"mb_palmeira_rafia_067":"tamarindo","mb_ravenala_071":"acacia",
	# Lago doce. Pontas altas nas reentrâncias, juncos curtos no pesqueiro.
	"mb_junco_258":"taboa","mb_junco_262":"taboa","mb_junco_265":"taboa",
	"mb_arbusto_098":"samambaia","mb_arbusto_101":"samambaia",
	# Quintal cultivado, abrigo frutífero e flores da varanda.
	"arv15":"mangueira","hibisco_q3":"pervinca","jacaranda_q0":"pervinca",
	"hibisco_q0":"buganvilia",
	# Lotes. Cerca viva de café e flores conduzidas do lado da praça.
	"hibisco_v4":"buganvilia","hibisco_v3":"pervinca",
	"frangi_v0":"jacaranda","banana_v2":"acacia"
}
static func visual(o:Dictionary)->Dictionary:
	if not PLANTIO.has(o.id):
		return o
	var v:=o.duplicate()
	v.tipo=PLANTIO[o.id]
	return v
