extends "rota_feira_mm49.gd"
## O café nasce de uma venda real na véspera. Não prepara datas nem
## créditos de visita. ROTA_AVATAR, CAFE_DESTINO (lucia ou bento, opcional)
## e CAFE49_OUT para as capturas da segunda manhã em 1170 × 540.
const R=F.Frutos
var pasta_cafe:=OS.get_environment("CAFE49_OUT")
var destino:=OS.get_environment("CAFE_DESTINO")
var provas:=0

func no_hud(l:Label) -> void:
	assert(l.is_visible_in_tree() and l.modulate.a>0.5 and not l.text.is_empty())
	var caixa:=l.get_global_rect()
	assert(root.get_visible_rect().encloses(caixa),str([caixa,l.text]))
	assert(l.size.x>=l.get_combined_minimum_size().x)
	for tecla in [m.touch.rect_a,m.touch.rect_b]:
		assert(not caixa.intersects(tecla),l.text)

func registrar(fase:String,com_retorno:=false) -> void:
	m.world.camera.force_update_scroll()
	await process_frame
	assert(m.hud.visible and m.touch.visible and s._pe_livre(s.pos))
	no_hud(m.hud.rotulo_ctx)
	no_hud(m.hud.lbl_ouro)
	assert(m.hud.lbl_ouro.text=="%d moedas"%s.gold)
	if com_retorno:
		var retorno:Label=m.hud.confirmacao
		if fase=="energia_cheia":
			# Uma recusa usa um aviso sobre o personagem.
			retorno=null
			for l in m.hud.find_children("*","Label",true,false):
				if l.text=="Energia cheia" and l.is_visible_in_tree():
					retorno=l
					break
		assert(retorno!=null)
		no_hud(retorno)
		assert(not m.hud.rotulo_ctx.get_global_rect().intersects(retorno.get_global_rect()))
	if fase=="confirmar_apos_recarga":
		assert(m.hud.rotulo_ctx.text.contains("2 ovos") and m.hud.rotulo_ctx.text.contains("32 ouro"))
	if fase=="pista":
		assert(m.hud.rotulo_ctx.text.contains("direita") and m.hud.rotulo_ctx.text.contains("12h"))
	provas+=1
	print("CAFE49 ",fase," ",s.hora_texto()," ",s.celula()," ",s.gold," moedas ",s.energy," energia ",s.inv.ovo," ovos ",m.hud.rotulo_ctx.text)
	if pasta_cafe!="":
		await RenderingServer.frame_post_draw
		var im:=root.get_texture().get_image()
		assert(im.get_size()==Vector2i(1170,540))
		var png:="%s_%s_%02d_%s.png"%[s.avatar,destino,provas,fase]
		assert(im.save_png(pasta_cafe.path_join(png))==OK)
		if com_retorno:
			await create_timer(1.1).timeout

func foto(nome:String) -> void:
	# acionar registra logo após bloquear os toques rápidos no alvo e em A.
	if nome in ["frutos_bilhete","frutos_ovos","frutos_geleia"]:
		await registrar(nome.trim_prefix("frutos_"),true)

func mirar_banca(c:Vector2i) -> void:
	await trecho(c)
	s.facing="cima"
	await quadros(8)
	assert(s.celula()==c and s.alvo()==c+Vector2i.UP and s.minute<720)

func provar_geleia() -> void:
	var geleia=m.world.feira_vila.geleia
	assert(s.energy==s.energia_max() and geleia.is_visible_in_tree())
	assert(s.contexto().tipo=="frutos_info" and not s.contexto().ok)
	var antes:=valores()
	acao()
	await quadros(2)
	assert(antes==valores() and R.cafe_aberto(s))
	await registrar("energia_cheia",true)
	await retomar()
	assert(geleia.is_visible_in_tree() and R.cafe_aberto(s))
	# Cinco golpes da enxada custam 20. O pão devolve só 18.
	await trecho(Vector2i(15,13))
	for x in range(14,9,-1):
		await andar(Vector2i(x+1,13))
		m._selecionar_ferramenta(0)
		await quadros(3)
		m.world.camera.force_update_scroll()
		var alvo:=Vector2i(x,13)
		if x==10:
			assert(s.energy==s.energia_max()-16)
			if pasta_cafe!="":
				await create_timer(1.1).timeout
			await registrar("quatro_sulcos")
		await tocar(alvo)
		assert(s.soil.has(alvo) and s.soil[alvo].lavrado)
	assert(s.energy==s.energia_max()-20)
	m._selecionar_ferramenta(F.Defs.TOOLS.find("mao"))
	if pasta_cafe!="":
		await create_timer(1.4).timeout
	await mirar_banca(ENCOMENDA)
	assert(s.contexto().tipo=="frutos_geleia" and s.contexto().ganho==18)
	await registrar("pao_disponivel")
	var saldo:int=s.gold
	await acionar("frutos_geleia")
	assert(s.energy==s.energia_max()-2 and s.gold==saldo and s.inv.ovo==2 and not geleia.visible)
	assert(s.prog.stats.ouro_vendido==64)

func ler_bilhete() -> void:
	assert(not m.world.feira_vila.geleia.visible and s.contexto().tipo=="frutos_bilhete")
	assert(s.contexto().ouro==32 and s.inv.ovo==2)
	var saldo:int=s.gold
	await registrar("pedido")
	await acionar("frutos_bilhete")
	assert(s.inv.ovo==2 and s.gold==saldo and s.prog.stats[R.BILHETE]==s.day)
	await retomar()
	assert(R.cafe_aberto(s) and s.contexto().tipo=="frutos_ovos" and s.contexto().ouro==32)
	await registrar("confirmar_apos_recarga")
	await acionar("frutos_ovos")
	assert(s.inv.get("ovo",0)==0 and s.gold==saldo+32 and not s.prog.stats.has(R.BILHETE))
	assert(s.prog.stats.ouro_vendido==104 and s.prog.stats.receita_animal==32 and s.prog.stats.receita_coleta==72)

func rodar() -> void:
	pasta=""
	cinema=""
	saida=""
	s.avatar="feminino" if OS.get_environment("ROTA_AVATAR")=="feminino" else "masculino"
	if destino=="":
		destino="lucia" if s.avatar=="feminino" else "bento"
	assert(destino in ["lucia","bento"])
	arquivo="user://mm49_cafe_%s_%s.json"%[s.avatar,destino]
	s.day=INICIO
	s.clima=F.clima_do_dia(s.day)
	s.minute=600
	s.gold=CAPITAL
	s.alimentadas=0
	s.ovos_prontos=2
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(s.salvar(arquivo))
	m.save_path=arquivo
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	await quadros(6)
	await galinheiro()
	await colher()
	await preparar()
	await negociar(destino=="lucia")
	await dormir()
	await sair()
	assert(s.day==INICIO+1 and s.clima=="chuva" and R.cafe_aberto(s))
	if pasta_cafe!="":
		await create_timer(1.5).timeout
	await mirar_banca(MOSTRUARIO)
	assert(s.contexto().rotulo=="Café à direita até 12h")
	await registrar("pista")
	await mirar_banca(ENCOMENDA)
	if destino=="lucia":
		await provar_geleia()
	else:
		await ler_bilhete()
	assert(not R.cafe_aberto(s) and s.prog.stats[R.CAFE]==s.day)
	var fim:=valores()
	await retomar()
	assert(not R.cafe_aberto(s) and s.contexto().tipo=="frutos_info" and not s.contexto().ok)
	assert(not m.world.feira_vila.geleia.visible)
	await registrar("servido_apos_recarga")
	acao()
	await quadros(8)
	await tocar(R.PEDIDO)
	assert(fim==valores() and provas==6)
	await trecho(CASA)
	await retomar()
	assert(not R.cafe_aberto(s) and s.gold==fim[2] and s.inv==fim[0] and s.energy==fim[3])
	print("ROTA_CAFE_MM49_OK ",s.avatar," ",destino," saldo=",s.gold," energia=",s.energy," provas=",provas)
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	quit()
