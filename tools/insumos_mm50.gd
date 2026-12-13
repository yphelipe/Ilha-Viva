extends SceneTree
## godot --headless --path godot -s "$PWD/tools/insumos_mm50.gd"
## Toque real e malha de rotas. Os alvos são avaliados em posições dirigidas.
const F=preload("res://scripts/sim/farm_sim.gd")
const M=preload("res://scripts/ui/menu_jogo.gd")
const Q=preload("res://scripts/sim/queijaria.gd")
const S=F.Secador
var s:Object
var m:CanvasLayer
var fichas:=0
var rotas:=0

func _init():
	call_deferred("rodar")

func toque(id:String):
	var b:Button=m.corpo.get_node(id)
	assert(b.is_visible_in_tree() and not b.disabled,id)
	for pressionado in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.position=b.get_global_transform_with_canvas()*(b.size*0.5)
		e.pressed=pressionado
		root.push_input(e,true)
	await process_frame
	await process_frame

func caber():
	var caixas:Array[Rect2]=[]
	for item in m.corpo.get_children():
		var r:Rect2=item.get_rect()
		assert(Rect2(Vector2.ZERO,m.corpo.size).encloses(r),str([item.name,r]))
		for a in caixas:
			assert(not r.intersects(a),str([item.name,r,a]))
		caixas.append(r)
	assert(m.status.size.x<=m.corpo.size.x)
	fichas+=1

func abrir(aba:String):
	m=M.new()
	root.add_child(m)
	m.abrir(s,ThemeDB.fallback_font,{})
	m._ir(aba)
	await process_frame
	await process_frame
	caber()
	var antes:Dictionary=s.para_dict().duplicate(true)
	await toque(aba+"_insumos")
	assert(m.corpo.has_node("origem_insumos"))
	caber()
	assert(s.para_dict()==antes)

func ir(id:String,tipo:String):
	var antes:Dictionary=s.para_dict().duplicate(true)
	await toque("buscar_"+id)
	assert(s.para_dict()==antes)
	assert(s.guia.distancias.has(s.celula()) and s.guia.indicar(s)!="")
	if tipo in ["mercearia","oficina"]:
		assert(s.guia.destino==tipo)
	else:
		var original:Vector2=s.pos
		var anterior:String=s.facing
		s.pos=F._centro(s.guia.marca)
		s.facing="cima"
		assert(s.guia.indicar(s)=="Chegou · Mão para cima")
		assert(s.contexto().tipo==tipo,str([id,s.guia.marca,s.contexto()]))
		s.pos=original
		s.facing=anterior
	rotas+=1

## Toques guiados em posições dirigidas. A tela só marca o caminho.
## Executar a ação no destino continua sendo uma decisão separada.
func conferir_atalho(botao:String,alvo:Vector2i,tipo:String,usar:=false):
	var antes:Dictionary=s.para_dict().duplicate(true)
	var pos:Vector2=s.pos
	var rumo:String=s.facing
	await toque(botao)
	assert(s.para_dict()==antes and s.pos==pos and s.facing==rumo)
	var cais:=alvo in [S.ESQ,S.DIR]
	var pe:=alvo+(Vector2i.UP if cais else Vector2i.DOWN)
	assert(s.guia.distancias.has(s.celula()) and s.guia.distancias.get(pe,-1)==0,botao)
	s.pos=F._centro(pe)
	s.facing="baixo" if cais else "cima"
	assert(s.guia.indicar(s)=="Chegou · Mão para "+s.facing)
	assert(s.contexto().tipo==tipo and s.contexto().ok,str([botao,s.contexto()]))
	if usar:
		assert(s.usar().ok,botao)
	s.pos=pos
	s.facing=rumo
	rotas+=1

func atalhos():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.tool_idx=F.Defs.TOOLS.find("mao")
	await abrir("secador")
	assert(not m.corpo.has_node("insumos_base"))
	m.queue_free()
	s.inv.merge({"madeira":6,"pedra":3,"laranja":1},true)
	await abrir("secador")
	await conferir_atalho("insumos_base",S.ESQ,"secador_base",true)
	await abrir("secador")
	await conferir_atalho("insumos_cobertura",S.DIR,"secador_cobrir",true)
	# Mesmo fora da safra, uma laranja na mochila permite secar.
	await abrir("secador")
	assert(m.corpo.get_node("buscar_laranja").disabled and not m.corpo.has_node("insumos_milho"))
	await toque("insumos_voltar")
	assert(m.corpo.get_node("pista_secador").text.contains("direita"))
	await conferir_atalho("guia_secador_direita",S.DIR,"secador_laranja")
	s.inv.milho=1
	await abrir("secador")
	assert(m.corpo.has_node("insumos_milho"))
	await conferir_atalho("insumos_laranja",S.DIR,"secador_laranja",true)
	await abrir("secador")
	assert(m.corpo.has_node("insumos_aviso") and not m.corpo.has_node("insumos_milho"))
	m.queue_free()
	s.dormir(false)
	s.inv.adubo=F.EstoqueTx.MAX_PILHA
	await abrir("secador")
	assert(not m.corpo.has_node("insumos_retirar") and m.corpo.get_node("insumos_aviso").text.contains("espaço"))
	m.queue_free()
	s.inv.erase("adubo")
	await abrir("secador")
	await conferir_atalho("insumos_retirar",S.DIR,"secador_recolher",true)
	assert(s.inv.adubo==2)
	await abrir("secador")
	assert(not m.corpo.has_node("insumos_laranja"))
	await conferir_atalho("insumos_milho",S.ESQ,"secador_milho",true)
	s.dormir(false)
	await abrir("secador")
	await conferir_atalho("insumos_retirar",S.ESQ,"secador_recolher",true)
	assert(s.inv.racao==18 and S.ciclos(s)==2)
	s.minute=600
	for aba in ["queijaria","secador"]:
		await abrir(aba)
		assert(m.status.text.contains("Sete dias") and not m.corpo.has_node("insumos_prensa"))
		await conferir_atalho("insumos_troca",Vector2i(60,18),"quadro")
	var pos:Vector2=s.pos
	s.pos=F._centro(Vector2i(60,19))
	s.facing="cima"
	s.inv.nabo=F.SemanaVila.NABOS
	assert(F.SemanaVila.trocar(s,1))
	s.pos=pos
	assert(s.inv[Q.QUEIJO]==1 and s.inv.milho==2)
	for aba in ["queijaria","secador"]:
		await abrir(aba)
		assert(not m.corpo.has_node("insumos_troca"))
		m.queue_free()
	await abrir("queijaria")
	await conferir_atalho("insumos_prensa",Q.PRENSA,"queijaria_instalar",true)
	await abrir("queijaria")
	await conferir_atalho("insumos_prensa",Q.PRENSA,"queijaria_prensar",true)
	for i in Q.NOITES:
		await abrir("queijaria")
		assert(m.corpo.has_node("insumos_aviso") and not m.corpo.has_node("insumos_retirar"))
		m.queue_free()
		s.dormir(false)
	await abrir("queijaria")
	await conferir_atalho("insumos_retirar",Q.PRENSA,"queijaria_retirar",true)
	await abrir("queijaria")
	await conferir_atalho("insumos_loja",Q.LOJA,"queijaria_vender")
	await abrir("queijaria")
	await conferir_atalho("insumos_rancho",Q.RANCHO,"queijaria_rancho",true)
	assert(Q.estado(s)=="livre" and s.prog.stats[Q.TOTAL]==1)
	s.inv.erase("milho")
	for aba in ["queijaria","secador"]:
		await abrir(aba)
		assert(not m.corpo.has_node("insumos_troca") and m.corpo.has_node("insumos_aviso"))
		m.queue_free()
		await process_frame

func rodar():
	for largura in [480,585]:
		root.content_scale_size=Vector2i(largura,270)
		root.size=root.content_scale_size*2
		s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
		s.tool_idx=F.Defs.TOOLS.find("mao")
		await abrir("secador")
		assert(m.corpo.get_node("buscar_laranja").disabled)
		await toque("insumos_voltar")
		assert(m.corpo.has_node("guia_secador"))
		await toque("secador_insumos")
		await ir("milho","mercearia")
		await abrir("queijaria")
		await ir("leite","oficina")
		await abrir("queijaria")
		await ir("queijo","obra")
		s.vagas_galinheiro=6
		await abrir("queijaria")
		await ir("leite","obra")
		for id in ["madeira","pedra"]:
			await abrir("secador")
			await ir(id,"coletar_recurso")
			var alvo:Vector2i=s.guia.marca+Vector2i.UP
			var obj:String=s.lay.objeto_em(alvo)
			assert(s.lay.recurso_de(obj).item==id)
			s.recursos_colhidos[obj]=s.day
			await abrir("secador")
			await ir(id,"coletar_recurso")
			assert(alvo!=s.guia.marca+Vector2i.UP)
		s.day=30
		await abrir("secador")
		await ir("laranja","colher_fruta")
		var fruta:Vector2i=s.guia.marca+Vector2i.UP
		s.flores_colhidas[s.lay.fruta_em(fruta)]=s.day
		await abrir("secador")
		await ir("laranja","colher_fruta")
		assert(s.guia.marca+Vector2i.UP!=fruta)
		s.obras.reforma_cabana={"estado":"pronta","lote":"","pedido":3,"pronta":6}
		s.beneficio=[{"r":"queijo_fresco","qtd":1,"pronto":s.day}]
		await abrir("queijaria")
		assert(m.corpo.get_node("dica_queijo").text.contains("está pronto"))
		await ir("queijo","ben_recolher")
		s.day=55
		await abrir("secador")
		assert(m.corpo.get_node("dica_milho").text.contains("risco"))
		await toque("buscar_milho")
		assert(m.aba=="safra")
		m.queue_free()
		await process_frame
		await atalhos()
	print("INSUMOS_MM50_OK fichas=",fichas," rotas=",rotas)
	quit()
