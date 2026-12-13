extends SceneTree
## godot --headless --path godot -s "$PWD/tools/insumos_mm50.gd"
## Toque real e malha de rotas. Os alvos são avaliados em posições dirigidas.
const F=preload("res://scripts/sim/farm_sim.gd")
const M=preload("res://scripts/ui/menu_jogo.gd")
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
	print("INSUMOS_MM50_OK fichas=",fichas," rotas=",rotas)
	quit()
