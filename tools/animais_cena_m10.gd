extends SceneTree
## Ensaio dirigido da vista física, independente da prova de carreira.
## ANIMAIS_M10_OUT guarda PNG a 1×. ANIMAIS_M10_FILME=1 guarda a sequência a 20 Hz.
const Anim := preload("res://scripts/world/catalogo_animacoes.gd")
const P := preload("res://scripts/sim/pegada.gd")
const Apoio := preload("res://scripts/world/apoio_solo.gd")
const Art := preload("res://scripts/art.gd")
const Main := preload("res://scripts/main.gd")
const F := preload("res://scripts/sim/farm_sim.gd")
const D := preload("res://scripts/sim/defs.gd")
var m: Node
var s: Object
var saida := OS.get_environment("ANIMAIS_M10_OUT")
var falhas := 0
var avatar := OS.get_environment("ROTA_AVATAR")
var filme := OS.get_environment("ANIMAIS_M10_FILME") == "1"
var passos := {}
var ultimo_pe := {}
var avancou := {}
var patas := {}
var em_cena := {}

func _init() -> void:
	call_deferred("rodar")

func checar(ok: bool, nome: String) -> void:
	if not ok:
		falhas += 1
		push_error(nome)

func imagem(nome: String) -> void:
	if saida == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	checar(im.get_height() == 270, "HUD em escala nativa")
	checar(im.save_png(saida.path_join(nome + ".png")) == OK, nome)

func local(id: String, c: Vector2i) -> void:
	s.loc = id
	s.pos = F._centro(c)
	s.facing = "baixo"
	m._process(0.0)
	m.world.camera.force_update_scroll()
	checar(s._pe_livre(s.pos), "apoio do protagonista " + str(c))
	if saida != "" and DisplayServer.get_name() != "headless":
		await create_timer(m.world.fade_s+0.1).timeout

func copa_do_terreiro() -> void:
	# Posições registradas no percurso real, ao sair do galinheiro.
	var copa: Sprite2D = m.world.objetos_nodes["v21_arv3"].get_child(-1)
	var jogador := F._centro(Vector2i(19,8))
	var ave := {"abrigada":false, "pos":Vector2(344,184)}
	m.world.paisagem.atualizar(jogador,true,0.2,[],[ave])
	checar(copa.self_modulate.a < 0.4, "ler a ave sob a árvore ao chegar ao cocho")
	ave.abrigada = true
	m.world.paisagem.atualizar(jogador,true,0.2,[],[ave])
	checar(copa.self_modulate.a == 1.0, "não abrir a copa para a ave no poleiro")

func poleiros(n: int) -> void:
	# Verificar a trave desenhada, sem consultar a função de posicionamento da ave.
	var traves: Array[Rect2] = []
	for no in m.world._moveis_nodes["aviario"]:
		for sp in no.get_children():
			if sp is Sprite2D and sp.is_visible_in_tree() and sp.texture == Art.tex("sprites/oficio_pesqueiro_poleiro"):
				var topo: Vector2 = sp.global_position + sp.get_rect().position
				traves.append(Rect2(topo + Vector2.DOWN, Vector2(sp.get_rect().size.x, 8)))
	checar(traves.size() == 1 + (n-4)/2, "uma trave adicional por ampliação")
	var vistos: Array[Rect2] = []
	for i in n:
		var g: Dictionary = m.world._galinhas[i]
		var alcance: Rect2 = Rect2(g.sp.global_position, g.sp.region_rect.size)
		var pe := Vector2(alcance.get_center().x, alcance.end.y)
		checar(g.no.is_visible_in_tree() and not g.patas.visible and pe.y == g.no.global_position.y, "apoio da ave %d" % i)
		checar(traves.any(func(t: Rect2) -> bool: return t.has_point(pe)), "ave %d sobre madeira, não parede" % i)
		for anterior in vistos:
			checar(not alcance.intersects(anterior), "silhuetas separadas no poleiro")
		vistos.append(alcance)

func medir() -> void:
	var livres := [P.humano(s.pos)]
	for i in s.bando.birds.size():
		var a: Dictionary = s.bando.birds[i]
		var g: Dictionary = m.world._galinhas[i]
		checar(not a.abrigada and g.no.is_visible_in_tree(), "galinha visível")
		var p := P.ave(a.pos)
		for anterior: Rect2 in livres:
			checar(not p.intersects(anterior), "galinha sem invadir outra pegada")
		livres.append(p)
		checar(s.bando.pe_livre(a.pos) and not s._pe_livre(a.pos), "galinha em solo livre com colisão")
		checar(g.no.position == a.pos.round() and g.sp.scale == Vector2.ONE, "posição e escala da galinha")
		if g.patas.visible:
			checar(g.patas.position.y + g.patas.region_rect.size.y == 0, "pata no chão ao andar")
			patas[g.patas.region_rect.position.x] = true
		else:
			checar(g.sp.position.y + Apoio.linha(g.sp.texture) == 0, "galinha parada")
	var todos: Array = s.rebanho.animais + s.rebanho.donos
	for i in todos.size():
		var a: Dictionary = todos[i]
		var z: Dictionary = m.world._zebus[i]
		checar(z.no.is_visible_in_tree() == a.ativo, "zebus e baias")
		if not a.ativo: continue
		var p := P.zebu(a.pos)
		for anterior: Rect2 in livres:
			checar(not p.intersects(anterior), "zebu sem invadir outra pegada")
		livres.append(p)
		checar(s.rebanho.pe_livre(a.pos,a.get("dono",false)) and not s._pe_livre(a.pos), "zebu em solo livre com colisão")
		checar(z.no.position == a.pos.round() and z.sp.scale == Vector2.ONE, "posição e escala do zebu")
		checar(z.sp.position.y + Apoio.linha(z.sp.texture) == 0, "casco no chão")
		if a.get("dono",false):
			var angulo: String = z.marcha.rumo
			var arte := "animals/zebu_m10/Idle_rotations_" + ("east" if angulo == "west" else angulo)
			checar(z.sp.texture == Art.tex(arte) and z.sp.flip_h == (angulo == "west"), "vista original da zebu")
			var q: int = z.marcha.indice
			if ultimo_pe.has(i):
				var delta: float = ultimo_pe[i].distance_to(a.pos)
				if delta > 0.001:
					var distancia: float = avancou[i] + delta
					checar(absf(distancia-z.marcha.andou)<0.001 and q == floori(fposmod(distancia,10.0)*0.8), "fase pela distância real")
			ultimo_pe[i] = a.pos
			avancou[i] = z.marcha.andou
			passos[q] = true
			if m.world.get_viewport_rect().has_point(z.no.get_global_transform_with_canvas().origin):
				em_cena[q] = true

func rodar() -> void:
	if avatar == "": avatar = "feminino"
	for d in ["north", "south", "east", "west"]:
		var base := Art.tex("animals/zebu_m10/Idle_rotations_" + ("east" if d=="west" else d))
		checar(Apoio.linha(base) == 44, "origem da pose nova " + d)
		# As poses legadas ficam preservadas no acervo para a comparação.
		for q in range(-1,8):
			var tx := Anim.por_indice("zebu_f1","walk",d,q)
			checar(Apoio.linha(tx) == 44, "apoio do casco %s:%d" % [d,q])
	if saida != "":
		saida = saida.path_join(avatar)
		checar(DirAccess.make_dir_recursive_absolute(saida.path_join("filme")) == OK, "pasta de saída")
	var inicial := F.new()
	inicial.avatar = avatar
	m = Main.new()
	m.save_path = "user://animais_cena_%d.json" % OS.get_process_id()
	checar(not FileAccess.file_exists(m.save_path) and inicial.salvar(m.save_path), "save isolado")
	root.add_child(m)
	m.set_process(false)
	await process_frame
	checar(m._escolher_titulo(true), "abrir jogo")
	s = m.sim
	copa_do_terreiro()
	s.clima_forcado = "sol"
	s.tool_idx = D.TOOLS.find("mao")
	# Preparar lote de estresse. Não equivale ao percurso econômico de um iniciante.
	s.gold = 15000
	s.obras["celeiro"] = {"estado":"pronta", "lote":"sul_a", "pedido":1, "pronta":1}
	checar(s.comprar("zebu").ok, "pedido do zebu")
	for capacidade in [4,6,8]:
		if capacidade > 4:
			checar(s.comprar("ampliacao").ok, "ampliação")
			s.dormir(false)
		for i in 2:
			checar(s.comprar("galinha").ok, "pedido da galinha")
		s.dormir(false)
		checar(s.galinhas == capacidade and s.vagas_galinheiro == capacidade, "entrega na última vaga")
		s.minute = 600
		if capacidade == 4:
			var copa: Sprite2D = m.world.objetos_nodes["varv18"].get_child(-1)
			for n in 3:
				var localidade: String = ["terreiro","campina","pasto"][n]
				await local("fazenda", [Vector2i(17,10),Vector2i(68,24),Vector2i(72,24)][n])
				for i in 100:
					m._process(0.05)
					medir()
					if i in [15,65]:
						if n == 1:
							checar(copa.self_modulate.a < 0.4, "a copa revela o animal entregue")
						else:
							checar(copa.self_modulate.a == 1.0, "copa opaca longe do animal")
						await imagem("%s_%03d"%[localidade,i])
					if filme:
						await imagem("filme/%03d"%(n*100+i))
		s.minute = 1200
		await local("aviario", Vector2i(9,6))
		for i in 1000:
			s.tick_mundo(0.1)
			if not s.bando.portinhola_aberta(): break
		checar(not s.bando.portinhola_aberta(), "todo o bando abrigado")
		m._process(0.0)
		await imagem("poleiro_%d"%capacidade)
		poleiros(capacidade)
		if filme and capacidade == 8:
			for i in 60:
				m._process(0.05)
				poleiros(capacidade)
				await imagem("filme/%03d"%(300+i))
		# Fases da respiração. Nem a animação do cocho deve levantar o bando pousado.
		m.world.aviario.impulso = 0.5
		for i in 16:
			m.world._atualiza_galinhas(0.2)
			poleiros(capacidade)
			if falhas > 0: break
		m.world.aviario.impulso = 0.0
	checar(passos.size() == 9 and patas.size() == 2, "repouso, ciclo de oito quadros e alternância das patas")
	checar(em_cena.size() == 9, "o ciclo do animal comprado passa no enquadramento")
	print("M10_ANIMAIS ", avatar, " passos=", passos.keys(), " em_cena=", em_cena.keys(), " patas=", patas.keys(), " falhas=", falhas)
	await preload("encerrar_m08.gd").liberar(m)
	quit(1 if falhas else 0)
