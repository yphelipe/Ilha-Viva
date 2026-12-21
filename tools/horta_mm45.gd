extends "res://scripts/tests/enxada_solo_tests.gd"
## Mesmo toque nos três lotes. No renderer real também verificar a emenda
## horizontal da rega, além da diagonal verificada em enxada_solo_tests.
const SLOT := "user://qa_mm45_horta.json"
var concluidas:=0
var emenda_ok:=false

func rodar() -> void:
	if DisplayServer.get_name()!="headless":
		await emenda()
		checar(emenda_ok,"renderização da emenda")
	var inicial:=F.new()
	inicial.day=11
	inicial.minute=675
	inicial.clima="sol"
	assert(inicial.salvar(SLOT))
	m=Main.new()
	m.save_path=SLOT
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	for nivel in 3:
		await parcela(nivel)
		checar(concluidas==nivel+1,"lote "+str(nivel))
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
	if falhas==0:
		print("HORTA_MM45_OK")
	quit(int(falhas!=0))

func cancelar(p:Vector2) -> void:
	var s:Object=m.sim
	var antes:Dictionary=s.soil.duplicate(true)
	var estoque:Dictionary=s.inv.duplicate(true)
	var energia:int=s.energy
	var agua:int=s.water
	dedo(p,true)
	dedo(p,false,true)
	tocar(p+Vector2(0,16))
	assert(not m.world.acao_ativa() and s.soil==antes and s.energy==energia)
	assert(s.inv==estoque and s.water==agua)

func parcela(nivel:int) -> void:
	var s:Object=m.sim
	s.prog.melhorias["roca"]=nivel
	assert(s.lay.aplicar_expansoes(nivel)==nivel*10)
	var c:=C if nivel==0 else Vector2i(24,17-2*nivel)
	var vizinho:=c+Vector2i.LEFT
	assert(s.lay.terreno(c)=="f" and s.lay.terreno(vizinho)=="f")
	s.soil[vizinho]={"lavrado":true,"molhado":true,"cultura":"nabo","idade":4}
	var anterior:Dictionary=s.soil.duplicate(true)
	s.tool_idx=0
	posicionar(c+Vector2i.UP)
	m.world.redesenhar()
	await process_frame
	await process_frame
	m.world.atualizar(0.2)
	m.world.camera.force_update_scroll()
	assert(s._pe_livre(s.pos) and s.alvo_agricola(c))
	assert(not s.alvo_agricola(c+Vector2i.DOWN) and not s.alvo_agricola(vizinho))
	var p:=ponto(c)
	var base:Texture2D=m.world._grama_tex
	var madura:Sprite2D=m.world.cultivos_nodes[vizinho].get_child(0)
	assert(madura.texture==m.world.Art.tex(D.arte_estagio("nabo",3)))
	cancelar(p)
	tocar(p)
	tocar(p)
	assert(not s.soil.has(c))
	passar()
	assert(s.soil[c].lavrado and not s.soil[c].molhado and s.log.count("lavrar")==nivel+1)
	s.tool_idx=2
	var sementes:int=s.inv.semente_nabo
	tocar(p)
	passar()
	assert(s.inv.semente_nabo==sementes-1 and s.soil[c].cultura=="nabo")
	await process_frame
	await process_frame
	var spr:Sprite2D=m.world.cultivos_nodes[c].get_child(0)
	assert(spr.texture==m.world.Art.tex(D.arte_estagio("nabo",0)))
	s.tool_idx=1
	s.water=0
	tocar(p)
	assert(not m.world.acao_ativa() and not s.soil[c].molhado)
	s.water=1
	cancelar(p)
	tocar(p)
	tocar(p)
	assert(s.water==1)
	passar()
	tocar(p)
	assert(s.water==0 and s.soil[c].molhado and s.log.count("regar")==nivel+1)
	assert(m.world._grama_tex==base and m.world.cultivos_nodes[vizinho].get_child(0)==madura)
	var resto:Dictionary=s.soil.duplicate(true)
	resto.erase(c)
	assert(resto==anterior)
	var copia:=F.new()
	assert(copia.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))=="")
	assert(copia.para_dict().solo==s.para_dict().solo and copia.water==0)
	copia.dormir(false)
	assert(copia.soil[c].idade==1)
	s.soil[c].idade=copia.soil[c].idade
	m.world.redesenhar()
	await process_frame
	await process_frame
	assert(spr.texture==m.world.Art.tex(D.arte_estagio("nabo",1)))
	concluidas+=1
	print("HORTA_LOTE_OK ",60+10*nivel)

func emenda() -> void:
	var quadro:=SubViewport.new()
	quadro.size=Vector2i(64,64)
	quadro.world_2d=World2D.new()
	quadro.transparent_bg=true
	quadro.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(quadro)
	var solo:=Solo.new()
	quadro.add_child(solo)
	var seco:=Vector2i(2,1)
	var vizinha:=Rect2i(16,16,16,16)
	var terra:={Vector2i(1,1):true,seco:false,Vector2i(1,2):true,Vector2i(2,2):true}
	solo.sincronizar(terra)
	await process_frame
	await RenderingServer.frame_post_draw
	var antes:=quadro.get_texture().get_image()
	terra[seco]=true
	solo.sincronizar(terra)
	for dt in [0.06,0.2]:
		solo.atualizar(dt)
		await process_frame
		await RenderingServer.frame_post_draw
		var atual:=quadro.get_texture().get_image()
		assert(atual.get_region(vizinha).get_data()==antes.get_region(vizinha).get_data())
		var alvo:=Rect2i(32,16,16,16)
		assert(atual.get_region(alvo).get_data()!=antes.get_region(alvo).get_data())
	quadro.queue_free()
	emenda_ok=true
	print("EMENDA_MM45_OK")
