extends RefCounted
## Iluminação de serviço. O próprio desenho PixelLab determina onde há vidro.
## Cada instância pertence à fachada para respeitar mudança de sala e oclusão.
const Luzes = preload("res://scripts/world/luzes_locais.gd")
const CASAS := {
	"casa": [Vector2i(128,104),Vector2(63,94),83.0,0.85,0],
	"galinheiro": [Vector2i(92,67),Vector2(65,52),30.0,0.35,1],
	"casa_teo": [Vector2i(103,98),Vector2(32,95),68.0,0.72,2],
	"mercearia": [Vector2i(126,113),Vector2(93,111),80.0,0.72,3],
}
const VIDRO := """
shader_type canvas_item;
render_mode unshaded;
uniform int casa = 0;
uniform float forca = 0.0;
bool dentro(vec2 p, vec4 rect) {
	return p.x>=rect.x && p.y>=rect.y && p.x<rect.z && p.y<rect.w;
}
void fragment(){
	vec2 p=floor(UV/TEXTURE_PIXEL_SIZE);
	vec4 base=texture(TEXTURE,UV);
	bool janela=false;
	float alto=0.0;
	if(casa==0){
		// Vãos da casa_d, sem iluminar marco, travessas, vasos e persianas.
		bool lado=dentro(p,vec4(30.,62.,40.,74.))||dentro(p,vec4(88.,62.,98.,74.));
		janela=lado && p.x!=35. && p.x!=93. && p.y!=67. && base.r<0.16;
		alto=(74.-p.y)/12.;
	}else if(casa==1){
		janela=dentro(p,vec4(41.,50.,56.,61.)) && p.x!=48. && p.y!=55. && base.b>0.55;
		alto=(61.-p.y)/11.;
	}else if(casa==4){
		janela=dentro(p,vec4(41.,50.,52.,59.)) && p.x!=46. && p.y!=54. && base.b>0.55;
		alto=(59.-p.y)/9.;
	}else if(casa==2){
		janela=(dentro(p,vec4(14.,58.,21.,67.))||dentro(p,vec4(70.,59.,78.,68.))) && base.r<0.3 && base.b<0.28;
		alto=(72.-p.y)/13.;
	}else{
		janela=(dentro(p,vec4(17.,78.,54.,92.))||dentro(p,vec4(88.,82.,99.,94.))) && base.b>0.51 && base.b>base.r;
		alto=(94.-p.y)/16.;
	}
	vec3 calor=mix(vec3(0.94,0.49,0.19),vec3(1.0,0.87,0.53),clamp(alto,0.,1.));
	COLOR=vec4(calor,janela ? COLOR.a*forca : 0.0);
}
"""
var pontos := {}
var _shader: Shader
var _perfil: GradientTexture2D
var _brilho: CanvasItemMaterial
var _tempo := -1
var _fora := false
var _ligada := true

func incluir(id: String, base: Sprite2D) -> void:
	if not CASAS.has(id) or pontos.has(id):
		return
	var dados: Array = CASAS[id]
	if base.texture.get_size() != Vector2(dados[0]) or base.flip_h:
		return
	if not _shader:
		_shader = Shader.new()
		_shader.code = VIDRO
		_perfil = Luzes.textura()
		# Perfil radial partilhado, combinado só no retângulo de cada porta.
		# O fundo não precisa receber luzes dinâmicas em todos os materiais.
		_brilho = CanvasItemMaterial.new()
		_brilho.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_brilho.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var janela := Sprite2D.new()
	janela.centered = false
	janela.name = "Vidro"
	janela.texture = base.texture
	janela.visible = false
	var vidro := ShaderMaterial.new()
	vidro.shader = _shader
	vidro.set_shader_parameter("casa",dados[4])
	janela.material = vidro
	base.add_child(janela)
	var luz := Sprite2D.new()
	luz.name = "LuzDaEntrada"
	luz.visible = false
	luz.position = dados[1]
	luz.texture = _perfil
	luz.scale = Vector2.ONE * (float(dados[2])/64.0)
	luz.material = _brilho
	luz.self_modulate = Color(0.51,0.238,0.063,0.0)
	base.add_child(luz)
	pontos[id] = {"luz":luz,"janela":janela,"energia":dados[3],"material":vidro}

func atualizar(s: Object, exterior: bool, ligada: bool = true) -> void:
	# Nem alocação nem atualização dos materiais se o relógio não avançou.
	var t := int(s.minute)
	if t == _tempo and exterior == _fora and ligada == _ligada:
		return
	_tempo = t
	_fora = exterior
	_ligada = ligada
	var f := Luzes.intensidade(t) if exterior and ligada else 0.0
	for id in pontos:
		var p: Dictionary = pontos[id]
		var lampada: Sprite2D = p.luz
		var luz := f
		if id == "mercearia" and not s.lay.sala_aberta("mercearia",s.minute):
			luz = 0.0
		if luz < 0.002 and not lampada.visible:
			continue
		lampada.visible = luz >= 0.002
		lampada.self_modulate.a = p.energia*luz if lampada.visible else 0.0
		p.janela.visible = lampada.visible
		p.material.set_shader_parameter("forca",luz*0.94)
