extends "rota_mm48.gd"
## Começa com dinheiro para uma ampliação. Todos os ingredientes da venda
## saem do pomar e o pagamento é feito pelos botões de atendimento do jogo.
## As idas longas usam o guia e o motor de caminhada. O filme reúne as
## cenas de serviço com 20 quadros/s, deixando o trânsito entre elas de fora.
## FEIRA49_OUT e FEIRA49_FILME opcionais, ROTA_AVATAR e resolução 1170 × 540.
## Gravar com --fixed-fps 20 para casar os avisos do HUD com o passo de 50 ms.
const PORTAO:=Vector2i(18,10)
const LARANJEIRA:=Vector2i(27,4)
const TRIAGEM:=F.Frutos.TRIAGEM+Vector2i.DOWN
const LEVAR:=F.Frutos.CESTA+Vector2i.DOWN
const MOSTRUARIO:=F.Frutos.BANCA+Vector2i.DOWN
const ENCOMENDA:=F.Frutos.PEDIDO+Vector2i.DOWN
const OFICINA:=Vector2i(69,19)
const CAPITAL:=600
const INICIO:=31
const LEGENDAS_FEIRA:={
	"antes_da_obra":"Antes da obra", "alimentar":"Cocho servido",
	"ovos":"Ovos recolhidos", "portinhola":"Saída do bando",
	"colheita_disponivel":"Laranjas maduras", "colher_fruta":"Laranjeira colhida",
	"frutos_triar":"Triagem", "frutos_levar":"Cesta a caminho",
	"antes_da_exposicao":"Chegada à feira", "frutos_expor":"Duas laranjas na banca",
	"frutos_entregar":"Encomenda de Lúcia", "frutos_vender":"Venda por unidade",
	"banca_esgotada":"Estoque vendido após recarga", "compra":"Ampliação encomendada a Bento",
	"amanhecer":"Saída de casa após dormir e recarregar",
	"obra":"Galinheiro em obras", "ampliado":"Seis vagas na manhã seguinte",
	"banca_no_dia_seguinte":"Retorno à banca após dormir e recarregar"
}

func foto(nome:String) -> void:
	assert(m.hud.visible and m.touch.visible and s._pe_livre(s.pos))
	print("FEIRA49_FOTO ",nome," ",s.day," ",s.hora_texto()," ",s.celula()," ",s.clima)
	if saida=="":
		return
	var png:="%s_%02d_%s.png"%[s.avatar,album.size()+1,nome]
	m.world.camera.force_update_scroll()
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	assert(im.get_size()==Vector2i(1170,540))
	assert(im.save_png(saida.path_join(png))==OK)
	var titulo:String=LEGENDAS_FEIRA[nome]
	album.append("![%s](%s)\n\n%s · dia %d · %s · %s · %s"%[
		titulo,png,titulo,s.day,s.hora_texto(),s.clima,s.celula()])

func galinheiro() -> void:
	await andar(PORTAO)
	await tocar(s.lay.PORTEIRA)
	assert(s.lay.porteira_aberta)
	await andar(Vector2i(19,8))
	var patio=m.world._servico
	assert(patio.terreiro.lote.is_visible_in_tree() and not patio.terreiro.obra_ninho.visible and not patio.abrigo.visible)
	await foto("antes_da_obra")
	var r:int=s.inv.racao
	await acionar("alimentar")
	assert(s.alimentadas==2 and s.inv.racao==r-2*F.Defs.RACAO_POR_GALINHA)
	assert(patio.racao_servida.is_visible_in_tree())
	await andar(Vector2i(18,8))
	await acionar("ovos")
	assert(not patio.terreiro.ovos.visible and not patio.terreiro.lote.visible)
	assert(s.inv.ovo==2 and s.ovos_prontos==0 and s.chocando.is_empty())
	await andar(Vector2i(21,8))
	await tocar(Vector2i(21,7))
	assert(s.celula()==Vector2i(21,8) and s.inv.ovo==2 and s.chocando.is_empty())
	await foto("portinhola")
	if saida!="" and cinema=="":
		await create_timer(1.1).timeout

func colher() -> void:
	await andar(LARANJEIRA)
	s.facing="cima"
	await quadros(6)
	assert(s.contexto().get("fruta")=="pomar1")
	await foto("colheita_disponivel")
	await acionar("colher_fruta")
	assert(not s.fruta_disponivel("pomar1") and s.inv.laranja==2)

func preparar() -> void:
	await andar(TRIAGEM)
	assert(F.Frutos.estado(s)=="vazio")
	await acionar("frutos_triar")
	assert(F.Frutos.estado(s)=="mesa" and s.inv.get("laranja",0)==0)
	await retomar()
	assert(F.Frutos.estado(s)=="mesa" and not F.Frutos.reacao(s,"bento").is_empty())
	var pomar=m.world.triagem
	assert(pomar.capim.modulate.a<0.5)
	assert(pomar.lote.size()==2 and not pomar.carga.visible)
	for fruto in pomar.lote:
		assert(fruto.is_visible_in_tree())
	await andar(LEVAR)
	await acionar("frutos_levar")
	assert(F.Frutos.estado(s)=="cesta")
	await retomar()
	assert(F.Frutos.estado(s)=="cesta" and not F.Frutos.reacao(s,"lucia").is_empty())
	await andar(Vector2i(28,6))
	assert(not pomar.cesto.visible and pomar.carga.is_visible_in_tree())
	assert(pomar.capim.modulate.a==1.0)

func negociar(pedido:bool) -> void:
	await trecho(Vector2i(48,20))
	gravar(true)
	await andar(MOSTRUARIO)
	await foto("antes_da_exposicao")
	await acionar("frutos_expor")
	await retomar()
	assert(F.Frutos.estoque(s)==2 and F.Frutos.estado(s)=="exposto")
	var venda=m.world.feira_vila
	assert(not m.world.triagem.carga.visible)
	assert(venda.laranjas[0].is_visible_in_tree() and venda.laranjas[1].is_visible_in_tree())
	var racao:int=s.inv.racao
	if pedido:
		await andar(ENCOMENDA)
		await acionar("frutos_entregar")
		assert(s.gold==CAPITAL+64 and s.inv.racao==racao+2)
	else:
		await acionar("frutos_vender")
		await retomar()
		assert(F.Frutos.estoque(s)==1 and s.gold==CAPITAL+36)
		assert(venda.laranjas[0].is_visible_in_tree() and not venda.laranjas[1].visible)
		assert(not F.Frutos.reacao(s,"teo").is_empty())
		await acionar("frutos_vender")
		assert(s.gold==CAPITAL+72 and s.inv.racao==racao)
	await retomar()
	assert(F.Frutos.estoque(s)==0 and F.Frutos.estado(s)=="vendido")
	assert(not venda.laranjas[0].visible and not venda.laranjas[1].visible)
	assert(F.Frutos.encomenda(s)==pedido and not F.Frutos.reacao(s,"lucia").is_empty())
	# Mesmo depois de recarregar com o intervalo de proteção expirado.
	var antes:=valores()
	acao()
	await quadros(9)
	assert(antes==valores())
	await foto("banca_esgotada")
	await andar(Vector2i(55,20))
	gravar(false)

func ampliar() -> void:
	await trecho(OFICINA)
	gravar(true)
	assert(s.lay.sala_aberta("oficina",s.minute))
	m.touch.vetor=Vector2.UP
	for i in 35:
		await quadros(1)
		if s.loc=="oficina" and s.pos.y<=5*16+10:
			break
	assert(s.loc=="oficina" and s.celula().y==5)
	m.touch.vetor=Vector2.RIGHT
	for i in 12:
		if s.pos.x>=12*16+8:
			break
		await quadros(1)
	m.touch.vetor=Vector2.UP
	await quadros(1)
	m.touch.vetor=Vector2.ZERO
	await quadros(8)
	assert(s.contexto().tipo=="oficina" and s.contexto().ok,str(s.contexto()))
	var antes:int=s.gold
	acao()
	await quadros(6)
	assert(m.tela_aberta)
	var botao:Button=m.find_child("item_ampliacao",true,false)
	assert(botao!=null and not botao.disabled and botao.is_visible_in_tree())
	var catalogo=botao.get_parent().get_parent()
	assert(catalogo.modo=="oficina")
	botao.pressed.emit()
	assert(s.gold==antes)
	m.find_child("confirmar_reforma",true,false).pressed.emit()
	assert(s.entregas.ampliacao==1 and s.gold==antes-CAPITAL)
	await quadros(12)
	if saida!="" and cinema=="":
		await create_timer(0.3).timeout
	assert(m.hud.lbl_ouro.text=="%d moedas"%s.gold)
	await foto("compra")
	catalogo.fechar_menu()
	await quadros(5)
	assert(not m.tela_aberta)
	m.touch.vetor=Vector2.DOWN
	for i in 34:
		await quadros(1)
		if s.loc=="fazenda":
			break
	m.touch.vetor=Vector2.ZERO
	await quadros(6)
	assert(s.loc=="fazenda" and s.celula()==OFICINA)
	gravar(false)
	await retomar()
	assert(s.entregas.ampliacao==1 and s.vagas_galinheiro==4 and s.gold==antes-CAPITAL)

func rodar() -> void:
	pasta=""
	cinema=OS.get_environment("FEIRA49_FILME")
	saida=OS.get_environment("FEIRA49_OUT")
	s.avatar="feminino" if OS.get_environment("ROTA_AVATAR")=="feminino" else "masculino"
	arquivo="user://mm49_feira_"+s.avatar+".json"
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
	assert(s.clima=="sol" and s.previsao()=="chuva")
	await quadros(6)
	gravar(true)
	await galinheiro()
	await colher()
	await preparar()
	gravar(false)
	var pedido:bool=s.avatar=="feminino"
	await negociar(pedido)
	await ampliar()
	await trecho(PORTAO)
	gravar(true)
	await andar(Vector2i(21,8))
	await tocar(Vector2i(21,7))
	assert(s.entregas.ampliacao==1 and s.vagas_galinheiro==4 and s.inv.ovo==2)
	assert(m.world._servico.terreiro.obra_ninho.is_visible_in_tree() and not m.world._servico.abrigo.visible)
	await foto("obra")
	await andar(PORTAO)
	await andar(CASA)
	var ganhos:=64 if pedido else 72
	# A primeira travessia da soleira paga a missão Chegada, além da feira.
	assert(s.gold==ganhos and not s.prog.missoes_ok.has("chegada"))
	var saldo_final:=ganhos+20
	var provisoes:Dictionary=s.inv.duplicate()
	await dormir()
	assert(s.day==INICIO+1 and s.clima=="chuva" and s.vagas_galinheiro==6)
	assert(s.entregas.get("ampliacao",0)==0 and s.inv==provisoes and s.gold==saldo_final and s.prog.missoes_ok==["chegada"])
	assert(F.Frutos.estado(s)=="vazio" and not F.Frutos.reacao(s,"lucia").is_empty())
	assert(s.prog.stats.ouro_vendido==ganhos and s.prog.stats.receita_coleta==ganhos)
	assert(not s.fruta_disponivel("pomar1") and s.ovos_prontos==2)
	await sair()
	await foto("amanhecer")
	await andar(PORTAO)
	if not s.lay.porteira_aberta:
		await tocar(s.lay.PORTEIRA)
	await andar(Vector2i(21,8))
	await tocar(Vector2i(21,7))
	assert(m.world._servico.abrigo.is_visible_in_tree() and not m.world._servico.terreiro.obra_ninho.visible)
	await foto("ampliado")
	await andar(Vector2i(18,8))
	await acionar("ovos")
	assert(s.inv.ovo==4 and s.ovos_prontos==0 and s.chocando.is_empty())
	await andar(PORTAO)
	gravar(false)
	await trecho(MOSTRUARIO)
	gravar(true)
	s.facing="cima"
	await quadros(12)
	assert(m.world.feira_vila.geleia.is_visible_in_tree()==pedido)
	await foto("banca_no_dia_seguinte")
	assert(s.contexto().tipo=="frutos_info" and not s.contexto().ok)
	acao()
	await quadros(6)
	assert(s.gold==saldo_final and s.inv.ovo==4 and s.inv.get("laranja",0)==0)
	await andar(Vector2i(50,20))
	gravar(false)
	await trecho(CASA)
	await retomar()
	assert(s.gold==saldo_final and s.vagas_galinheiro==6 and s.inv.ovo==4)
	if saida!="":
		var f:=FileAccess.open(saida.path_join(s.avatar+".md"),FileAccess.WRITE)
		assert(f!=null and album.size()==(18 if pedido else 19))
		f.store_string("# Do terreiro à feira · "+s.avatar+"\n\n"+"\n\n".join(album)+"\n")
		f.close()
	print("ROTA_FEIRA_MM49_OK ",s.avatar," pedido=",pedido," vendas=",ganhos," saldo=",s.gold," dias=2 vagas=6 quadros=",frames)
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	quit()
