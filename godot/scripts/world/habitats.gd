extends RefCounted
## Composição visual sobre as âncoras do mapa. Preserva os identificadores
## de coleta, a altura de ordenação e a categoria física de cada apoio.
const PLANTIO={
	# Pátio de descarga. Uma copa ao fundo e porte baixo nas duas
	# bordas do acesso. Os três pés sólidos e a trilha ficam no lugar.
	"mb_mangueira_080":"cafeeiro","mb_mangueira_118":"hibisco",
	"varv15":"pandano",
	# Ribeirão. Quebra da cortina de copas entre a água e a mata.
	# Só âncoras sem ação. Cada pé continua na mesma célula sólida.
	"vleste1":"ravenala","coco_v0":"cafeeiro","vleste4":"acacia",
	"rafia_v1":"cafeeiro","bugan_v1":"samambaia",
	"mb_mangueira_051":"tamarindo","mb_mangueira_065":"cafeeiro",
	"mb_mangueira_025":"ravenala","mb_mangueira_037":"acacia",
	"mb_bananeira_050":"cafeeiro","mb_bananeira_024":"samambaia",
	"mb_ravenala_031":"cafeeiro","mb_arbusto_083":"samambaia",
	"mb_arbusto_095":"hibisco","mb_arbusto_108":"samambaia",
	# Restinga. Copa na faixa abrigada, moita e espigas junto ao sal.
	"pc_frangipani_1":"pandano","pc_coqueiro_1":"tamarindo", "pc_pervinca_2":"salina", "pc_capim_alto_2":"duna",
	# Mirante e entrada do apiário. As cinco raízes sólidas mantêm o pé,
	# mas o perfil baixo libera o guarda-corpo, as caixas e o degrau.
	"mb_mangueira_079":"samambaia","mb_mangueira_072":"urze",
	"mb_jacaranda_116":"barranco","mb_pandano_074":"roselha",
	# Mata. Flores silvestres baixas e colhíveis no corredor sombreado.
	"mb_girassol_313":"pervinca","mb_girassol_314":"pervinca",
	"mb_girassol_315":"hibisco","mb_girassol_316":"pervinca",
	"mb_girassol_317":"hibisco","mb_arbusto_110":"samambaia",
	"mb_arbusto_113":"samambaia","mb_hibisco_119":"quartzito",
	"mb_palmeira_rafia_067":"tamarindo","mb_ravenala_071":"acacia",
	# Garganta do lago. A mata perde as touceiras altas na subida.
	# Urze, pedra e roselha só nas raízes já sólidas. Juncos livres.
	"mb_bananeira_003":"urze","mb_tamarindo_063":"quartzito",
	"mb_ravenala_027":"urze","serra_orla_0":"quartzito",
	"mb_arbusto_107":"urze","mb_samambaia_240":"roselha",
	"serra_orla_2":"quartzito","mb_bambu_019":"urze",
	"mb_arbusto_104":"roselha","mb_palmeira_rafia_044":"urze",
	"mb_bananeira_016":"quartzito","mb_palmeira_rafia_055":"roselha",
	# Lago doce. Pontas altas nas reentrâncias, juncos curtos no pesqueiro.
	"mb_junco_258":"taboa","mb_junco_262":"taboa","mb_junco_265":"taboa",
	"mb_ravenala_009":"pandano","mb_bambu_077":"palmeira_rafia",
	"mb_arbusto_098":"samambaia","mb_arbusto_101":"samambaia",
	# Quintal cultivado, abrigo frutífero e flores da varanda.
	"arv15":"mangueira","hibisco_q3":"pervinca","jacaranda_q0":"pervinca",
	"hibisco_q0":"buganvilia",
	# Lotes. Cerca viva de café e flores conduzidas do lado da praça.
	# A palmeira do eixo do portão ocultava as folhas da varanda.
	# O maciço alto fica na lateral. As plantas baixas preservam o vão.
	"banana_v1":"cafeeiro","hibisco_v5":"samambaia","varb2":"pervinca",
	"hibisco_v4":"buganvilia","hibisco_v3":"pervinca",
	"frangi_v0":"jacaranda","banana_v2":"pervinca",
	"jacaranda_v2":"cafeeiro","cafe_v0":"hibisco","cafe_v2":"samambaia"
}
static func visual(o:Dictionary)->Dictionary:
	if not PLANTIO.has(o.id):
		return o
	var v:=o.duplicate()
	v.tipo=PLANTIO[o.id]
	return v

# Sub-bosque em pés já ocupados. Folhas baixas no mesmo grupo de
# oclusão, sem novo obstáculo nem esconder um item de coleta.
const BASES={
	"pc_coqueiro_1":["samambaia_f1",-15,0],
	"pc_coqueiro_2":["pervinca_f1",11,0],
	"mb_mangueira_072":["samambaia_f1",11,0],
	"mb_pandano_023":["arbusto_c",-12,1],
	"mb_palmeira_rafia_067":["pervinca_f1",9,1],
	"mb_tamarindo_002":["samambaia_f1",-10,0],
	"mb_bambu_068":["junco_b",-8,-3],
	"mb_arbusto_098":["junco_b",6,0],
	"mb_junco_267":["taboa_a",7,0],
	"mb_taboa_248":["junco_b",10,1],
	"arv15":["mov_rural_vaso",9,0],
	"cafe_v1":["pervinca_f1",7,0],
	"frangi_v0":["mov_rural_vaso",7,0],
}
static func sub_bosque(w:Object,original:Dictionary,no:Node2D):
	if not BASES.has(original.id): return
	var grupo:Array=BASES[original.id]
	var sp:=Sprite2D.new()
	sp.texture=w.Art.tex("sprites/"+grupo[0])
	sp.centered=false
	sp.position=Vector2(original.x*16+8+grupo[1]-floori(sp.texture.get_width()*0.5),grupo[2]-sp.texture.get_height())
	if grupo[0]!="mov_rural_vaso":
		sp.material=w.materiais_regionais[1]
	var tronco:Sprite2D=no.get_child(-1)
	sp.position-=tronco.position
	tronco.add_child(sp)
