extends "passeio_ponta_mm58.gd"
## Filme no motor. Teo usa a própria agenda. Nenhuma posição atribuída.
var filmar:=OS.has_environment("FILMAR60")
var quadros_gravados:=0
var anterior:=Vector2.ZERO
var cruzou:=false
var vistos:={}

func observar():
	passo()
	var q=m.world.quintais
	assert(q.VAOS.size()==5)
	conferir_divisas()
	if s.vizinhos.presente("teo"):
		var p:Vector2=s.vizinhos.estado.teo.pos
		if anterior!=Vector2.ZERO:
			assert(anterior.distance_to(p)<8.0)
		anterior=p
		assert(s.vizinhos._livre_exterior(p,[]))
		var c:Vector2i=s.vizinhos.celula("teo")
		if c.y<=14 and not vistos.has(c):
			vistos[c]=true
			print("TEO ",c," ",largura_livre("teo")," ",s.hora_texto())
		if q.VAOS.teo.has_point(c):
			assert(largura_livre("teo")==48)
			cruzou=true
	for id in q.VAOS:
		if q.VAOS[id].has_point(s.celula()):
			assert(largura_livre(id)==q.VAOS[id].size.x*16)
	if filmar:
		await gravar("passo%04d"%quadros_gravados)
		quadros_gravados+=1

func caminhar(c:Vector2i):
	m.trajeto.planejar(s,c)
	for i in 150:
		if m.trajeto.pontos.is_empty(): break
		await observar()
	await observar()
	print("PASSOU ",s.celula()," ",s.hora_texto())
	assert(s.celula()==c,str(c))

func rodar():
	s.avatar="masculino" if OS.get_environment("ROTA_AVATAR")=="masculino" else "feminino"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	arquivo="user://travessia60.json"
	assert(s.salvar(arquivo))
	m.save_path=arquivo
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	await quadros(8)
	await trecho(Vector2i(60,19))
	await trecho(Vector2i(57,15))
	for i in 820:
		if s.minute>=748: break
		passo()
	print("RUA ",s.celula()," ",s.hora_texto()," ",s.vizinhos.celula("teo"))
	for i in 80: await observar()
	await caminhar(Vector2i(58,12))
	await caminhar(Vector2i(59,12))
	await caminhar(Vector2i(63,12))
	await caminhar(Vector2i(59,12))
	await caminhar(Vector2i(58,12))
	await caminhar(Vector2i(58,17))
	await caminhar(Vector2i(62,19))
	await caminhar(Vector2i(65,18))
	await caminhar(Vector2i(67,19))
	await caminhar(Vector2i(69,19))
	await caminhar(Vector2i(72,18))
	await caminhar(Vector2i(72,20))
	await caminhar(Vector2i(65,19))
	await caminhar(Vector2i(60,19))
	conferir_save()
	print("FIM_PORTOES ",cruzou," ",quadros_gravados)
	assert(cruzou)
	print("PORTOES_OK")
	for voz in m.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await create_timer(0.35).timeout
	m.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	quit()
