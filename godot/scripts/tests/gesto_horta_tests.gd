extends SceneTree
## Cenário dirigido de fotografia: GERAR_HORTA aponta para uma pasta.
## A ação, o contato, a resposta visual e a transação usam o jogo normal.
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const Main = preload("res://scripts/main.gd")
const Art = preload("res://scripts/art.gd")
const C := Vector2i(8,13)
const SAVE := "user://qa_gesto_horta.json"
var m: Node
var falhas := 0
var fotos := OS.get_environment("GERAR_HORTA")

func _init() -> void:
	call_deferred("rodar")

func verificar(ok: bool, nome: String) -> void:
	if not ok:
		push_error(nome)
		falhas += 1

func foto(nome: String) -> void:
	if fotos == "" or DisplayServer.get_name() == "headless":
		return
	m.world.camera.force_update_scroll()
	await process_frame
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	verificar(im.save_png(fotos.path_join(nome + ".png")) == OK, "Foto " + nome)

func gesto(ferramenta: String, tipo: String, prefixo: String) -> void:
	var g: Object = m.world.gesto_horta
	m.sim.tool_idx = D.TOOLS.find(ferramenta)
	m._agir()
	if tipo != "plantar":
		verificar(g.tipo == "" and m.world.acao_ativa(), "aguardar o toque " + tipo)
		m._agir()
	for i in 50:
		if g.tipo != "":
			break
		m._process(1.0 / 60.0)
	verificar(g.tipo == tipo, "Contato " + tipo)
	if g.tipo != tipo:
		return
	var antes: Dictionary = m.sim.para_dict()
	var pe: Vector2 = m.sim.pos
	for i in 6:
		m._process(1.0 / 60.0)
	verificar(g.grupo.visible and g.pecas[0].visible, "Resposta " + tipo)
	verificar(m.sim.pos == pe, "Pés fixos " + tipo)
	for sp in g.pecas:
		if not sp.visible:
			continue
		verificar(sp.position == sp.position.round() and sp.scale == Vector2.ONE, "Grade nativa")
		if tipo == "colher":
			verificar(sp.position.y + sp.texture.get_height() <= -33, "Produto acima do rosto")
			verificar(sp.texture == Art.tex("sprites/icone32_nabo"), "Produto recebido")
		else:
			verificar(g.grupo.position == Vector2(C*D.TILE)+Vector2(8,13), "Impacto no alvo")
			verificar(sp.texture.get_size().x >= sp.region_rect.end.x and sp.texture.get_size().y >= sp.region_rect.end.y, "Recorte válido")
	if prefixo != "":
		await foto(prefixo + "_" + tipo)
	for i in 39:
		m._process(1.0 / 60.0)
	verificar(not g.grupo.visible and g.tipo == "", "Sem resíduo " + tipo)
	verificar(m.sim.para_dict().solo == antes.solo and m.sim.para_dict().inv == antes.inv, "Sem segunda cobrança " + tipo)

func rodar() -> void:
	if fotos != "":
		verificar(DirAccess.make_dir_recursive_absolute(fotos) == OK, "Diretório")
	verificar(F.new().salvar(SAVE), "Perfil de teste")
	m = Main.new()
	m.save_path = SAVE
	root.add_child(m)
	m.set_process(false)
	await process_frame
	verificar(m._escolher_titulo(true), "Abrir perfil")
	var s: Object = m.sim
	var g: Object = m.world.gesto_horta
	s.minute = 720
	s.pos = F._centro(C+Vector2i.UP)
	s.facing = "baixo"
	s.tool_idx = 0
	m._process(0.0)
	m._agir()
	m._cancelar_acao()
	m._process(0.75)
	verificar(g.grupo == null and s.soil.is_empty(), "Cancelar antes do impacto")
	s.energy = 0
	m._agir()
	verificar(g.tipo == "" and s.soil.is_empty(), "Energia insuficiente")
	for avatar in ["feminino","masculino"]:
		s.avatar = avatar
		for dir in D.DIRS:
			s.soil.clear()
			s.energy = 100
			s.water = 10
			s.inv.semente_nabo = 12
			s.facing = dir
			s.pos = F._centro(C - D.DIRS[dir])
			m.world.redesenhar()
			m._process(0.0)
			var n: int = s.inv.get("nabo",0)
			var nome: String = avatar + "_" + dir
			await gesto("enxada","lavrar",nome)
			await gesto("sementes","plantar",nome)
			await gesto("regador","regar",nome)
			m._agir()
			verificar(g.tipo == "" and s.water == 9, "Rega repetida sem efeito")
			if not s.soil.has(C):
				continue
			s.soil[C].idade = D.CROPS.nabo.dias
			m.world.redesenhar()
			await gesto("mao","colher",nome)
			verificar(s.inv.get("nabo",0) == n + 1 and s.inv.semente_nabo == 11, "Uma unidade por contato")
	if g.grupo != null:
		for cultura in D.CROPS:
			g.confirmar(m.world.mundo,s,{"tipo":"plantar","ok":true,"cultura":cultura})
			var grao: Sprite2D = g.pecas[0]
			verificar(grao.texture == Art.tex("sprites/icone32_semente_"+cultura) and grao.region_enabled, "Pacote " + cultura)
			var area := Rect2(Vector2.ZERO,grao.texture.get_size())
			verificar(area.encloses(grao.region_rect), "Grão sem recorte fora da textura")
			g.confirmar(m.world.mundo,s,{"tipo":"colher","ok":true,"cultura_colhida":cultura})
			verificar(g.pecas[0].texture == Art.tex("sprites/icone32_"+cultura), "Produto correto " + cultura)
			s.day += 1
			g.atualizar(s,0.0)
			verificar(not g.grupo.visible, "Virada do dia limpa efeito")
		var posicoes := []
		for taxa in [30,60,120]:
			g.confirmar(m.world.mundo,s,{"tipo":"regar","ok":true})
			for i in int(taxa / 10):
				g.atualizar(s,1.0 / taxa)
			var pontos := []
			for sp in g.pecas:
				pontos.append(sp.position if sp.visible else null)
			posicoes.append(pontos)
		verificar(posicoes[0] == posicoes[1] and posicoes[0] == posicoes[2], "Mesmo jato a 30, 60 e 120 Hz")
		s.loc = "casa"
		g.atualizar(s,0.0)
		verificar(not g.grupo.visible and g.grupo.get_child_count() == 8, "Interior e limite de sprites")
		s.loc = "fazenda"
	verificar(Art.faltando.is_empty(), "Acervo completo")
	# Encerrar os canais do ensaio antes de liberar a cena, como no percurso da queijaria.
	# Permitir que o servidor de áudio termine o processamento do último contato.
	for voz in m.find_children("*", "AudioStreamPlayer", true, false):
		voz.stop()
		voz.stream = null
	m.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("GESTO_HORTA falhas=",falhas)
	quit(1 if falhas else 0)
