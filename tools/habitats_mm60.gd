extends "vistas_fazenda_mm49.gd"
const VISTAS={"restinga":Vector2i(110,60),"mata":Vector2i(95,14),"lago":Vector2i(108,10),"fazenda":Vector2i(14,10),"vila":Vector2i(60,19),"teo":Vector2i(60,12),"bento":Vector2i(69,19)}
func rodar():
	root.content_scale_size=Vector2i(576,324)
	s.minute=600
	s.day=7
	s.clima="sol"
	s.avatar="feminino"
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	for nome in VISTAS:
		var p:Vector2i=VISTAS[nome]
		s.pos=F._centro(p)
		for d in F.Defs.DIRS.values():
			if s._pe_livre(s.pos): break
			s.pos=F._centro(p+d)
		assert(s._pe_livre(s.pos),nome)
		await foto(nome,F._centro(p))
	s.pos=F._centro(Vector2i(56,19)+Vector2i.DOWN)
	if not s._pe_livre(s.pos): s.pos=F._centro(Vector2i(60,19))
	await foto("vizinhos", F._centro(Vector2i(65,13)))
	w.queue_free()
	await process_frame
	print("HABITATS_OK")
	quit()
