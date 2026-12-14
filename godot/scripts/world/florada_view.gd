extends RefCounted
const F=preload("res://scripts/sim/florada.gd")
const Art=preload("res://scripts/art.gd")
var flores:={}
var ultima_pos:=Vector2.INF
var borda:Array[Sprite2D]=[]

func montar(w:Object):
	flores.clear()
	ultima_pos=Vector2.INF
	var apoio:Sprite2D=w.objetos_nodes["cabo_pandano_123_53"].get_child(-1)
	var placa:=Sprite2D.new()
	placa.texture=Art.tex("sprites/placa_a")
	placa.position=Vector2(F.PLACA*16+Vector2i(5,7))-apoio.global_position
	apoio.add_child(placa)
	borda.clear()
	for id in w.objetos_nodes:
		if String(id).begins_with("cabo_"):
			var sp:Sprite2D=w.objetos_nodes[id].get_child(-1)
			if sp.get_meta("tipo","") not in w.Paisagem.COPAS:
				borda.append(sp)
	for c in F.PES:
		var planta:Sprite2D=w.objetos_nodes[F.PES[c]].get_child(-1)
		var flor:=Sprite2D.new()
		flor.texture=Art.tex("sprites/flor_c" if c==F.NORTE else "sprites/flor_b")
		flor.position=Vector2(c*16+Vector2i(16,4))-planta.global_position
		planta.add_child(flor)
		var coroa:=Sprite2D.new()
		coroa.texture=Art.tex("sprites/flor_b" if c==F.NORTE else "sprites/flor_c")
		coroa.position=Vector2(-13,-4)
		flor.add_child(coroa)
		flores[c]=flor

func atualizar(s:Object):
	if flores.is_empty(): return
	var st:Dictionary=s.prog.stats
	for c in flores:
		var rec:bool=st.has(F.POLEN) and c==F.receptor(st)
		var aberta:bool=rec and st.get(F.CRUZA,s.day)<s.day
		var flor:Sprite2D=flores[c]
		flor.visible=F.espera(s)==0 and (not st.has(F.POLEN) or rec)
		flor.get_child(0).visible=aberta
		flor.region_enabled=rec and st.get(F.CRUZA)==s.day
		flor.region_rect=Rect2(1,0,8,7)
		flor.self_modulate=Color(1.5,1.35,1.05) if aberta else Color.WHITE
		flor.get_parent().self_modulate=Color.WHITE if flor.visible else Color(0.70,0.88,0.68)
	if s.pos==ultima_pos: return
	var perto:bool=s.pos.x>=104*16 and s.pos.y>=36*16 and s.pos.y<=59*16
	if not perto and ultima_pos==Vector2.INF: return
	ultima_pos=s.pos if perto else Vector2.INF
	var corpo:=Rect2(s.pos-Vector2(6,26),Vector2(12,26))
	for sp in borda:
		var caixa:=Rect2(sp.global_position,sp.texture.get_size())
		sp.modulate.a=0.32 if s.pos.y<caixa.end.y and caixa.intersects(corpo) else 1.0
