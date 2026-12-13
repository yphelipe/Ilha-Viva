extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const M = preload("res://scripts/sim/pastagem.gd")
const C = preload("res://scripts/sim/circuitos.gd")
const B = preload("res://scripts/sim/chicken_flock.gd")
const Main = preload("res://scripts/main.gd")
const SLOT := "user://mm37_rota.json"
var falhas := 0
var m := Main.new()
var s: RefCounted
var pasta := OS.get_environment("ROTA_OUT")

func _init() -> void:
	call_deferred("rodar")

func testar(ok: bool, caso: String) -> void:
	if not ok:
		falhas += 1
		push_error(caso)

func legado() -> void:
	var antigo := F.new()
	antigo.pos = F._centro(Vector2i(7,11))
	antigo.facing = "baixo"
	for slot in [0,2,1]:
		antigo.tool_idx = slot
		testar(antigo.usar().ok,"preparo para migração")
	for c in [Vector2i(27,3),Vector2i(30,4),Vector2i(34,4),Vector2i(32,9),Vector2i(7,11)]:
		antigo.pos = F._centro(c)
		var dados: Dictionary = antigo.para_dict()
		var novo := F.new()
		testar(novo.de_dict(JSON.parse_string(JSON.stringify(dados)))=="" and novo._pe_livre(novo.pos),"posição da MM36 "+str(c))
		testar(novo.pos.distance_to(antigo.pos)<=23 and (c.x!=7 or antigo.pos==novo.pos),"só mover quando necessário")
		testar(novo.para_dict().solo==dados.solo and novo.energy==antigo.energy and novo.inv==antigo.inv,"solo e inventário")
	var n := 0
	var frutos := 0
	antigo.day = 68
	antigo.tool_idx = 3
	var quintal := 0
	for linha in antigo.lay.rows:
		n += linha.count("f")
	for o in antigo.lay.objects:
		if o.tipo == "pomar" and antigo.fruta_disponivel(o.id):
			var c := Vector2i(o.x,o.y)
			for dir in F.Defs.DIRS:
				antigo.pos = F._centro(c-F.Defs.DIRS[dir])
				antigo.facing = dir
				if antigo._pe_livre(antigo.pos) and antigo.contexto().tipo=="colher_fruta" and antigo.usar().ok:
					frutos += 1
					quintal += int(o.id.begins_with("pomar"))
					testar(not antigo.fruta_disponivel(o.id),"aguardar rebrota")
					break
	testar(n==60 and frutos==12 and quintal==6,"60 canteiros e seis laranjeiras em cada pomar")
	print("MM37_LEGADO ",n," ",frutos)

func lotacao() -> void:
	var b := B.new(s.lay)
	testar(b.sync(8),"lotação máxima")
	for hora in [720,1200,730,1190]:
		for i in 600:
			b.tick(0.05,hora,"sol")
			for a in b.birds:
				if not a.abrigada:
					testar(b.separado(a.pos,a.id),"sem sobrepor patas")
		for a in b.birds:
			testar(a.abrigada==(hora>=1140),"fila da portinhola com oito aves")

func aves() -> void:
	var a := F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
	a.gold = 10000
	a.xp.agricultura = 80
	testar(a.comprar("galinha").ok and a.comprar("ampliacao").ok and a.comprar("mel_irrigacao").ok,"encomendas")
	a.dormir(false)
	a.minute = 1200
	a.clima = "sol"
	for i in 100:
		a.tick_mundo(0.05)
	var b: Dictionary = a.bando.birds[0]
	var portinhola := B.centro(Vector2i(21,8))
	testar(b.abrigada and b.pos==portinhola and a._ocupadas_aves().is_empty(),"recolhida não bloqueia")
	for id in C.ROTAS[0]:
		a.prog.stats[C.CHAVE+id] = a.day
	testar(M.alternar(a) and a.bando.touceiras.size()==8,"escolha de Vola depois da compra")
	var estoque: Dictionary = a.inv.duplicate(true)
	a.minute = 600
	a.pos = portinhola
	a.tick_mundo(0.05)
	testar(b.abrigada,"aguarda pessoa na porta")
	a.pos = F._centro(Vector2i(18,8))
	var distancia := 0.0
	for i in 300:
		var antes: Vector2 = b.pos
		a.tick_mundo(0.05)
		var d := antes.distance_to(b.pos)
		distancia += d
		testar(d<1.01 and a.bando.pe_livre(b.pos),"passos válidos")
		if a.alimentadas==1:
			break
	testar(distancia>10 and a.alimentadas==1 and a.inv==estoque and a.recursos_colhidos.size()==1,"pasto local e finito")
	a.clima = "chuva"
	for i in 240:
		var anterior: Vector2 = b.pos
		a.tick_mundo(0.05)
		testar(anterior.distance_to(b.pos)<0.67,"volta sem salto")
	testar(b.abrigada and b.pos==portinhola and a.recursos_colhidos.size()==1,"mesmo acesso na chuva")
	a.pos = F._centro(Vector2i(20,8))
	a.facing = "cima"
	a.alimentadas = 0
	a.ovos_prontos = 1
	a.inv.racao = 0
	testar(a.contexto().tipo=="alimentar" and not a.usar().ok,"sem ração")
	a.inv.racao = 1
	testar(a.usar().ok and a.inv.racao==0 and a.alimentadas==1 and a.ovos_prontos==1,"cocho lateral não recolhe ovos")
	testar(not a.usar().ok,"sem débito duplo")
	a.pos = F._centro(Vector2i(14,14))
	a.clima = "sol"
	testar(a.salvar(SLOT),"save das obras")
	testar(s.carregar(SLOT)=="" and s.estado_reservatorio()=="vazio" and s.vagas_galinheiro==6,"obras e vazio")
	m.world.redesenhar()
	m._process(0.05)
	testar(m.world._servico.apoio.visible and m.world._servico.fardo.visible and m.world._res_no.visible,"obra visível")
	await foto("reforma")
	s.pos = F._centro(Vector2i(27,14))
	s.facing = "dir"
	testar(s.abastecer_irrigacao().ok,"reposição")
	s.pos = F._centro(Vector2i(14,14))
	testar(s.salvar(SLOT) and s.carregar(SLOT)=="" and s.estado_reservatorio()=="cheio","cheio no save")
	m._process(0.05)
	await foto("abastecido")
	print("MM37_AVE distância=",distancia," água=",s.irrigacao.agua)

func foto(nome: String) -> void:
	if pasta.is_empty() or DisplayServer.get_name()=="headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	testar(root.get_texture().get_image().save_png(pasta.path_join(nome+".png"))==OK,nome)

func tocar(c: Vector2i) -> void:
	m.world.camera.force_update_scroll()
	var p: Vector2 = m.world.get_global_transform_with_canvas()*(Vector2(c*16)+Vector2(8,8))
	for pressionado in [true,false]:
		var e := InputEventScreenTouch.new()
		e.position = p
		e.pressed = pressionado
		e.index = 2
		m.touch._input(e)

func percurso(nome: String, dia: int, hora: int, clima: String) -> void:
	s = F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
	s.avatar = "masculino"
	s.day = dia
	s.minute = hora
	s.clima = clima
	s.clima_forcado = clima
	m.world.sim = s
	m.hud.sim = s
	m.sim = s
	s.tool_idx = 3
	m.world.redesenhar()
	m._process(0.05)
	await foto(nome+"_casa")
	tocar(Vector2i(4,10))
	testar(not m.trajeto.pontos.is_empty(),"toque na remessa")
	m.touch.vetor = Vector2.DOWN
	m._process(0.05)
	testar(m.trajeto.pontos.is_empty(),"analógico assume a marcha")
	m.touch.vetor = Vector2.ZERO
	for alvo in [Vector2i(4,10),Vector2i(7,11),Vector2i(18,14),Vector2i(26,15),Vector2i(18,8),Vector2i(27,4),Vector2i(22,13),Vector2i(20,19),Vector2i(32,20),Vector2i(44,20),Vector2i(49,18)]:
		tocar(alvo)
		for i in 210:
			if m.trajeto.pontos.is_empty():
				break
			var antes: Vector2 = s.pos
			m._process(0.05)
			testar(s.loc=="fazenda" and antes.distance_to(s.pos)<=3.51 and s._pe_livre(s.pos),"sem salto ou colisão")
		if s.celula()!=alvo:
			testar(false,"%s parou em %s rumo a %s"%[nome,s.celula(),alvo])
			return
		if alvo.x in [4,7,26,27,49] or alvo==Vector2i(18,8):
			await foto(nome+"_%02d"%alvo.x)
	m.touch.vetor = Vector2.UP
	for i in 10:
		m._process(0.05)
		if s.loc=="mercearia":
			break
	testar(s.loc=="mercearia","entrada na loja")
	m.touch.vetor = Vector2.DOWN
	for i in 15:
		m._process(0.05)
		if s.loc=="fazenda":
			break
	m.touch.vetor = Vector2.ZERO
	testar(s.loc=="fazenda" and s._pe_livre(s.pos),"saída da loja")
	print("MM37_PERCURSO ",nome," ",s.celula())

func rodar() -> void:
	if pasta!="":
		DirAccess.make_dir_recursive_absolute(pasta)
	s = F.new()
	testar(s.salvar(SLOT),"slot isolado")
	m.save_path = SLOT
	root.add_child(m)
	m.set_process(false)
	await process_frame
	testar(m._escolher_titulo(true),"continuar")
	s = m.sim
	legado()
	lotacao()
	await aves()
	await percurso("sol",1,360,"sol")
	await percurso("chuva",10,600,"chuva")
	await percurso("tarde",68,1040,"sol")
	await percurso("inverno",89,650,"neve")
	m.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
	print("MM37_TESTES falhas=",falhas)
	quit(int(falhas>0))
