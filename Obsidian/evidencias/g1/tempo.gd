extends "../../../tools/vistas_fazenda_mm49.gd"
func rodar():
	root.content_scale_size=Vector2i(576,324)
	s.avatar="masculino"
	s.day=7
	s.minute=900
	s.clima="chuva"
	s.pos=F._centro(Vector2i(110,60))
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.prog.stats[s.Vigia.INICIO]=3
	s.prog.stats[s.Vigia.OBRA]=4
	s.prog.stats[s.Vigia.ALTA]=5
	s.prog.stats[s.Vigia.FIM]=5
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	for nome in ["chuva","noite"]:
		if nome=="noite":
			s.minute=1250
			s.pos=F._centro(Vector2i(112,55))
			s.clima="sol"
		assert(s._pe_livre(s.pos))
		for i in 40:
			w.atualizar(0.05)
			w.clima_view._process(0.05)
		assert(w.vigia_view.luz.enabled==(nome=="noite"))
		await foto(nome,s.pos)
	w.queue_free()
	await process_frame
	quit()
