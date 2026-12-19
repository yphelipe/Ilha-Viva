extends "carreira_m10.gd"
## Ensaio comparável com o save de carreira ao balcão. Somente cópias em
## user://. M10_ESTRADA=1 compra pela placa à noite, quando a loja fecha.
## M10_OUT grava PNGs em 585×270 (1:1), com HUD e câmera do jogo.
const Obras = preload("res://scripts/sim/obras_prop.gd")
const T := Farm.Defs.TILE
var textura: Texture2D
var base := false
var periodo := "dia"
var cruzamentos := 0
var folhas := 0

func vista(nome: String):
	assert(m.hud.visible and m.world.camera.zoom == Vector2.ONE)
	assert(root.get_visible_rect().size == Vector2(585,270))
	await registrar(avatar + "_" + nome + "_" + periodo)
	print("CELEIRO_VISTA ",avatar," ",nome," ",periodo," pe=",s.celula()," hora=",s.hora_texto()," clima=",s.clima," camera=",m.world.camera.get_screen_center_position())

func documentar(id: String):
	if id in ["previa_zebu","recibo_zebu"]:
		var ficha := m.find_child("abrigo_animal",true,false)
		assert(ficha and ficha.is_visible_in_tree() and ficha._casa == textura)
		assert(ficha._casa.get_width() <= ficha.size.x and ficha._casa.get_height() <= 88)
		# A mesma fase de repouso nas capturas independentemente da GPU.
		ficha.set_process(false)
		ficha._tempo = 0.0
		if not base: ficha._marcha.reiniciar()
		ficha._process(0.0)
		assert(ficha._pe.position==Vector2(56,102))
		# Capturar após a transição de entrada do catálogo, sem escurecer a loja.
		if not saida.is_empty(): await create_timer(0.25).timeout
		await vista(id)

func conferir_recibo():
	if periodo=="dia":
		super.conferir_recibo()
		return
	var gravado:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(slot))
	assert(gravado.loc=="fazenda" and gravado.dia==s.day and gravado.ouro==s.gold)
	assert(gravado.entregas.size()==s.entregas.size())
	for id in s.entregas:
		assert(gravado.entregas[id]==s.entregas[id])

func checar_folhas(sp: Sprite2D, p: Dictionary):
	# Medidas no PNG 144×88, incluindo margens transparentes.
	var vao := Rect2(sp.global_position + Vector2(57,52),Vector2(47,35))
	assert(absf(vao.get_center().x - p.ancora_externa.x) <= 0.5)
	assert(absf(vao.end.y - p.portas[0].y*T) <= 1.0)
	var luz: Dictionary = m.world.varanda.pontos.celeiro
	assert(luz.janela.get_parent()==sp)
	for erro in [Vector2(29,64),Vector2(80,28),Vector2(115,75)]:
		var mundo: Vector2 = sp.global_position+erro
		var c := Vector2i((mundo/T).floor())
		assert(m.world.porta_celeiro_sob_toque(mundo,c)==c)
	for i in p.portas.size():
		var centro: Vector2 = vao.get_center() + Vector2(-12 if i==0 else 12,0)
		assert(m.world.porta_celeiro_sob_toque(centro,Vector2i.ZERO)==p.portas[i])
		m.world.camera.force_update_scroll()
		tocar(m.world.get_global_transform_with_canvas()*centro)
		await passar(24)
		assert(s.loc=="celeiro" and s.celula()==p.entrada and s._pe_livre(s.pos))
		await andar(p.saidas[i%p.saidas.size()],"fazenda",p.retorno)
		folhas += 1

func checar_lote(lote: String):
	var p: Dictionary = s.lay.portal_sala("celeiro")
	assert(not p.is_empty() and p.obj=="celeiro_"+lote and p.portas.size()==2)
	var sp: Sprite2D = m.world.objetos_nodes[p.obj].get_child(-1)
	assert(sp.is_visible_in_tree() and sp.texture == textura and sp.scale==Vector2.ONE)
	var base_y: int = p.portas[0].y * T
	assert(sp.global_position.y+textura.get_height()==base_y)
	assert(s.rebanho.pontos_abrigo.size()==2)
	for baia in s.rebanho.pontos_abrigo:
		assert(baia not in p.portas and not s.lay.bloqueada(baia))
	for porta in p.portas:
		assert(s.lay.gatilho(porta).tipo=="sala:celeiro")
		assert(s.lay.bloqueada(porta+Vector2i.UP) and not s.lay.bloqueada(porta))
		assert(not s.lay.bloqueada(porta+Vector2i.DOWN))
	print("CELEIRO_LOTE ",lote," textura=",sp.texture.resource_path," origem=",sp.global_position," eixo=",p.ancora_externa.x," portas=",p.portas," baias=",s.rebanho.pontos_abrigo)
	for i in p.portas.size():
		var c: Vector2i = p.portas[i]
		await ate(c+Vector2i.DOWN)
		await andar(c, "celeiro", p.entrada)
		await andar(p.saidas[i%p.saidas.size()],"fazenda",p.retorno)
		cruzamentos += 1
	if not base: await checar_folhas(sp,p)

func rodar():
	assert(avatar in ["feminino","masculino"])
	seed(10)
	slot = "user://celeiro_m10_%d.json" % OS.get_process_id()
	var arquivo := OS.get_environment("M10_RETORNO")
	var hash_antes := FileAccess.get_sha256(arquivo)
	assert(not hash_antes.is_empty())
	await retomar(arquivo)
	var saldo := s.gold - 1100
	assert(saldo>=0 and s.entregas.is_empty())
	var previa: Dictionary = Obras.projeto("celeiro").previa
	textura=load("res://art/"+String(previa.arte)+".png")
	base = OS.get_environment("M10_BASE")=="1"
	assert(textura and (base or previa.arte=="sprites/celeiro_m10"))
	assert(s.contexto().tipo=="catalogo" and s.lay.sala_aberta(s.loc,s.minute))
	if OS.get_environment("M10_ESTRADA")=="1":
		# A mercearia está fechada às 21h. Usar a placa real do catálogo.
		var pe: Vector2i=s.lay.portal_sala("mercearia").entrada
		await andar(pe,"mercearia",pe)
		await andar(pe+Vector2i.DOWN,"fazenda",LUCIA)
		await ate(Vector2i(38,19))
		periodo = "noite"
		s.minute = 21*60
		await frente()
		assert(not s.lay.sala_aberta("mercearia",s.minute) and s.contexto().tipo=="catalogo")
		assert(m._salvar_sessao())
	tocar(m.touch.rect_a.get_center())
	await process_frame
	await encomendar("zebu",1100,"Celeiro")
	if periodo=="dia":
		await rua("mercearia",LUCIA)
		for lote in ["sul_a","sul_b","sul_c"]:
			# Os outros dois terrenos só alteram a cópia de ensaio.
			s.obras.celeiro.lote=lote
			s._sincroniza_gado()
			await passar(4)
			await checar_lote(lote)
		assert(cruzamentos==6 and (base or folhas==6))
		s.obras.celeiro.lote="sul_a"
		s._sincroniza_gado()
		await passar(4)
		await ate(Vector2i(8,34))
		await frente()
		for momento in [720,1080,1270]:
			periodo={720:"dia",1080:"tarde",1270:"noite"}[momento]
			s.minute=momento
			await passar(3)
			if not base:
				var vidro: Sprite2D = m.world.varanda.pontos.celeiro.janela
				assert(vidro.is_visible_in_tree()==(momento>720))
			await vista("fachada")
	else:
		await escolher("fechar")
	assert(FileAccess.get_sha256(arquivo)==hash_antes)
	assert(s.gold==saldo and s.entregas=={"zebu":1})
	await preload("encerrar_m08.gd").liberar(m)
	print("CELEIRO_M10_OK ",avatar," idas_e_voltas=",cruzamentos," folhas=",folhas," saldo=",s.gold)
	quit()
