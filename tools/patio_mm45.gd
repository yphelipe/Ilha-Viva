extends SceneTree
## Prova de continuidade sem criar atalhos na colisão ou pavimentar o lote.
const F=preload("res://scripts/sim/farm_sim.gd")
const Q=preload("res://scripts/world/quintal_mm36.gd")
const S=preload("res://scripts/world/servico_quintal.gd")
const W=preload("res://scripts/world/world_view.gd")

func _init():
	call_deferred("rodar")

func passagem(l:Object) -> void:
	var terra:=Q.caminhos(l)
	var lago:=S.trilha_lago(l)
	var via:=[Vector2i(7,8)]
	var vistos:={}
	for c in terra:
		assert(l.terreno(c) in ["g","p"] and (not l.bloqueada(c) or c==l.PORTEIRA))
	while not via.is_empty():
		var c:Vector2i=via.pop_back()
		if vistos.has(c):
			continue
		vistos[c]=true
		for d in [Vector2i.DOWN,Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT]:
			var v:Vector2i=c+d
			if not l.bloqueada(v) and (l.terreno(v)=="p" or terra.has(v) or lago.has(v)):
				via.append(v)
	assert(vistos.has(l.PORTEIRA)==l.porteira_aberta)
	for c in [Vector2i(4,10),Vector2i(18,8),Vector2i(21,8),Vector2i(19,11),
			Vector2i(23,5),Vector2i(27,4),Vector2i(30,5),Vector2i(34,5),
			Vector2i(26,10),Vector2i(31,9),Vector2i(20,15)]:
		assert(vistos.has(c),str(c))
	for c in lago:
		assert(vistos.has(c),str(c))

func rodar():
	var s:=F.new()
	var w:=W.new()
	root.add_child(w)
	w.iniciar(s)
	var quad:Sprite2D=w.terreno.get_node("Quintal")
	var im:=quad.texture.get_image()
	for nivel in [0,1,2]:
		assert(s.lay.aplicar_expansoes(nivel)==nivel*10)
		for aberta in [false,true]:
			s.lay.porteira_aberta=aberta
			passagem(s.lay)
		for y in range(12,18):
			for x in range(6,27):
				var c:=Vector2i(x,y)
				if s.lay.terreno(c)=="f" and Q.AREA.has_point(c):
					var bloco:=Rect2i(c*16-Q.ORIGEM,Vector2i(16,16))
					assert(not im.get_region(bloco).get_used_rect().has_area(),str(c))
	var copa:Sprite2D=w.objetos_nodes.pomar1.get_child(-1)
	var canto:=copa.global_position
	for i in 4:
		w.paisagem.atualizar(canto+Vector2(1,12),true,0.05)
	assert(copa.self_modulate.a==1.0)
	for i in 4:
		w.paisagem.atualizar(canto+Vector2(21,40),true,0.05)
	assert(copa.self_modulate.a<0.5)
	print("PATIO_MM45_OK")
	w.queue_free()
	await process_frame
	quit()
