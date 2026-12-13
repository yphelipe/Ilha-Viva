extends "costa_mm45.gd"
## Dia 13 na fazenda com um ovo. Viveiro, duas noites, ida e volta pelas
## duas passagens. Só avançamos o relógio no baixio e antes do regresso.
## ROTA_AVATAR=feminino ou masculino. MARES_OUT opcional, --resolution 1170x540.
const Pesca=preload("res://scripts/ui/pesca_view.gd")
const NORTE_OESTE:=Vector2i(52,62)
const NORTE_LESTE:=Vector2i(57,62)
const SUL_OESTE:=Vector2i(49,66)
const SUL_LESTE:=Vector2i(56,66)
const BAIXIO:=Vector2i(59,62)
const MESA:=Vector2i(74,61)
const MERCADO:=Vector2i(66,65)
const LEGENDAS:={
	"viveiro_abrir":"Abertura do viveiro",
	"viveiro_plantar":"Semeadura comunitária",
	"norte_ida":"Passagem norte na chuva",
	"baixa":"Baixio antes da virada",
	"mares_abrir":"Convite na maré baixa",
	"alta":"Mesmo apoio na maré alta",
	"mordida":"Peixe na linha",
	"fisgada":"Controle da vara",
	"mares_cozinhar":"Caldo de peixe e ovo",
	"mares_reservar":"Mudas para casa",
	"mares_abastecer":"Entrega à feira",
	"sul_volta":"Regresso pela passagem sul à noite",
	"sul_ida":"Passagem sul na manhã seguinte",
	"antes":"Retomada antes do pagamento",
	"mares_premio":"Recompensa na banca",
	"depois":"Retomada depois do pagamento",
	"norte_volta":"Regresso pela passagem norte"
}
var album:=PackedStringArray()
var cruzamentos:=0
var especie:String

func foto(nome:String) -> void:
	assert(m.hud.visible and m.touch.visible)
	print("MARES_FOTO ",nome," ",s.day," ",s.hora_texto()," ",s.celula())
	if saida=="":
		return
	var png:="%s_%02d_%s.png"%[s.avatar,album.size()+1,nome]
	m.world.camera.force_update_scroll()
	await process_frame
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	assert(im.get_size()==Vector2i(1170,540))
	assert(im.save_png(saida.path_join(png))==OK)
	album.append("![%s](%s)\n\n%s · dia %d · %s · %s · %s"%[
		LEGENDAS[nome],png,LEGENDAS[nome],s.day,s.hora_texto(),s.clima,s.celula()])

func sair() -> void:
	await super.sair()
	if saida!="":
		# Os avisos de amanhecer usam tempo real. Não arrastá-los até o litoral.
		await create_timer(1.5).timeout

func atender(tipo:String) -> void:
	await super.atender(tipo)
	if saida!="":
		await create_timer(1.1).timeout

func dedo(p:Vector2,pressionado:bool) -> void:
	var ev:=InputEventScreenTouch.new()
	ev.position=p
	ev.pressed=pressionado
	m.touch._input(ev)

func cruzar(de:Vector2i,ate:Vector2i,nome:String) -> void:
	await trecho(de)
	m.world.camera.force_update_scroll()
	var p:Vector2=m.world.get_global_transform_with_canvas()*(Vector2(ate*16)+Vector2(8,8))
	assert(root.get_visible_rect().has_point(p) and int(m.touch.seletor_slot.call(p))<0)
	dedo(p,true)
	dedo(p,false)
	assert(not m.trajeto.pontos.is_empty())
	var passou:=false
	for i in 40:
		if m.trajeto.pontos.is_empty():
			break
		passo()
		assert(s.celula().y==de.y)
		if not passou and s.celula().x==54:
			assert(m._se_moveu)
			await foto(nome)
			passou=true
	assert(passou and s.celula()==ate and m.trajeto.pontos.is_empty())
	cruzamentos+=1

func reabrir(estado:String) -> void:
	conferir_save()
	var pos:Vector2=s.pos
	var saldo:Dictionary=s.inv.duplicate()
	var hoje:int=s.day
	assert(s.carregar(arquivo)=="")
	assert(s.day==hoje and s.inv==saldo and s.pos==pos and s.Mares.estado(s)==estado)
	m.world.redesenhar()
	await quadros(9)

func pescar() -> void:
	var ctx:Dictionary=s.contexto()
	assert(ctx.tipo=="pescar" and ctx.ok and s.Mares.alta(s),str(ctx))
	var quantidades:Dictionary=s._populacao(ctx.habitat).duplicate()
	var mochila:Dictionary=s.inv.duplicate()
	var lancamentos:int=s.pescas
	var energia:int=s.energy
	var custo:int=s.custo_pesca()
	acao()
	acao()
	assert(m.pesca!=null and s.pescas==lancamentos+1)
	var linha:Pesca=m.pesca
	linha.set_process(false)
	especie=s.peixe_da_linha()
	var espera:=true
	var fisgada:=true
	for i in 620:
		if m.pesca==null:
			break
		var puxar:=false
		if linha.fase==Pesca.Fase.MORDIDA and linha.t>=0.15:
			if espera:
				await foto("mordida")
				espera=false
			puxar=true
		elif linha.fase==Pesca.Fase.DUELO:
			var d:=linha.duelo
			if fisgada and d.tempo>1.0:
				await foto("fisgada")
				fisgada=false
			puxar=d.peixe>d.centro_zona()+d.zona_vel*0.14
		if puxar!=m.touch.segurando_a:
			dedo(m.touch.rect_a.get_center(),puxar)
		await quadros(1)
		linha._process(0.05)
	mochila[especie]=mochila.get(especie,0)+1
	quantidades[especie]-=1
	assert(m.pesca==null and not m.touch.segurando_a and not espera and not fisgada)
	assert(s.inv==mochila and s._populacao(ctx.habitat)==quantidades)
	assert(s.energy==energia-custo and s.pescas==lancamentos+1)
	assert(s.celula()==BAIXIO and s.Mares.estado(s)=="cozinha")
	print("MARES_PESCA_OK ",especie," ",ctx.habitat)

func rodar() -> void:
	saida=OS.get_environment("MARES_OUT")
	s.avatar="feminino" if OS.get_environment("ROTA_AVATAR")=="feminino" else "masculino"
	arquivo="user://mm47_mares_"+s.avatar+".json"
	s.day=13
	s.minute=675
	s.inv.ovo=1
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(s.salvar(arquivo))
	m.save_path=arquivo
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	await quadros(6)
	await trecho(RANCHO)
	await trecho(PASSAGEM)
	await atender("viveiro_abrir")
	await trecho(PLANTIO)
	await atender("viveiro_plantar")
	await trecho(ATALHO)
	await trecho(POMAR)
	await dormir()
	assert(s.day==14 and s.clima=="chuva" and s.Viveiro.estado(s)=="pronto")
	await sair()
	await trecho(RANCHO)
	await trecho(PASSAGEM)
	await cruzar(NORTE_OESTE,NORTE_LESTE,"norte_ida")
	await trecho(BAIXIO)
	s.facing="cima"
	assert(s.minute<718.0)
	s.avancar_minutos(718.0-s.minute)
	await quadros(1)
	var pe:Vector2=s.pos
	assert(not s.Mares.alta(s) and s.Mares.estado(s)=="inicio")
	await foto("baixa")
	await atender("mares_abrir")
	await quadros(8)
	assert(s.pos==pe and s.Mares.alta(s) and s.Mares.estado(s)=="pesca")
	await foto("alta")
	await pescar()
	if saida!="":
		await create_timer(1.5).timeout
	await trecho(MESA)
	await atender("mares_cozinhar")
	assert(s.inv.get("ovo",0)==0 and s.inv.get(especie,0)==0 and s.inv.get("caldo_peixe",0)==1)
	await quadros(9)
	var casa:bool=s.avatar=="feminino"
	if not casa:
		await trecho(MERCADO)
	var item:="semente_nabo" if casa else "adubo"
	var estoque:int=s.inv.get(item,0)
	await atender("mares_reservar" if casa else "mares_abastecer")
	assert(s.inv.get("caldo_peixe",0)==0 and s.inv[item]==estoque+(2 if casa else 1))
	assert(s.Mares.escolha(s)==("casa" if casa else "feira") and s.Mares.estado(s)=="espera")
	assert(s.Viveiro.estado(s)=="aberto")
	s.avancar_minutos(1200.0-s.minute)
	await cruzar(SUL_LESTE,SUL_OESTE,"sul_volta")
	assert(s.minute>=1200 and s.clima=="chuva")
	await trecho(ATALHO)
	await trecho(POMAR)
	await dormir()
	assert(s.day==15 and s.clima=="chuva" and s.Mares.estado(s)=="premio")
	await sair()
	await trecho(POMAR)
	await trecho(ATALHO)
	await cruzar(SUL_OESTE,SUL_LESTE,"sul_ida")
	await trecho(MERCADO)
	s.facing="cima"
	await reabrir("premio")
	await foto("antes")
	var premio:Dictionary=s.inv.duplicate()
	premio.racao+=3
	await atender("mares_premio")
	assert(s.inv==premio and s.Mares.ciclos(s)==1)
	await reabrir("fim")
	assert(not s.contexto().ok and s.alvo()==s.Mares.BANCA)
	acao()
	await quadros(3)
	assert(s.inv==premio and s.Mares.ciclos(s)==1 and s.Mares.estado(s)=="fim")
	await foto("depois")
	await cruzar(NORTE_LESTE,NORTE_OESTE,"norte_volta")
	await trecho(PASSAGEM)
	await trecho(RANCHO)
	await trecho(CASA)
	assert(cruzamentos==4 and s.inv==premio)
	if saida!="":
		var f:=FileAccess.open(saida.path_join(s.avatar+".md"),FileAccess.WRITE)
		assert(album.size()==16 and f!=null)
		f.store_string("# Feira das Marés · "+s.avatar+"\n\n"+"\n\n".join(album)+"\n")
		f.close()
	print("ROTA_MM47_OK ",s.avatar," ",s.Mares.escolha(s)," travessias=",cruzamentos)
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	quit()
