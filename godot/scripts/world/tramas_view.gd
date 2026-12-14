extends RefCounted
## A planta conserva seu pé, sombra e ordem de desenho.
const R=preload("res://scripts/sim/restinga.gd")
const T=preload("res://scripts/sim/tramas.gd")
const Art=preload("res://scripts/art.gd")
var cobertura:Array[Sprite2D]=[]
var broto:Sprite2D
var cofo:Sprite2D
var leito:Sprite2D
var folhagem:Sprite2D
var flor:Sprite2D
var vaso:Sprite2D
var fibra:Sprite2D
var capim:Sprite2D
var mudas:Sprite2D
var pesca:Sprite2D

func _junto(w:Object,c:Vector2i,id:String,x:int)->Sprite2D:
	var id_planta:String=T.PLANTAS.get(c,R.PLANTAS.get(c))
	var planta:Sprite2D=w.objetos_nodes[id_planta].get_child(-1)
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/"+id)
	sp.centered=false
	sp.position=Vector2(c*16+Vector2i(8+x,16))-planta.global_position
	sp.position-=Vector2(sp.texture.get_width()/2.0,sp.texture.get_height()).floor()
	planta.add_child(sp)
	return sp

func montar(w:Object):
	broto=_junto(w,R.MUDA,"mov_rural_vaso",-7)
	cofo=_junto(w,R.CASCA,"cofo_redes_mm48",-8)
	leito=_junto(w,R.LEITO,"mov_rural_vaso",11)
	folhagem=_junto(w,R.LEITO,"samambaia_f1",11)
	flor=_junto(w,T.POMAR,"flor_c",6)
	vaso=_junto(w,T.VILA,"mov_rural_vaso",5)
	fibra=_junto(w,T.VILA,"malha_pendente_mm48",-5)
	capim=_junto(w,T.COSTA,"graminea_duna_mm60",-6)
	mudas=_junto(w,T.POMAR,"teo_int_cesto",5)
	pesca=_junto(w,T.COSTA,"teo_int_cesto",-5)
	cobertura.assign([w.objetos_nodes["viveiro_bananeira_47_63"].get_child(-1),cofo,broto,leito,folhagem,flor,vaso,fibra,capim,mudas,pesca])

func atualizar(s:Object):
	if not is_instance_valid(flor): return
	var st:Dictionary=s.prog.stats
	broto.visible=not st.has(R.BROTO)
	cofo.visible=not st.has(R.COBERTURA)
	folhagem.visible=st.has(R.PLANTIO) and R.falta(s)==0
	leito.visible=not folhagem.visible
	leito.self_modulate=Color.WHITE if st.has(R.PLANTIO) else Color(0.8,0.74,0.6)
	flor.visible=not st.has(T.PETALAS)
	vaso.self_modulate=Color(1.4,0.72,0.8) if st.has(T.TINTA) else Color.WHITE
	fibra.visible=st.has(T.VARAL) and not st.has(T.CESTO)
	capim.visible=not st.has(T.FIBRA)
	mudas.visible=st.has(T.HORTA)
	pesca.visible=st.has(T.CAIS)
	# A bananeira em primeiro plano e os utensílios podem esconder os pés.
	var corpo:=Rect2(s.pos-Vector2(6,26),Vector2(12,26))
	for sp in cobertura:
		if not sp.visible: continue
		var caixa:=Rect2(sp.global_position,sp.texture.get_size())
		sp.modulate.a=0.34 if s.pos.y<caixa.end.y and caixa.intersects(corpo) else 1.0
