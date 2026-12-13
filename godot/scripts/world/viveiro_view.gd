extends RefCounted
## Os dois tabuleiros seguem as células de passagem. Os móveis ficam
## no plano Y dos sólidos reservados pelo mapa, nunca no corredor sul.
const Art=preload("res://scripts/art.gd")
const Luzes=preload("res://scripts/world/luzes_locais.gd")
var caixa:Sprite2D
var terra:Sprite2D
var mudas:Array[Sprite2D]=[]
var luzes:Array[PointLight2D]=[]
var lacre:Sprite2D
var anterior:=""

func montar(mundo:Node2D, piso:Node2D, objetos:Dictionary):
	if not objetos.has("viveiro_canteiro") or not objetos.has("viveiro_entregas"):
		return
	var madeira:=Art.tex("sprites/interior_casa_d")
	var mourao:=Art.tex("sprites/cerca_h")
	for xy in [Vector3i(37,52,6),Vector3i(24,54,3)]:
		var faixa:=Node2D.new()
		faixa.position=Vector2(xy.x,xy.y)*16
		piso.add_child(faixa)
		for i in range(xy.z*2):
			var tabua:=Sprite2D.new()
			tabua.centered=true
			tabua.texture=madeira
			tabua.region_enabled=true
			# Desenho das tábuas atravessado, alternando a emenda.
			tabua.region_rect=Rect2(105+((i*9)%65),104+((i*17)%42),8,16)
			tabua.rotation=PI/2.0
			tabua.position=Vector2(8,i*8+4)
			tabua.self_modulate=Color(0.85,0.79,0.72) if xy.x==37 else Color(0.74,0.72,0.68)
			faixa.add_child(tabua)
		for x in [0,14]:
			for i in xy.z:
				var bordo:=Sprite2D.new()
				bordo.centered=false
				bordo.texture=mourao
				bordo.region_enabled=true
				bordo.region_rect=Rect2(1,0,2,16)
				bordo.position=Vector2(x,i*16)
				bordo.self_modulate=Color(0.9,0.88,0.82)
				faixa.add_child(bordo)
		for y in [0,xy.z*8,xy.z*16]:
			for x in [-2,14]:
				var apoio:=Sprite2D.new()
				apoio.texture=mourao
				apoio.region_enabled=true
				apoio.region_rect=Rect2(0,0,4,9)
				apoio.position=Vector2(x+2,y-4)
				faixa.add_child(apoio)
		if xy.x==37:
			lacre=Sprite2D.new()
			lacre.texture=Art.tex("sprites/cultura_nabo_1")
			lacre.position=Vector2(1,xy.z*16-9)
			faixa.add_child(lacre)
	# Berço de madeira com solo do mesmo atlas da horta.
	var berco:Sprite2D=objetos.viveiro_canteiro.get_child(-1)
	terra=Sprite2D.new()
	terra.centered=false
	terra.position=Vector2(2,2)
	berco.add_child(terra)
	for i in 3:
		var broto:=Sprite2D.new()
		broto.position=Vector2(10+12*i,10 if i!=1 else 7)
		berco.add_child(broto)
		mudas.append(broto)
	caixa=objetos.viveiro_entregas.get_child(-1)
	for p in [Vector2(600,916),Vector2(392,898),Vector2(440,1040),Vector2(536,1040)]:
		var luz:=PointLight2D.new()
		luz.texture=Luzes.textura()
		luz.texture_scale=0.9
		luz.color=Color(1.0,0.8,0.54)
		luz.position=p
		luz.enabled=false
		mundo.add_child(luz)
		luzes.append(luz)

func atualizar(s:Object, exterior:bool):
	if caixa==null:
		return
	var perto:bool=exterior and s.pos.y>=48*16 and s.pos.x<74*16
	for luz in luzes:
		luz.enabled=perto and Luzes.intensidade(int(s.minute))>0
		if luz.enabled:
			luz.energy=0.42*Luzes.intensidade(int(s.minute))
	if not perto:
		return
	var estado:String=s.Viveiro.estado(s)
	var entregou:bool=s.Viveiro.entregas(s)>0
	var chave:=estado+str(entregou)
	if anterior==chave:
		return
	anterior=chave
	lacre.visible=estado=="fechado"
	var plantado:=estado in ["plantado","pronto"]
	terra.texture=Art.tex("terrain/solo_molhado/uuuu" if plantado else "terrain/solo_seco/uuuu")
	terra.region_enabled=true
	terra.region_rect=Rect2(0,0,41,14)
	terra.texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
	for broto in mudas:
		broto.visible=plantado
		if plantado:
			broto.texture=Art.tex("sprites/cultura_nabo_2" if estado=="pronto" else "sprites/cultura_nabo_1")
	caixa.texture=Art.tex("sprites/caixa_a" if entregou else "sprites/teo_int_cesto")
	caixa.position=Vector2(33*16+8-floorf(caixa.texture.get_width()*0.5),-caixa.texture.get_height())
