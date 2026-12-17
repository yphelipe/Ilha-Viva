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
}
"""
var queda: Sprite2D
var pulso := 0.0

static func _por(pai: Node2D, id: String, x: int, pe: int, raio: float) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.name = id
	sp.texture = Art.tex("sprites/"+id)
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
	for c in [Vector2i(105,10), Vector2i(106,10), Vector2i(102,12), Vector2i(103,12)]:
		terra.erase(c)

func montar(w: Object) -> void:
	# O bosque por trás do maciço ocupa só as três primeiras fiadas
	# sólidas. A sarjeta de água desemboca abaixo do último degrau.
	_por(w.mundo,"pinheiro_a",100*T,36,0)
	_por(w.mundo,"bambu_f1",102*T,34,0)
	_por(w.mundo,"oficio_serra_barranco",104*T,31,0)
	_por(w.mundo,"palmeira_rafia_f1",106*T,42,0)
	_por(w.mundo,"pinheiro_a",108*T,42,0)
	_por(w.mundo,"bambu_f1",110*T,36,0)
	_por(w.mundo,"oficio_serra_barranco",111*T,45,0)
	_por(w.mundo,"pandano_f1",113*T+5,44,0)
	_por(w.mundo,"samambaia_f1",114*T+5,21,0)
	_por(w.mundo,"oficio_serra_barranco",100*T+12,61,22)
	_por(w.mundo,"escarpa_1712",103*T+10,68,37)
	_por(w.mundo,"gruta_1712",108*T-3,64,30)
	_por(w.mundo,"oficio_serra_urze",110*T,66,15)
	_por(w.mundo,"samambaia_f1",101*T-3,69,11)
	_por(w.mundo,"oficio_serra_quartzito",102*T+2,69,10)
	_por(w.mundo,"arbusto_c",105*T+7,69,9)
	_por(w.mundo,"oficio_serra_quartzito",106*T,70,10)
	_por(w.mundo,"samambaia_f1",114*T+6,71,12)
	queda = _por(w.mundo,"cachoeira_1712",112*T+8,81,0)
	_por(w.terreno,"oficio_mangue_passarela",112*T+8,101,0)
	var shader := Shader.new()
	shader.code = AGUA
	var mat := ShaderMaterial.new()
	mat.shader = shader
	queda.material = mat

func atualizar(w: Object, dt: float) -> void:
	if not is_instance_valid(queda) or w.sim.loc != "fazenda":
		return
	if not Rect2(89*T,0,39*T,17*T).has_point(w.sim.pos):
		return
	var anterior := floori(pulso)
	pulso = fposmod(pulso + dt*9.0,4.0)
	if anterior != floori(pulso):
		queda.material.set_shader_parameter("fase",floorf(pulso))
