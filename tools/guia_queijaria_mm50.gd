extends SceneTree
## Botões reais e toque em posições dirigidas. Não testa caminhada física.
const F=preload("res://scripts/sim/farm_sim.gd")
const Q=F.Queijaria
const UI=preload("res://scripts/ui/menu_jogo.gd")
var s:=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
var fichas:=0
var toques:=0

func _init():
	call_deferred("rodar")

func ficha(alvo:Vector2i):
	var m:=UI.new()
	root.add_child(m)
	var antes:Dictionary=s.para_dict().duplicate(true)
	m.abrir(s,ThemeDB.fallback_font,{})
	m._ir("rotas")
	m.corpo.get_node("abrir_queijaria").pressed.emit()
	await process_frame
	await process_frame
	assert(m.aba=="queijaria" and m.corpo.has_node("queijaria_fase"))
	var ocupados:Array[Rect2]=[]
	for b in m.corpo.get_children():
		if not (b is Button or b is Label) or not b.visible:
			continue
		var r:Rect2=b.get_rect()
		assert(Rect2(Vector2.ZERO,m.corpo.size).encloses(r),str([b.text,r]))
		for a in ocupados:
			assert(not r.intersects(a),b.text)
		ocupados.append(r)
	m.corpo.get_node("queijaria_proxima").pressed.emit()
	assert(s.guia.marca==alvo+Vector2i.DOWN and s.guia.distancias.has(s.celula()))
	assert(s.para_dict()==antes)
	fichas+=1
	await process_frame

func tocar(m:Node,c:Vector2i,alto:=false):
	s.pos=F._centro(c+Vector2i.DOWN)
	s.facing="esq"
	m._process(0.04)
	m.world.camera.force_update_scroll()
	var p:Vector2=m.world.get_global_transform_with_canvas()*(Vector2(c*16)+Vector2(8,-4 if alto else 8))
	assert(root.get_visible_rect().has_point(p))
	for dedo in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.position=p
		e.pressed=dedo
		e.index=1
		root.push_input(e,true)
	toques+=1

func rodar():
	root.content_scale_size=Vector2i(585,270)
	root.size=Vector2i(1170,540)
	s.inv.merge({"queijo_fresco":2,"madeira":2,"pedra":1},true)
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.pos=F._centro(Q.PRENSA+Vector2i.DOWN)
	await ficha(Q.PRENSA)
	var m:=preload("res://scripts/main.gd").new()
	m.save_path="user://qa_queijaria_%d.json"%OS.get_process_id()
	assert(s.salvar(m.save_path))
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	await process_frame
	tocar(m,Q.PRENSA)
	tocar(m,Q.PRENSA)
	assert(Q.estado(s)=="livre" and s.inv.queijo_fresco==2)
	await ficha(Q.PRENSA)
	for i in 5:
		m._process(0.09)
	tocar(m,Q.PRENSA,true)
	assert(Q.estado(s)=="curando" and s.inv.queijo_fresco==1)
	await ficha(Q.PRENSA)
	s.dormir(false)
	s.dormir(false)
	await ficha(Q.PRENSA)
	tocar(m,Q.PRENSA)
	assert(Q.estado(s)=="cesta")
	s.pos=F._centro(Q.RANCHO+Vector2i.DOWN)
	await ficha(Q.RANCHO)
	s.pos=F._centro(Q.LOJA+Vector2i.DOWN)
	await ficha(Q.LOJA)
	var ouro:int=s.gold
	var valor:int=s.valor_item(Q.QUEIJO,1)+44
	tocar(m,Q.LOJA,true)
	tocar(m,Q.LOJA)
	assert(s.gold==ouro+valor and s.prog.stats[Q.TOTAL]==1)
	for player in m.find_children("*","AudioStreamPlayer",true,false):
		player.stop()
		player.stream=null
	DirAccess.remove_absolute(ProjectSettings.globalize_path(m.save_path))
	m.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	print("GUIA_QUEIJARIA_MM50_OK fichas=",fichas," toques=",toques)
	quit()
