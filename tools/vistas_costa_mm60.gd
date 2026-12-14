extends "vistas_fazenda_mm49.gd"
const PONTOS={"caminho":Vector2i(103,60),"margem":Vector2i(118,57),"mirante":Vector2i(112,55),"bosque":Vector2i(110,65),"retorno":Vector2i(99,60)}
func rodar():
	root.content_scale_size=Vector2i(576,324)
	s.day=7
	s.minute=600
	s.clima="sol"
	s.avatar=OS.get_environment("ROTA_AVATAR")
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.pos=F._centro(PONTOS.caminho)
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	for chave in PONTOS:
		s.pos=F._centro(PONTOS[chave])
		s.facing="baixo"
		assert(s._pe_livre(s.pos),chave)
		await foto(chave,s.pos)
	for etapa in ["marca","obra","livro","aberta"]:
		# Cenografia apenas. A rota valida os mesmos estados sem atalhos.
		s.pos=F._centro(Vector2i(112,55))
		s.prog.stats[s.Vigia.INICIO]=5
		if etapa=="obra": s.prog.stats[s.Vigia.OBRA]=7
		if etapa in ["livro","aberta"]: s.prog.stats[s.Vigia.OBRA]=6
		if etapa=="aberta": s.prog.stats[s.Vigia.FIM]=7
		w.vigia_view.atualizar(s,true)
		await foto(etapa,s.pos)
	w.queue_free()
	await process_frame
	print("COSTA60_OK")
	quit()
