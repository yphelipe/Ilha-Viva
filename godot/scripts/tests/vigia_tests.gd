extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const V=preload("res://scripts/sim/costa_viva.gd")
const M=preload("res://scripts/sim/memorias_lugar.gd")
const Q=preload("res://scripts/world/quintais.gd")
const R=preload("res://scripts/sim/casa_redes.gd")

func _init():
	var s=F.new()
	assert(M.NOTAS.size()==15)
	assert(s.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))=="")
	assert(V.fase(s)=="inicio" and not V.pode(s,"teo"))
	assert(s.lay.bloqueada(V.POSTO) and s.lay.terreno(V.POSTO)=="w")
	assert(not s.lay.bloqueada(Vector2i(61,15))) # samambaia atravessável entre os dois apoios
	for vao in Q.VAOS.values():
		for x in range(vao.position.x,vao.end.x):
			assert(not s.lay.bloqueada(Vector2i(x,vao.position.y)))
	for c in [Vector2i(60,15),Vector2i(62,15),Vector2i(73,12),Vector2i(74,12),Vector2i(73,18),Vector2i(74,18)]:
		assert(s.lay.bloqueada(c))
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.pos=F._centro(V.POSTO+Vector2i.DOWN)
	s.facing="cima"
	assert(not s.contexto().ok)
	s.day=28
	for id in V.Ponta.NOTAS:
		s.prog.stats[M.PREFIXO+id]=28
	s.minute=719
	var antes:Dictionary=s.contexto()
	assert(antes.tipo==V.INICIO)
	s.minute=720
	assert(not V.usar(s,antes).ok and not s.contexto().ok)
	s.minute=1170
	s.clima="chuva"
	assert(s.usar().ok and not V.usar(s,antes).ok)
	assert(V.fase(s)=="marca" and V.confirmar(s,"bento")=="")
	s.dormir(false)
	assert(s.day==29 and V.fase(s)=="marca")
	var copia:Dictionary=s.para_dict().duplicate(true)
	for invalido in [{V.ALTA:29},{V.OBRA:28},{V.OBRA:30},{V.OBRA:28.5},{V.INICIO:27},{V.FIM:29},{V.PAUSA:29},{"vigia_erro":2}]:
		var mau:=copia.duplicate(true)
		mau.progresso.stats.merge(invalido,true)
		assert(not s.de_dict(mau).is_empty() and s.para_dict()==copia)
	var st:Dictionary=s.prog.stats.duplicate()
	st.merge({V.OBRA:29,V.ALTA:30,V.FIM:30})
	assert(not V.validar(st,30))
	st.merge({R.PRIMEIRA:30,R.ULTIMA:30})
	assert(V.validar(st,30))
	s.loc="oficina"
	s.pos=F._centro(Vector2i(8,7))
	s.minute=600
	s.facing="cima"
	s.inv.madeira=2
	s.inv.aloe=0
	assert(V.presente(s,"bento") and V.confirmar(s,"bento")=="" and s.inv.madeira==2)
	s.recursos_colhidos.pc_capim_alto_2=29
	s.day=34
	assert(not s.recurso_disponivel("pc_capim_alto_2"))
	s.day=35
	assert(s.recurso_disponivel("pc_capim_alto_2"))
	print("VIGIA_OK")
	quit()
