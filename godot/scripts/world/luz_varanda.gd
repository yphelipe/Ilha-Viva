extends RefCounted
## Iluminação de serviço. O próprio desenho PixelLab determina onde há vidro.
## Cada instância pertence à fachada para respeitar mudança de sala e oclusão.
const Luzes = preload("res://scripts/world/luzes_locais.gd")
const CASAS := {
	"casa": [Vector2i(128,104),Vector2(63,94),83.0,0.85,0],
	"galinheiro": [Vector2i(90,69),Vector2(36,68),58.0,0.60,1],
	"casa_teo": [Vector2i(103,93),Vector2(35,90),68.0,0.72,2],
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
		janela=dentro(p,vec4(41.,46.,50.,55.)) && base.b>0.55;
		alto=(55.-p.y)/9.;
	}else if(casa==2){
		janela=(dentro(p,vec4(13.,59.,23.,72.))||dentro(p,vec4(48.,59.,59.,72.))) && base.b>0.51 && base.b>base.r;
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
	var luz := PointLight2D.new()
	luz.name = "LuzDaEntrada"
	luz.enabled = false
	luz.position = dados[1]
	luz.texture = _perfil
	luz.texture_scale = float(dados[2])/64.0
	luz.color = Color(1.0,0.68,0.28)
	luz.energy = 0.0
	luz.shadow_enabled = false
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
		var lampada: PointLight2D = p.luz
		var luz := f
		if id == "mercearia" and not s.lay.sala_aberta("mercearia",s.minute):
			luz = 0.0
		if luz < 0.002 and not lampada.enabled:
			continue
		lampada.enabled = luz >= 0.002
		lampada.energy = p.energia*luz if lampada.enabled else 0.0
		p.janela.visible = lampada.enabled
		p.material.set_shader_parameter("forca",luz*0.94)
