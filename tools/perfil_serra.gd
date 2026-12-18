extends "carreira_m10.gd"
## Perfil de revisão em Godot 4.6.3. Mesmo código de analógico, três circuitos após aquecer.
const VOLTA := [Vector2i(99,11),Vector2i(102,10),Vector2i(102,7),Vector2i(103,5),
	Vector2i(107,4),Vector2i(107,5),Vector2i(112,5),Vector2i(116,5),
	Vector2i(112,5),Vector2i(107,5),Vector2i(107,10),Vector2i(104,11),Vector2i(99,11)]
var registro: FileAccess
var n:=0
var antes:=0
var trecho:=0
func medir_inicio() -> void: antes = Time.get_ticks_usec()
func pulso():
	var t := Time.get_ticks_usec()
	marcha()
	var cpu := Time.get_ticks_usec()
	await RenderingServer.frame_post_draw
	var fim := Time.get_ticks_usec()
	assert(not m.pausado and t<=cpu and cpu<=antes and antes<=fim)
	var pe:Vector2=m.world.get_global_transform_with_canvas()*s.pos
	assert(pe.x>=30 and pe.x<=555 and pe.y>=35 and pe.y<=220,str([pe,s.pos]))
	if n>0:
		registro.store_csv_line(PackedStringArray([n,trecho,s.pos.x,s.pos.y,pe.x,pe.y,cpu-t,antes-cpu,fim-antes,fim-t,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)]))
func rodar() -> void:
	seed(1812)
	assert(DisplayServer.get_name()!="headless")
	assert(root.size==Vector2i(585,270))
	registro = FileAccess.open(OS.get_environment("SERRA_OUT"),FileAccess.WRITE)
	registro.store_line("serie,trecho,x,y,tela_x,tela_y,cpu,pre_r,render,total,draws")
	s = Farm.nova_carreira_configurada(Farm.Perfis.criar(modo,"classico",true))
	s.avatar = avatar
	s.loc = "fazenda"
	s.pos = Farm._centro(Vector2i(99,11))
	s.facing = "dir"
	s.tool_idx = Farm.Defs.TOOLS.find("mao")
	s.day = 11
	s.minute = 610
	s.clima = "sol"
	s.clima_forcado = "sol"
	assert(s._pe_livre(s.pos) and not FileAccess.file_exists(slot) and s.salvar(slot))
	await iniciar()
	assert(m._escolher_titulo(true))
	s = m.sim
	RenderingServer.frame_pre_draw.connect(medir_inicio)
	for i in 60:
		m._process(PASSO)
		await RenderingServer.frame_post_draw
	for i in 4:
		n=i
		for j in VOLTA.size():
			trecho=j
			await ate(VOLTA[j])
		assert(s.celula()==VOLTA[0] and s._pe_livre(s.pos))
		print("VOLTA_OK ",i," passos=",passos," hora=",s.hora_texto())
	registro.close()
	await preload("encerrar_m08.gd").liberar(m)
	print("SERRA_QUADRO_OK")
	quit()
