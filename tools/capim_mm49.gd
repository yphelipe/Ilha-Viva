extends "costa_mm45.gd"
## A versão aprovada é o recurso capim_p1 já existente. Testar o botão A,
## inclusive duas pressões durante o golpe e outra após o contato.
const ALVO:=Vector2i(23,6)
const PILHA:=F.EstoqueTx.MAX_PILHA
const ART=preload("res://scripts/art.gd")
func rodar() -> void:
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"])
	arquivo="user://mm49_capim_"+s.avatar+".json"
	s.day=68
	s.minute=675
	s.inv.racao=PILHA
	s.pos=F._centro(ALVO+Vector2i.DOWN)
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("foice")
	assert(s.salvar(arquivo))
	m.save_path=arquivo
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	saida=OS.get_environment("FEIRA49_OUT")
	await quadros(2)
	var folha:Node2D=m.world.objetos_nodes.capim_p1
	assert(folha.visible and folha.get_child(-1).texture==ART.tex("sprites/capim_limao_mm49"))
	assert(folha.get_child(-1).global_position==Vector2(362,84))
	assert(m.world.objetos_nodes.capim_p3.get_child(-1).texture!=folha.get_child(-1).texture)
	assert(s._pe_livre(F._centro(ALVO)) and s.contexto().get("recurso")=="capim_p1",str(s.contexto()))
	acao()
	await quadros(24)
	assert(s.inv.racao==PILHA and folha.visible and s.recurso_disponivel("capim_p1"))
	s.inv.racao=0
	await foto("touceira")
	acao()
	acao()
	await quadros(24)
	assert(s.inv.racao==1 and not folha.visible and not s.recurso_disponivel("capim_p1"))
	acao()
	await quadros(16)
	assert(s.inv.racao==1 and not folha.visible)
	await foto("ceifada")
	assert(s.salvar(arquivo) and s.carregar(arquivo)=="")
	assert(s.inv.racao==1 and not s.recurso_disponivel("capim_p1"))
	await andar(ALVO)
	await andar(Vector2i(25,5))
	s.facing="cima"
	assert(s.contexto().tipo=="frutos_info" and s.alvo()==F.Frutos.TRIAGEM)
	for i in range(1,7):
		s.dormir(false)
		s.loc="fazenda"
		s.pos=F._centro(ALVO+Vector2i.DOWN)
		s.facing="cima"
		assert(s.salvar(arquivo) and s.carregar(arquivo)=="")
		m.world.atualizar(0.1)
		assert(s.recurso_disponivel("capim_p1")==(i==6) and folha.visible==(i==6))
	print("CAPIM_MM49_OK ",s.avatar," racao=1 rebrota=6")
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	# O driver Dummy ainda pode manter uma voz até o próximo ciclo.
	# Mesmo encerramento das rotas de feira e da costa.
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	quit()
