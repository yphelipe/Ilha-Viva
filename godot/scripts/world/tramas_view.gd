extends RefCounted
## A planta conserva seu pé, sombra e ordem de desenho.
const T=preload("res://scripts/sim/tramas.gd")
const Art=preload("res://scripts/art.gd")
var flor:Sprite2D
var vaso:Sprite2D
var fibra:Sprite2D
var capim:Sprite2D
var mudas:Sprite2D
var pesca:Sprite2D

func _junto(w:Object,c:Vector2i,id:String,x:int)->Sprite2D:
	var planta:Sprite2D=w.objetos_nodes[T.PLANTAS[c]].get_child(-1)
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/"+id)
	sp.centered=false
	sp.position=Vector2(c*16+Vector2i(8+x,16))-planta.global_position
	sp.position-=Vector2(sp.texture.get_width()/2.0,sp.texture.get_height()).floor()
	planta.add_child(sp)
	return sp

func montar(w:Object):
	flor=_junto(w,T.POMAR,"flor_c",6)
	vaso=_junto(w,T.VILA,"mov_rural_vaso",5)
	fibra=_junto(w,T.VILA,"malha_pendente_mm48",-5)
	capim=_junto(w,T.COSTA,"graminea_duna_mm60",-6)
	mudas=_junto(w,T.POMAR,"teo_int_cesto",5)
	pesca=_junto(w,T.COSTA,"teo_int_cesto",-5)

func atualizar(s:Object):
	if not is_instance_valid(flor): return
	var st:Dictionary=s.prog.stats
	flor.visible=not st.has(T.PETALAS)
	vaso.self_modulate=Color(1.4,0.72,0.8) if st.has(T.TINTA) else Color.WHITE
	fibra.visible=st.has(T.VARAL) and not st.has(T.CESTO)
	capim.visible=not st.has(T.FIBRA)
	mudas.visible=st.has(T.HORTA)
	pesca.visible=st.has(T.CAIS)
