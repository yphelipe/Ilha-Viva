extends "rota_mm47.gd"
## Cinco visitas desde a fazenda, sem teleporte. Preparação no dia 12 com
## material das duas obras e três bagres. Avanço do relógio antes da visita noturna.
## REDES_OUT para as fotos. REDES_FILME grava trechos no cais a 20 quadros/s.
const LOTE:=Vector2i(88,63)
const PEIXARIA:=Vector2i(85,63)
const VARAL:=Vector2i(86,63)
const CESTO:=Vector2i(90,63)
const CHEGADA:=Vector2i(80,63)
var cinema:=OS.get_environment("REDES_FILME")
var frames:=0
var usos:=0
var idas:=0

func foto(nome:String) -> void:
	assert(m.hud.visible and m.touch.visible and s._pe_livre(s.pos))
	print("REDES_FOTO ",nome," ",s.day," ",s.hora_texto()," ",s.celula()," ",s.clima)
	if saida=="":
		return
	var png:="%s_%02d_%s.png"%[s.avatar,album.size()+1,nome]
	m.world.camera.force_update_scroll()
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	assert(im.get_size()==Vector2i(1170,540))
	assert(im.save_png(saida.path_join(png))==OK)
	var titulo:=nome.trim_prefix("redes_").replace("_"," ").capitalize()
	album.append("![%s](%s)\n\n%s · dia %d · %s · %s · %s"%[
		titulo,png,titulo,s.day,s.hora_texto(),s.clima,s.celula()])

func gravar(ativo:bool) -> void:
	if ativo:
		n=frames
		pasta=cinema
	else:
		frames=n
		pasta=""

func valores() -> Array:
	return [s.inv.duplicate(true),s.prog.stats.duplicate(true),s.gold,s.energy,s.pos,s.day,s.avatar]

func retomar() -> void:
	var antes:=valores()
	assert(m._salvar_sessao() and s.carregar(arquivo)=="")
	assert(antes==valores())
	m.world.redesenhar()
	await quadros(8)

func acionar(tipo:String) -> void:
	s.facing="cima"
	await quadros(8)
	var ctx:Dictionary=s.contexto()
	assert(ctx.tipo==tipo and ctx.ok,str([tipo,ctx]))
	m.world.camera.force_update_scroll()
	var p:Vector2=m.world.get_global_transform_with_canvas()*(Vector2(s.alvo()*16)+Vector2(8,8))
	assert(root.get_visible_rect().has_point(p) and int(m.touch.seletor_slot.call(p))<0)
	var antes:=valores()
	# Arrastar para fora cancela a intenção, mesmo com estoque disponível.
	dedo(p,true)
	dedo(p+Vector2(12,0),false)
	assert(antes==valores() and m.trajeto.pontos.is_empty())
	if s.avatar=="masculino":
		dedo(p,true)
		dedo(p,false)
	else:
		acao()
	var depois:=valores()
	assert(antes!=depois and m.trajeto.pontos.is_empty(),str([tipo,p]))
	var msg:String=m.hud.confirmacao.text
	await quadros(2)
	acao()
	dedo(p,true)
	dedo(p,false)
	assert(depois==valores() and m.hud.confirmacao.text==msg,tipo)
	await foto(tipo)
	await quadros(10)
	usos+=1
	if saida!="" and cinema=="":
		await create_timer(1.1).timeout

func chegar() -> void:
	await trecho(RANCHO)
	await trecho(PASSAGEM)
	await trecho(NORTE_OESTE)
	await trecho(NORTE_LESTE)
	idas+=1

func voltar() -> void:
	await trecho(SUL_LESTE)
	await trecho(SUL_OESTE)
	await trecho(ATALHO)
	await trecho(POMAR)

func amanhecer(estado:String,lote:String) -> void:
	gravar(false)
	await voltar()
	await dormir()
	assert(s.Redes.estado(s)==estado and s.Redes.lote(s)==lote)
	await sair()
	await chegar()

func entrada(poste:Vector2i) -> void:
	await trecho(CHEGADA)
	gravar(true)
	await andar(poste)
	await quadros(3)

func rodar() -> void:
	pasta=""
	saida=OS.get_environment("REDES_OUT")
	s.avatar="feminino" if OS.get_environment("ROTA_AVATAR")=="feminino" else "masculino"
	arquivo="user://mm48_redes_"+s.avatar+".json"
	s.day=12
	s.minute=600
	s.inv.madeira=4
	s.inv.pedra=2
	s.inv.bagre=3
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(s.salvar(arquivo))
	m.save_path=arquivo
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	var vendido:int=s.prog.stats.get("ouro_vendido",0)
	var racao:int=s.inv.racao
	await quadros(6)
	await chegar()
	await entrada(LOTE)
	assert(s.Redes.estado(s)=="terreno")
	await foto("terreno")
	await acionar("redes_construir")
	await retomar()
	assert(s.Redes.estado(s)=="obra" and s.inv.madeira==2 and s.inv.pedra==1)
	await amanhecer("aberta","vazio")
	await entrada(PEIXARIA)
	await foto("aberta")
	var caixa:int=s.gold
	await acionar("redes_vender")
	assert(s.inv.bagre==2 and s.gold==caixa+18)
	await andar(VARAL)
	await acionar("redes_secar")
	await retomar()
	assert(s.Redes.lote(s)=="secando" and s.inv.bagre==1)
	await amanhecer("aberta","pronto")
	await entrada(VARAL)
	assert(s.clima=="chuva")
	await foto("primeiro_lote_pronto")
	caixa=s.gold
	await acionar("redes_entregar")
	assert(s.Redes.entregas(s)==1 and s.inv.adubo==1 and s.gold==caixa+42)
	await andar(LOTE)
	await acionar("redes_ampliar")
	await retomar()
	assert(s.Redes.estado(s)=="ampliando" and s.inv.madeira==0 and s.inv.pedra==0)
	await amanhecer("ampliada","vazio")
	s.avancar_minutos(1200.0-s.minute)
	await entrada(VARAL)
	await foto("ampliada_noite")
	await acionar("redes_secar")
	assert(s.Redes.lote(s)=="secando" and s.inv.bagre==0)
	# Contorno real, com apoio atrás do telhado e nos dois lados.
	for xy in [Vector2i(84,63),Vector2i(84,59),Vector2i(88,59)]:
		await andar(xy)
	await foto("atras_da_cobertura")
	await andar(Vector2i(91,59))
	await andar(Vector2i(91,63))
	await amanhecer("ampliada","pronto")
	await trecho(MERCADO)
	gravar(true)
	await retomar()
	caixa=s.gold
	await acionar("redes_entregar")
	await retomar()
	assert(s.Redes.entregas(s)==2 and s.inv.adubo==2 and s.gold==caixa+42)
	assert(s.Redes.sobras(s)==1 and s.Redes.lote(s)=="vazio")
	gravar(false)
	await entrada(CESTO)
	await foto("prensa_pronta")
	await acionar("redes_coletar")
	await retomar()
	assert(s.Redes.sobras(s)==0 and s.inv.racao==racao+1)
	var saldo:=valores()
	acao()
	assert(valores()==saldo)
	gravar(false)
	await voltar()
	await trecho(CASA)
	assert(s.prog.stats.ouro_vendido-vendido==102)
	assert(idas==5 and usos==8 and s.day==16)
	if saida!="":
		var f:=FileAccess.open(saida.path_join(s.avatar+".md"),FileAccess.WRITE)
		assert(f!=null and album.size()==14)
		f.store_string("# Casa das Redes · "+s.avatar+"\n\n"+"\n\n".join(album)+"\n")
		f.close()
	print("ROTA_MM48_OK ",s.avatar," visitas=",idas," acoes=",usos," ouro=",s.prog.stats.ouro_vendido-vendido," quadros=",frames)
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	quit()
