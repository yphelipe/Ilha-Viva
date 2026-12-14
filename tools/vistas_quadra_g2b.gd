extends "vistas_fazenda_mm49.gd"
## Vistas fixas, inclusive no checkout de controle. A rota usa a carreira real.
const CENAS={"lucia":[Vector2i(49,15),Vector2i(49,19)],
	"teo":[Vector2i(60,11),Vector2i(59,14)],
	"bento":[Vector2i(69,15),Vector2i(69,20)],
	"praca":[Vector2i(56,18),Vector2i(58,19)]}

func rodar():
	root.content_scale_size=Vector2i(576,324)
	s.day=3
	s.minute=600
	s.clima="sol"
	s.avatar="feminino"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	for nome in CENAS:
		s.pos=F._centro(CENAS[nome][1])
		s.facing="cima"
		assert(s._pe_livre(s.pos),nome)
		await foto(nome,F._centro(CENAS[nome][0]))
	root.content_scale_size=Vector2i(704,352)
	s.pos=F._centro(Vector2i(58,19))
	await foto("quadra",F._centro(Vector2i(58,14)))
	s.minute=1210
	await foto("noite",F._centro(Vector2i(58,14)))
	w.queue_free()
	await process_frame
	print("VISTAS_G2B_OK")
	quit()
func foto(nome:String, foco:Vector2):
	w.foco_camera=foco
	w.atualizar(0.25)
	w.redesenhar()
	for escala in [1,2]:
		root.size=root.content_scale_size*escala
		await process_frame
		w.atualizar(0.2)
		w.camera.force_update_scroll()
		w.clima_view._process(0)
		await process_frame
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		assert(im.get_size()==root.size)
		assert(im.save_png(pasta.path_join("%s_%dx.png"%[nome,escala]))==OK)
	print("VISTA ",nome)
