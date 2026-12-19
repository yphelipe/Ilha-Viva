extends SceneTree
## M07 | Poses de inspeção, não prova de progressão. A partida legada
## começa com vara. Relógio, tempo e posição fixos em cada comparação.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Main = preload("res://scripts/main.gd")
const ESTACOES := ["primavera","verao","outono","inverno"]
const VARANDA := Vector2i(7,9)
const MARGEM := Vector2i(26,15)
const TELA := Vector2i(576,270)
var pasta := OS.get_environment("COSTA_OUT")
var s := Farm.new()
var m := Main.new()
var centros := {}
var provas := 0

func _init():
	call_deferred("rodar")

func tocar_a():
	m.touch._layout()
	for premido in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=0
		e.pressed=premido
		e.position=m.touch.rect_a.get_center()
		m.touch._input(e)

func gravar(nome:String):
	await RenderingServer.frame_post_draw
	var foto:=root.get_texture().get_image()
	assert(foto.get_size()==TELA)
	assert(foto.save_png(pasta.path_join(nome+".png"))==OK)
	provas+=1

func vista(lugar:Vector2i,dia:int,estado:String,hora:int=675,tempo:String="sol",ferramenta:String="mao"):
	var agua:=lugar==MARGEM
	var nome:=("lagoa_" if agua else "varanda_")+estado
	s.pos=Farm._centro(lugar)
	s.facing="dir" if agua else "cima"
	s.day=dia
	s.minute=hora
	s.clima=tempo
	s.clima_forcado=tempo
	s.tool_idx=Farm.Defs.TOOLS.find(ferramenta)
	m.world.redesenhar()
	# Deixar as copas e a vegetação baixa se afastarem com a chegada.
	for i in 8: m.world.atualizar(0.05)
	m._process(0.0)
	await process_frame
	m.world.camera.reset_smoothing()
	m.world.camera.force_update_scroll()
	m._process(0.0)
	await process_frame
	assert(s._pe_livre(s.pos) and s.celula()==lugar and s.loc=="fazenda")
	assert(s.minute==hora and s.day==dia and s.clima==tempo)
	assert(m.touch.visible and m.hud.visible and not m.pausado)
	var centro:Vector2=m.world.camera.get_screen_center_position()
	if not centros.has(lugar): centros[lugar]=centro
	assert(centro==centros[lugar] and m.world.camera.zoom==Vector2.ONE)
	var ctx:Dictionary=s.contexto()
	if agua:
		assert(m.world.margem_lagoa.taboa.modulate.a<0.3)
		assert(m.world.margem_lagoa.nenufar.visible==(s.estacao()!=3))
		assert(s.alvo()==Vector2i(27,15) and s.lay.bloqueada(s.alvo()))
		assert(not s._pe_livre(Farm._centro(s.alvo())))
		assert(m.hud.rotulo_ctx.is_visible_in_tree() and ctx.rotulo in m.hud.rotulo_ctx.text, str(ctx))
		if s.estacao()==3:
			assert(ctx.tipo=="gelo" and not ctx.ok and "gelo" in String(ctx.rotulo).to_lower())
			if ferramenta=="regador": assert("fonte" in ctx.rotulo)
			else: assert("Nascente" in ctx.rotulo and "pesque" in ctx.rotulo)
		else:
			assert(ctx.tipo=="pescar" and ctx.ok and ctx.habitat=="lagoa",str(ctx))
	else:
		assert(m.world.varanda.pontos.casa.luz.is_visible_in_tree()==(hora==1260))
	await gravar(nome)
	print("M07 ",nome," dia=",dia," minuto=",hora," tempo=",tempo," centro=",centro," HUD=",m.hud.rotulo_ctx.text if m.hud.rotulo_ctx.visible else "–")
	if agua and s.estacao()==3:
		var antes:=[s.energy,s.water,s.pescas]
		tocar_a()
		tocar_a()
		m._process(0.1)
		assert(m.pesca==null and [s.energy,s.water,s.pescas]==antes)
		assert(m.hud.confirmacao.visible and m.hud.confirmacao.text==ctx.rotulo)
		# Deixar a confirmação de A expirar antes de mudar de cenário.
		await create_timer(1.3).timeout
		assert(not m.hud.confirmacao.visible)

func rodar():
	seed(707)
	assert(not pasta.is_empty() and DirAccess.make_dir_recursive_absolute(pasta)==OK)
	root.size=TELA
	s.avatar=OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["masculino","feminino"])
	s.day=11
	s.minute=675
	s.water=1
	s.pos=Farm._centro(Vector2i(9,14))
	s.facing="cima"
	s.tool_idx=Farm.Defs.TOOLS.find("enxada")
	assert(s.contexto().tipo=="lavrar" and s.usar().ok)
	m.save_path="user://m07_vista_%d.json"%OS.get_process_id()
	assert(not FileAccess.file_exists(m.save_path) and s.salvar(m.save_path))
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	await create_timer(0.65).timeout
	for i in 4:
		var dia:=11+28*i
		assert(s.estacao(dia)==i)
		await vista(VARANDA,dia,ESTACOES[i])
		await vista(MARGEM,dia,ESTACOES[i])
	await vista(MARGEM,95,"regador",675,"sol","regador")
	for local in [VARANDA,MARGEM]:
		await vista(local,11,"chuva",675,"chuva")
		await vista(local,11,"noite",1260)
	await vista(MARGEM,11,"chuva_noite",1260,"chuva")
	var pescas:int=s.pescas
	tocar_a()
	assert(m.pesca!=null and s.pescas==pescas+1)
	m.pesca.set_process(false)
	m.pesca._process(0.2)
	await process_frame
	assert(not m.hud.confirmacao.visible)
	await gravar("boia_chuva_noite")
	assert(provas==15)
	print("VISTAS_M07_OK ",s.avatar)
	m.queue_free()
	await process_frame
	quit()
