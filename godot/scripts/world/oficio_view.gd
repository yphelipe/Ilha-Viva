extends RefCounted
const Art=preload("res://scripts/art.gd")
const O=preload("res://scripts/sim/oficio_flores.gd")
var peneiras:={}
var cesto:Sprite2D

func montar(w:Object):
	peneiras.clear()
	for c in O.CANTEIROS:
		var planta:Sprite2D=w.objetos_nodes[O.CANTEIROS[c]].get_child(-1)
		var tela:=Sprite2D.new()
		tela.texture=Art.tex("sprites/cofo_redes_mm48")
		tela.position=Vector2(c*16+Vector2i(8,16))-planta.global_position-Vector2(0,tela.texture.get_height()/2)
		planta.add_child(tela)
		var carga:=Sprite2D.new()
		carga.texture=Art.tex("sprites/flor_b" if c.x==10 else "sprites/flor_c")
		carga.position.y=-7
		tela.add_child(carga)
		peneiras[c]=tela

func balcao(no:Node2D):
	cesto=Sprite2D.new()
	cesto.texture=Art.tex("sprites/teo_int_cesto")
	cesto.position=Vector2(136,102)
	no.add_child(cesto)

func atualizar(s:Object):
	var st:Dictionary=s.prog.stats
	if is_instance_valid(cesto):
		cesto.visible=O.fase(s) in ["banho","tecer"]
		cesto.self_modulate=Color(1.4,0.7,0.8) if st.has(O.FIO) else Color.WHITE
	for c in peneiras:
		var tela:Sprite2D=peneiras[c]
		var uso:=1 if c.x==10 else 2
		tela.visible=st.has(O.TELA) and st.get(O.USO,uso)==uso
		if not tela.visible: continue
		tela.self_modulate=Color(1.4,0.8,0.8) if st.has(O.USO) else Color.WHITE
		tela.get_child(0).visible=st.get(O.LOTE,s.day)<s.day
		tela.modulate.a=0.35 if s.pos.y<c.y*16+16 and absf(s.pos.x-c.x*16-8)<18 else 1.0
