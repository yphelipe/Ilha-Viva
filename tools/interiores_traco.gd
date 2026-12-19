extends "vistas_luz_broa.gd"
## Auditoria óptica dos nove alertas do check_traco. Para cruzar as
## portas em movimento use também soleiras_m05.gd para ambos os avatares.
const OFICIOS := ["mercearia","teo","oficina","trancado","secagem","remendos"]
const FUNDOS := ["tinturaria","estufa","celeiro"]

# Cobertura exata do vão, sala oeste e nicho leste. Um recorte fora da
# textura ou uma faixa por cima de outra não passa pelo teste da área.
func provar_tinturaria(casca:Sprite2D):
	var alvo := [Rect2(16,64,192,80),Rect2(208,128,16,16),Rect2(224,64,64,80)]
	var vistos: Array[Rect2] = []
	var area := 0.0
	for sp in casca.get_parent().get_children():
		if not sp is Sprite2D or sp==casca: continue
		assert(sp.scale==Vector2.ONE and sp.material==casca.material)
		if not sp.texture.resource_path.ends_with("assoalho_tinturaria_cabo.png"): continue
		assert(sp.region_enabled and not sp.centered)
		assert(Rect2(Vector2.ZERO,sp.texture.get_size()).encloses(sp.region_rect))
		var trecho := Rect2(sp.position,sp.region_rect.size)
		assert(alvo.any(func(a): return a.encloses(trecho)))
		for anterior in vistos: assert(not trecho.intersects(anterior))
		vistos.append(trecho)
		area += trecho.get_area()
	assert(area==20736.0)

func rodar():
	seed(80)
	s.avatar = OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"] and not saida.is_empty())
	arquivo = "user://prova_interiores_traco.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.6).timeout
	root.size = Vector2i(576,270)
	await process_frame
	for id in OFICIOS + FUNDOS:
		var sala: Dictionary = s.lay.sala_dados(id)
		var cel := Vector2i(sala.spawn[0],sala.spawn[1])
		s.loc = id
		s.pos = F._centro(cel)
		s.facing = "baixo"
		s.clima = "sol"
		s.clima_forcado = "sol"
		for hora in [720,1260]:
			s.minute = hora
			m._process(0.0)
			while is_instance_valid(m.world._veu) and m.world._veu.modulate.a>0:
				await RenderingServer.frame_post_draw
			m.world.camera.reset_smoothing()
			m.world.camera.force_update_scroll()
			await RenderingServer.frame_post_draw
			assert(s._pe_livre(s.pos) and s.celula()==cel,id)
			assert(s.minute==hora and s.loc==id and m.hud.visible and m.touch.visible)
			var casca: Sprite2D = m.world._salas_nodes[id].get_child(1)
			assert(casca.is_visible_in_tree() and casca.scale==Vector2.ONE)
			var medidas := Vector2i(sala.w,sala.h)*16
			assert(casca.texture.get_size()==Vector2(medidas),id)
			assert((casca.texture is ImageTexture)==(id in OFICIOS),id)
			# Antes e depois usam a mesma câmera. A linha de base não
			# iluminava os três interiores de textura direta.
			if OS.get_environment("TRACO_BASE")=="e1fa21a5":
				assert((casca.material==null)==(id in FUNDOS),id)
			else:
				assert(casca.material is ShaderMaterial,id)
				assert(casca.material.get_shader_parameter("sol")== (1.0 if hora==720 else 0.0),id)
				if id=="tinturaria": provar_tinturaria(casca)
				if id in ["oficina","teo","mercearia"]:
					assert(not m.world._moveis_nodes[id].is_empty())
					for p in m.world._moveis_nodes[id]:
						var sp: Sprite2D = p.get_child(0)
						assert(sp.scale==Vector2.ONE and sp.material==casca.material and sp.is_visible_in_tree())
			var nome := "%s_%s_1x"%[id,"dia" if hora==720 else "noite"]
			var tela := root.get_texture().get_image()
			assert(tela.get_size()==Vector2i(576,270))
			assert(tela.save_png(saida.path_join(nome+".png"))==OK)
			print("SALA ",nome," ",s.pos," ",s.hora_texto()," ",m.world.camera.get_screen_center_position()," ",medidas)
	print("INTERIORES_TRACO_OK ",s.avatar)
	await encerrar()
	quit()
