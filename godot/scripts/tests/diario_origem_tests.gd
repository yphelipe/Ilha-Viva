extends SceneTree
const Farm=preload("res://scripts/sim/farm_sim.gd")
const Perfis=preload("res://scripts/sim/perfis_carreira.gd")
const UI=preload("res://scripts/ui/menu_jogo.gd")
const Cap=preload("res://scripts/sim/capitulos_origem.gd")
var falhas:=0
var total:=0
var saida:=OS.get_environment("DIARIO_OUT")
func _init():
	call_deferred("rodar")
func exigir(ok:bool,motivo:String):
	total+=1
	if not ok:
		falhas+=1
		push_error(motivo)
func foto(id:String):
	await process_frame
	if saida!="" and DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		exigir(root.get_texture().get_image().save_png(saida.path_join(id+".png"))==OK,id)
func rodar():
	for avatar in ["feminino","masculino"]:
		var s=Farm.nova_carreira_configurada(Perfis.criar("historia","classico"))
		s.avatar=avatar
		var m:=UI.new()
		root.add_child(m)
		m.abrir(s,ThemeDB.fallback_font,{})
		m._ir("diario")
		m.corpo.get_node("abrir_origem").pressed.emit()
		exigir(m.aba=="origem" and m.corpo.get_node("objeto_origem").texture!=null,"Caderno "+avatar)
		m.corpo.get_node("voltar_diario").pressed.emit()
		exigir(m.aba=="diario","Retorno")
		s._ev("entrou_casa")
		s.prog.concluir_historia("hist_chegada")
		m._ir("origem")
		m.corpo.get_node("origem_alvo_0").pressed.emit()
		exigir(not m.corpo.get_node("MapaIlha").caminho.is_empty(),"Mapa do primeiro capítulo")
		s.prog.historia_vista.append("epilogo_origem")
		for chave in Cap.ORDEM[avatar]:
			var cap:Dictionary=Cap.continuacao(s)
			var antes:Dictionary=s.prog.stats.duplicate(true)
			exigir(cap.get("alvos",[]).size()>=1,"Destino "+chave)
			for i in cap.alvos.size():
				m._ir("origem")
				await process_frame
				for c in m.corpo.get_children():
					if c is Button or c is Label:
						exigir(c.position.x>=0 and c.get_rect().end.x<=417 and c.get_rect().end.y<=205,"Limites de "+c.text)
				if cap.alvos.size()==2 and i==0:
					await foto("escolha_"+avatar)
				m.corpo.get_node("origem_alvo_"+str(i)).pressed.emit()
				var mapa=m.corpo.get_node("MapaIlha")
				exigir(mapa.alvo==cap.alvos[i].celula and not mapa.caminho.is_empty(),chave+" caminho "+cap.alvos[i].nome)
				exigir(s.guia.destino=="" and s.prog.stats==antes, "A prévia não pode escolher o destino")
				exigir(mapa.previa.ao_chegar==cap.alvos[i].chegada and m.status.text.contains(cap.alvos[i].chegada), "Dica exata "+chave)
				if cap.alvos.size()==2 and i==1:
					await foto("rota_"+avatar)
					m.corpo.get_node("mapa_pista").pressed.emit()
					exigir(mapa.alvo==cap.alvos[0].celula,"Primeira opção")
					m.corpo.get_node("mapa_pista2").pressed.emit()
					exigir(mapa.alvo==cap.alvos[1].celula,"Segunda opção")
			# Apenas o ensaio de UI avança por um estado de vitrine.
			# O roteiro completo de ações e save fica em capitulos_origem_tests.
			s.prog.historia_vista.append(chave)
			s.prog.stats["saga_"+chave]=6+Cap.ORDEM[avatar].find(chave)
			if chave in ["lua_medida","banca_convite"]:
				s.prog.stats[Cap.ESCOLHA]=1
		m._ir("origem")
		exigir(m.corpo.get_node("dica_origem").text==Cap.legado(s).texto,"Memória final")
		m.queue_free()
		await process_frame
	var livre=Farm.nova_carreira_configurada(Perfis.criar("vida_livre","classico"))
	var u:=UI.new()
	root.add_child(u)
	u.abrir(livre,ThemeDB.fallback_font,{})
	u._ir("diario")
	exigir(not u.corpo.has_node("abrir_origem"),"Vida livre sem trama obrigatória")
	u.queue_free()
	await process_frame
	print("DIARIO_ORIGEM checks=",total," falhas=",falhas)
	if falhas==0:
		print("DIARIO_ORIGEM_OK")
	quit(1 if falhas else 0)
