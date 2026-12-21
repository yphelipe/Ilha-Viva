extends RefCounted
## A falésia fecha a borda norte, com boca de observação no vão e uma
## queda a leste sobre a cabeceira do lago. As três bases são sólidas
## no próprio layout. Não há porta nem passagem atrás do paredão.
const Art = preload("res://scripts/art.gd")
const Sombra = preload("res://scripts/world/sombra.gd")
const T := 16
const AGUA := """
shader_type canvas_item;
uniform float fase = 0.0;
varying vec4 luz;
void vertex() {
	luz = COLOR;
}
bool agua(vec4 c) {
	return c.a>0.8 && c.b>c.r+0.10 && c.g>c.r+0.08;
}
void fragment() {
	// Só deslocar pixels entre duas amostras de água da mesma coluna.
	// A pedra, a silhueta e a espuma das margens ficam fixas.
	vec4 a = texture(TEXTURE,UV);
	vec2 p = floor(UV/TEXTURE_PIXEL_SIZE);
	float dy = mod(fase+floor(p.x/5.),4.);
	vec4 b = texture(TEXTURE,UV-vec2(0.,dy)*TEXTURE_PIXEL_SIZE);
	if (agua(a) && agua(b)) { COLOR = b * luz; }
	// No leito, os quatro últimos pixels de espuma deixam transparecer
	// a cor do lago (ou do gelo). Não se desloca a silhueta.
	COLOR.a *= clamp((1.0/TEXTURE_PIXEL_SIZE.y-p.y)*0.2,0.0,1.0);
}
"""
var queda: Sprite2D
var pulso := 0.0

static func _por(pai: Node2D, id: String, x: int, pe: int, raio: float) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.name = id
	var arte := id
	if id == "escarpa_1712":
		arte = "r21_talude_%d" % ((x + pe) % 3)
	elif id == "oficio_mangue_passarela":
		arte = "r21_travessia"
	sp.texture = Art.tex("sprites/"+arte)
	sp.centered = false
	sp.offset = Vector2(-sp.texture.get_width()/2,-sp.texture.get_height()).round()
	sp.position = Vector2(x,pe)
	if raio > 0:
		var sombra := Sombra.new(raio,4,0.27)
		sombra.position.y = -2
		sp.add_child(sombra)
	pai.add_child(sp)
	return sp

## Na floresta úmida o capim acompanha os dois braços do caminho.
## Antes do autotiling, retirar só o acostamento e as sobras de terra
## ao lado do banco e da raiz. A malha de circulação permanece intacta.
func contornar_raizes(lay: Object, terra: Dictionary) -> void:
	for x in range(92,120):
		for y in range(4,16):
			var c := Vector2i(x,y)
			if lay.terreno(c) == "g":
				terra.erase(c)
	for c in [Vector2i(106,4), Vector2i(105,10), Vector2i(106,10), Vector2i(108,10),
			Vector2i(102,12), Vector2i(103,12), Vector2i(100,12), Vector2i(99,13)]:
		terra.erase(c)
	# Marcas de passagem entre a boca da gruta e a travessia.
	for x in range(108,111):
		terra[Vector2i(x,5)] = true

## Lances de pedra entre dois patamares. O filete de alvenaria vem do
## arco da praça, na escala original. Cada degrau é atravessável e integra
## o chão, nunca a ordenação dos objetos sobre os pés do jogador.
static func _lance(chao: Node2D, centro: int, topo: int, n: int, sentido: int) -> void:
	for i in n:
		var largura := 17 + i + (i % 2)
		var sp := _por(chao,"arco_praca_1712",centro+i*sentido,topo+i*7,0)
		sp.region_enabled = true
		# Quatro cortes diferentes da junta iluminada do arco.
		sp.region_rect = Rect2(17*i,13,largura,7)
		sp.offset = Vector2(-floori(largura*0.5),0)

func _patamares(w: Object) -> void:
	_lance(w.terreno,102*T+6,109,4,-2)
	_lance(w.terreno,107*T+6,98,3,1)
	_lance(w.terreno,107*T+10,129,4,-1)
	# Os apoios ficam nas células sólidas. A urze e o quartzito
	# ocupam a crista. A samambaia fica na garganta úmida da queda.
	_por(w.mundo,"escarpa_1712",102*T+3,35,0).flip_h = true
	_por(w.mundo,"oficio_rota_samambaia",100*T,23,0)
	_por(w.mundo,"oficio_serra_urze",101*T,36,0)
	_por(w.mundo,"escarpa_1712",100*T+13,60,19)
	_por(w.mundo,"oficio_rota_samambaia",99*T+5,64,11)
	_por(w.mundo,"escarpa_1712",103*T+9,68,36)
	_por(w.mundo,"oficio_rota_samambaia",104*T-9,66,12)
	_por(w.mundo,"oficio_serra_roselha",102*T+2,63,8)
	_por(w.mundo,"oficio_mangue_suculenta",101*T+6,67,7)
	_por(w.mundo,"oficio_rota_ramagem",105*T+7,38,0)
	_por(w.mundo,"escarpa_1712",108*T+5,28,0)
	_por(w.mundo,"oficio_serra_urze",109*T+4,31,0)
	_por(w.mundo,"gruta_1712",108*T-4,64,30)
	_por(w.mundo,"oficio_mangue_suculenta",105*T+7,66,7)
	_por(w.mundo,"oficio_serra_quartzito",106*T,65,10)
	# O vão livre começa na coluna 115. Não projetar a pedra sobre a
	# margem jogável nem ocultar quem contorna o maciço por nordeste.
	var face := _por(w.mundo,"escarpa_1712",114*T+5,53,0)
	var largura := 115*T - int(face.position.x+face.offset.x)
	face.name = "EscarpaLeste"
	face.flip_h = true
	face.region_enabled = true
	face.region_rect = Rect2(face.texture.get_width()-largura,0,largura,face.texture.get_height())
	_por(w.mundo,"oficio_rota_samambaia",113*T+8,18,0)
	_por(w.mundo,"oficio_serra_roselha",114*T+7,38,6)
	_por(w.mundo,"oficio_pesqueiro_seixos",114*T-3,77,10)
	_por(w.mundo,"oficio_serra_urze",113*T+12,67,9)
	_por(w.mundo,"oficio_rota_ramagem",110*T+11,23,0)
	_por(w.mundo,"escarpa_1712",110*T+2,54,0)
	_por(w.mundo,"oficio_serra_urze",110*T+6,59,10)
	_por(w.mundo,"oficio_serra_quartzito",110*T+10,69,10)
	_por(w.mundo,"oficio_serra_roselha",110*T-2,72,8)
	_por(w.mundo,"oficio_rota_samambaia",114*T-3,79,12)

## Da crista até o brejo. Quem anda pela borda norte passa atrás
## das copas. Associar copa e moita ao mesmo pé sólido e à mesma
## regra de transparência do restante da mata.
static func _orla_leste(w: Object) -> void:
	# A antiga borda do mapa é uma faixa de passagem. Levar os juncos
	# decorativos ao sopé da encosta para não encobrir o rosto em y=0.
	for id in ["mb_taboa_251","mb_taboa_268","mb_taboa_254","mb_junco_259"]:
		for filho in w.objetos_nodes[id].get_children():
			filho.position.y -= 2*T
	_por(w.mundo,"oficio_rota_samambaia",115*T+7,0,0)
	_por(w.mundo,"oficio_mangue_suculenta",121*T+4,-3,0)
	for par in [
		["mb_palmeira_rafia_044","oficio_rota_ramagem"],
		["mb_bananeira_016","oficio_rota_samambaia"],
		["mb_palmeira_rafia_055","oficio_encosta_sombreiro"],
	]:
		var pe: Node2D = w.objetos_nodes[par[0]]
		var base: Sprite2D = pe.get_child(-1)
		var copa := Sprite2D.new()
		copa.texture = Art.tex("sprites/"+par[1])
		copa.centered = false
		copa.position = base.position + base.texture.get_size()*Vector2(0.5,1.0)
		copa.position -= copa.texture.get_size()*Vector2(0.5,1.0)
		copa.position = copa.position.round()
		pe.add_child(copa)
		pe.move_child(copa,base.get_index())
		w.paisagem.registrar(copa,pe.position.y)
		w.paisagem.registrar(base,pe.position.y)

func montar(w: Object) -> void:
	_patamares(w)
	_orla_leste(w)
	# Os juncos decorativos continuam na borda de água, sem avançar
	# nos degraus da curva nem esconder os pés na subida.
	for id in ["mb_junco_244","mb_junco_257"]:
		w.objetos_nodes[id].position.x += 6
	# A garganta liga o riacho à crista. A queda termina atrás do
	# passadiço e a espuma sai sob as tábuas, sem cobrir o tabuleiro.
	var garganta := _por(w.mundo,"cachoeira_1712",112*T+8,10,0)
	garganta.region_enabled = true
	garganta.region_rect = Rect2(9,10,36,22)
	garganta.offset = Vector2(-24,-22)
	queda = _por(w.mundo,"cachoeira_1712",112*T+8,80,0)
	var vazao := _por(w.terreno,"cachoeira_1712",112*T+8,107,0)
	vazao.region_enabled = true
	vazao.region_rect = Rect2(0,56,64,24)
	vazao.offset.y = -24
	_por(w.terreno,"oficio_mangue_passarela",112*T+8,101,0)
	var shader := Shader.new()
	shader.code = AGUA
	var mat := ShaderMaterial.new()
	mat.shader = shader
	garganta.material = mat
	queda.material = mat
	vazao.material = mat

func atualizar(w: Object, dt: float) -> void:
	if not is_instance_valid(queda) or w.sim.loc != "fazenda":
		return
	if not Rect2(89*T,0,39*T,17*T).has_point(w.sim.pos):
		return
	var anterior := floori(pulso)
	pulso = fposmod(pulso + dt*9.0,4.0)
	if anterior != floori(pulso):
		queda.material.set_shader_parameter("fase",floorf(pulso))
