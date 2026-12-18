extends RefCounted
## Iluminação de serviço. O próprio desenho PixelLab determina onde há vidro.
## Cada instância pertence à fachada para respeitar mudança de sala e oclusão.
const Luzes = preload("res://scripts/world/luzes_locais.gd")
const SEM_VIDRO := -1
const OFICIOS := ["mercearia","padaria","moinho","apiario","cura","estufim","entreposto",
	"trancado","secagem","tinturaria"]
const CASAS := {
	"cura": [Vector2i(92,90),Vector2(46,85),55.0,0.50,9],
	"estufim": [Vector2i(106,84),Vector2(53,77),54.0,0.46,10],
	"entreposto": [Vector2i(108,71),Vector2(54,66),60.0,0.50,11],
	"trancado": [Vector2i(120,86),Vector2(40,81),54.0,0.42,SEM_VIDRO],
	"secagem": [Vector2i(120,69),Vector2(56,63),61.0,0.47,SEM_VIDRO],
	"tinturaria": [Vector2i(122,40),Vector2(37,35),53.0,0.39,SEM_VIDRO],
	"celeiro": [Vector2i(144,88),Vector2(29,64),26.0,0.22,7],
	"casa": [Vector2i(128,104),Vector2(63,94),83.0,0.85,0],
	"galinheiro": [Vector2i(92,67),Vector2(21,59),42.0,0.42,1],
	"abrigo": [Vector2i(96,68),Vector2(23,59),42.0,0.42,1],
	"alpendre": [Vector2i(96,68),Vector2(23,59),42.0,0.42,1],
	"apiario": [Vector2i(96,80),Vector2(47,71),55.0,0.40,8],
	"padaria": [Vector2i(120,96),Vector2(77,82),71.0,0.62,5],
	"moinho": [Vector2i(96,96),Vector2(46,84),61.0,0.54,6],
	"casa_teo": [Vector2i(108,76),Vector2(36,66),68.0,0.72,2],
	"mercearia": [Vector2i(124,96),Vector2(87,85),80.0,0.72,3],
}
# União das áreas que podem acender, em coordenadas do PNG nativo.
# O UV continua no espaço da textura inteira. Dispensa executar o shader
# transparente sobre telhado, paredes e jardim em cada quadro do crepúsculo.
const VAOS := [
	Rect2(30,62,68,12), Rect2(15,10,37,49), Rect2(10,25,35,36),
	Rect2(12,25,79,45), Rect2(41,50,11,9), Rect2(75,26,27,40),
	Rect2(40,27,11,7), Rect2(25,59,8,10), Rect2(67,43,12,12),
	Rect2(63,54,6,8), Rect2(46,57,14,6), Rect2(26,47,10,9)
]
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
	float intensidade=1.0;
	if(casa==9){
		// Quatro vidros claros no vão leste da Casa de Cura.
		janela=dentro(p,vec4(63.,54.,69.,62.)) && base.b>0.79;
		alto=(62.-p.y)/8.;
		intensidade=0.46;
	}else if(casa==10){
		// Porta dupla do viveiro. Manter os dois arcos e a madeira.
		janela=dentro(p,vec4(46.,57.,60.,63.)) && base.b>0.5 && base.b>base.r;
		alto=(63.-p.y)/6.;
		intensidade=0.74;
	}else if(casa==11){
		// Entreposto, somente os reflexos do caixilho esquerdo.
		janela=dentro(p,vec4(26.,47.,36.,56.)) && base.b>0.44;
		alto=(56.-p.y)/9.;
		intensidade=0.73;
	}else if(casa==0){
		// Vãos da casa_d, sem iluminar marco, travessas, vasos e persianas.
		bool lado=dentro(p,vec4(30.,62.,40.,74.))||dentro(p,vec4(88.,62.,98.,74.));
		janela=lado && p.x!=35. && p.x!=93. && p.y!=67. && base.r<0.16;
		alto=(74.-p.y)/12.;
	}else if(casa==1){
		// As poedeiras têm ripas. O abrigo ampliado acrescenta 2 px
		// à esquerda. A soleira quente é a da porta humana, nunca a rampa.
		vec2 q=p-vec2(TEXTURE_PIXEL_SIZE.x<1./94. ? 2. : 0.,0.);
		bool respiro=dentro(q,vec4(40.,10.,49.,12.)) && base.r<0.12;
		bool fresta=dentro(q,vec4(15.,58.,27.,59.)) && base.r<0.27;
		janela=respiro || fresta;
		intensidade=respiro ? 0.51 : 0.66;
		alto=respiro ? 0.55 : 0.2;
	}else if(casa==7){
		// Quatro vidros do anexo. Reservar a espessura das travessas.
		janela=dentro(p,vec4(25.,59.,33.,69.)) && p.x!=28. && p.y!=63.;
		intensidade=0.68*base.r;
		alto=(69.-p.y)/10.;
	}else if(casa==8){
		// Só os seis alvéolos escuros. O aro e o miolo do favo
		// ficam com a cor do material e a luz do ambiente.
		janela=dentro(p,vec4(67.,43.,79.,55.)) && base.r<0.20;
		intensidade=0.64;
		alto=(55.-p.y)/12.;
	}else if(casa==5){
		// Oitão e janela da jardineira. As travessas, a porta em
		// arco e os pães na vitrine mantêm a iluminação ambiente.
		bool alta=dentro(p,vec4(75.,26.,82.,34.)) && p.x!=78. && p.y!=29.;
		bool baixa=dentro(p,vec4(95.,58.,102.,66.)) && p.x!=98. && p.y!=61.;
		janela=(alta || baixa) && base.r<0.19;
		alto=((alta ? 34. : 66.)-p.y)/8.;
	}else if(casa==6){
		// Quatro frestas da veneziana. As ripas não são vidro.
		janela=dentro(p,vec4(40.,27.,51.,34.)) && mod(p.y,2.)==1. && base.r<0.09;
		intensidade=0.55;
		alto=(34.-p.y)/7.;
	}else if(casa==4){
		janela=dentro(p,vec4(41.,50.,52.,59.)) && p.x!=46. && p.y!=54. && base.b>0.55;
		alto=(59.-p.y)/9.;
	}else if(casa==2){
		// Fachada p21 assentada (108x76, o corte da base nao muda as coordenadas do topo): vidro quase preto dentro dos marcos turquesa, janela do sotao e janela lateral.
		janela=(dentro(p,vec4(38.,25.,45.,36.))||dentro(p,vec4(10.,50.,15.,61.))) && base.r<0.10 && base.g<0.11 && base.b<0.13;
		alto=(66.-p.y)/20.;
	}else{
		// Praça do Poço. Vãos da água-furtada e da vitrine.
		janela=(dentro(p,vec4(12.,63.,59.,70.))||dentro(p,vec4(83.,25.,91.,34.))) && base.r<0.20 && base.g<0.18 && base.b<0.14;
		alto=(76.-p.y)/16.;
	}
	vec3 calor=mix(vec3(0.94,0.49,0.19),vec3(1.0,0.87,0.53),clamp(alto,0.,1.));
	COLOR=vec4(calor,janela ? COLOR.a*forca*intensidade : 0.0);
}
"""
var pontos := {}
var _aviarios := {}
var _fase := ""
var _shader: Shader
var _perfil: GradientTexture2D
var _brilho: CanvasItemMaterial
var _tempo := -1
var _fora := false
var _ligada := true

func incluir(id: String, base: Sprite2D) -> void:
	# Só existe um celeiro entregue. Ao abrir outro save, acompanhar o lote ativo.
	if id == "celeiro":
		_tempo = -1
		if pontos.has(id) and pontos[id].luz.get_parent() != base:
			pontos[id].janela.reparent(base,false)
			pontos[id].luz.reparent(base,false)
	if not CASAS.has(id) or pontos.has(id) or _aviarios.has(id):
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
	# As três portas da Enseada não têm vidraça. Nelas acendemos só o
	# limiar, sem uma segunda cópia da fachada para o passe das janelas.
	var janela: Sprite2D
	var vidro: ShaderMaterial
	if dados[4] != SEM_VIDRO:
		janela = Sprite2D.new()
		janela.centered = false
		janela.name = "Vidro"
		janela.texture = base.texture
		janela.region_enabled = true
		janela.region_rect = VAOS[dados[4]]
		janela.offset = janela.region_rect.position
		janela.visible = false
		vidro = ShaderMaterial.new()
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
	var ponto := {"luz":luz,"janela":janela,"energia":dados[3],"material":vidro}
	if id in ["galinheiro","abrigo","alpendre"]:
		_aviarios[id]=ponto
		if id!="galinheiro":
			return
	pontos[id]=ponto

func atualizar(s: Object, exterior: bool, ligada: bool = true) -> void:
	# Só a fachada entregue em uso emite luz. Reavaliar a troca de fase
	# mesmo sem avanço do relógio (compra, entrega ou troca de partida).
	var fase:="galinheiro"
	if s.entregas.get("ampliacao",0)>0:
		fase="obra"
	elif s.vagas_galinheiro>=s.Defs.VAGAS_GALINHEIRO_MAX:
		fase="alpendre"
	elif s.vagas_galinheiro>s.Defs.VAGAS_GALINHEIRO_BASE:
		fase="abrigo"
	var t := int(s.minute)
	if t == _tempo and exterior == _fora and ligada == _ligada and fase==_fase:
		return
	if fase!=_fase and pontos.has("galinheiro"):
		pontos.galinheiro.luz.visible=false
		pontos.galinheiro.janela.visible=false
		if _aviarios.has(fase):
			pontos.galinheiro=_aviarios[fase]
	_fase=fase
	_tempo = t
	_fora = exterior
	_ligada = ligada
	var f := Luzes.intensidade(t) if exterior and ligada else 0.0
	for id in pontos:
		var p: Dictionary = pontos[id]
		var lampada: Sprite2D = p.luz
		var luz := f
		if id=="galinheiro" and not _aviarios.has(fase):
			luz=0.0
		if id in OFICIOS and not s.lay.sala_aberta(id,s.minute):
			luz = 0.0
		if luz < 0.002 and not lampada.visible:
			continue
		lampada.visible = luz >= 0.002
		lampada.self_modulate.a = p.energia*luz if lampada.visible else 0.0
		if p.janela!=null:
			p.janela.visible = lampada.visible
			p.material.set_shader_parameter("forca",luz*0.94)
