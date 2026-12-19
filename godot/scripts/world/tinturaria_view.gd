extends RefCounted
## Recortes nativos da folha de bancadas. As posições são relativas à base.
const Art=preload("res://scripts/art.gd")
const T=preload("res://scripts/sim/tinturaria.gd")
const Sombra=preload("res://scripts/world/sombra.gd")
const MOVEIS:="bancadas_tinturaria_cabo"
const PISO:="assoalho_tinturaria_cabo"
var estados:Dictionary={}
var vista_android:=false
var atriz:Node2D
var pose:Sprite2D
var passos:Array[Texture2D]=[]
var poses:Dictionary={}

func detalhe(pai:Node2D,id:String,x:int,y:int,fases:Array=[],area:=Rect2()) -> Sprite2D:
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/"+id)
	sp.centered=false
	if area.has_area():
		sp.region_enabled=true
		sp.region_rect=area
	sp.position=Vector2(x,y)
	pai.add_child(sp)
	if not fases.is_empty(): estados[sp]=fases
	return sp

func fachada(sp:Sprite2D):
	estados.clear()
	# Só o reboco e a base da empena. Recorte nativo, sem sobrepor os dois telhados.
	var parede:=AtlasTexture.new()
	parede.atlas=sp.texture
	parede.region=Rect2(0,47,122,40)
	sp.texture=parede
	sp.position.y=-40
	detalhe(sp,"beiral_tinturaria_cabo",1,-39,[],Rect2(0,0,117,11))
	detalhe(sp,"beiral_tinturaria_cabo",1,-29,[],Rect2(0,14,117,30))
	detalhe(sp,"portico_tinturaria_cabo",22,2)
	detalhe(sp,"mostruario_tinturaria_cabo",69,1)
	detalhe(sp,"tecido_tinturaria_cabo",72,2,[5,6])

func montar(no:Node2D,mundo:Node2D,luz:Material=null):
	var primeira:=no.get_child_count()
	# Pranchas inteiras no vão e na parede. Manter o sombreamento da
	# fonte só junto à divisória, sem repetir o mesmo nó em três faixas.
	detalhe(no,PISO,16,64,[],Rect2(0,0,64,80))
	detalhe(no,PISO,80,64,[],Rect2(10,0,46,80))
	detalhe(no,PISO,126,64,[],Rect2(14,0,82,80))
	detalhe(no,PISO,208,128,[],Rect2(2,64,16,16))
	detalhe(no,PISO,224,64,[],Rect2(0,0,64,80))
	detalhe(no,"kit_naval_soleira",96,144)
	detalhe(no,"mov_loja_tapete",97,117)
	for base in [Vector3i(48,125,28),Vector3i(96,94,12),Vector3i(168,127,22),Vector3i(200,127,7)]:
		var apoio:=Sombra.new(base.z,2.5,0.15)
		apoio.position=Vector2(base.x,base.y)
		apoio.show_behind_parent=false
		no.add_child(apoio)
	detalhe(no,"sementeira_tinturaria_cabo",18,87)
	for x in [23,48]:
		detalhe(no,"flor_b",x,87,[1])
	detalhe(no,"hibisco_tinturaria_cabo",27,73,[2])
	detalhe(no,"cuba_tinturaria_cabo",83,70)
	detalhe(no,"flor_c",87,61,[3])
	detalhe(no,"urdidura_tinturaria_cabo",145,80)
	detalhe(no,"tecido_tinturaria_cabo",150,94,[4])
	detalhe(no,MOVEIS,193,86,[],Rect2(173,9,14,42))
	detalhe(no,"tecido_tinturaria_cabo",192,93,[5],Rect2(10,0,15,29))
	detalhe(no,MOVEIS,240,54,[],Rect2(197,27,32,24))
	detalhe(no,"tecido_tinturaria_cabo",236,18,[5,6])
	for i in range(primeira,no.get_child_count()):
		var peca:=no.get_child(i)
		if peca is Sprite2D: peca.material=luz
	atriz=Node2D.new()
	atriz.visible=false
	mundo.add_child(atriz)
	atriz.add_child(Sombra.new(7,2.5,0.22))
	pose=detalhe(atriz,"lenco_kanto_tinturaria_cabo",-7,-29)
	poses.south=pose.texture
	for dir in ["north","east","west"]:
		poses[dir]=Art.tex("sprites/kanto_"+dir+"_tinturaria_cabo")
	for i in 8:
		passos.append(Art.tex("sprites/kanto_east_%02d_tinturaria_cabo"%i))

func atualizar(s:Object):
	var fase:=T.fase(s)
	for sp in estados: sp.visible=fase in estados[sp]
	if atriz==null: return
	atriz.visible=s.loc=="tinturaria"
	if not atriz.visible: return
	atriz.position=s.kanto.pos.round()
	# O apoio do pé varia um pixel na fonte. O avanço vem da distância física.
	pose.flip_h=false
	if s.kanto.andando:
		var quadro:=int(s.kanto.distancia/2.0)%8
		pose.texture=passos[quadro]
		pose.position=Vector2(-16,-31 if quadro==0 else -32)
		pose.flip_h=s.kanto.alvo<s.kanto.pos.x
	elif s.pos.distance_to(s.kanto.pos)<30 and s.loc=="tinturaria":
		var delta:Vector2=s.pos-s.kanto.pos
		var dir:="west" if delta.x<0 else "east"
		if absf(delta.y)>=absf(delta.x):
			dir="north" if delta.y<0 else "south"
		pose.texture=poses[dir]
		pose.position=Vector2(-7,-29) if dir=="south" else Vector2(-16,-30 if dir=="north" else -31)
	else:
		pose.texture=poses.north
		pose.position=Vector2(-16,-30)

	if OS.has_feature("android") and OS.is_debug_build() and not vista_android and s.kanto.andando:
		if pose.texture!=null and pose.is_visible_in_tree() and pose.get_viewport_rect().has_point(pose.get_global_transform_with_canvas()*Vector2(16,16)):
			vista_android=true
			print("ILHA_VIVA_KANTO_VISIVEL")
