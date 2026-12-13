extends SceneTree
## Executar na raiz do repositório. A saída PNG é opcional para uso headless.
## PROLOGO_OUT=/tmp/origens godot --path godot --resolution 1170x540 --rendering-driver opengl3 --audio-driver Dummy -s "$PWD/tools/prologo_mm38.gd"
const Main = preload("res://scripts/main.gd")
const Carta = preload("res://scripts/ui/historia.gd")
const Criacao = preload("res://scripts/ui/criacao.gd")
const Origens = preload("res://scripts/sim/origens.gd")
const Mobiliario = preload("res://scripts/world/mobiliario_vila.gd")
const Ambiente = preload("res://scripts/world/ambiente_luz.gd")
var caminho := "user://qa_mm38_prologo_%d.json" % OS.get_process_id()
var saida := OS.get_environment("PROLOGO_OUT")
var falhas := 0
var total := 0
var focos := {}
var cores := {}

func _init() -> void:
	call_deferred("rodar")

func conferir(ok: bool, caso: String) -> void:
	total += 1
	if not ok:
		falhas += 1
		push_error(caso)

func foto(id: String) -> void:
	if saida.is_empty() or DisplayServer.get_name() == "headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	conferir(root.get_texture().get_image().save_png(saida.path_join(id+".png")) == OK, id)

func limpar() -> void:
	for suf in ["", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho + suf))

func abrir() -> Node:
	var m := Main.new()
	m.save_path = caminho
	root.add_child(m)
	m.set_process(false)
	return m

func obter(m: Node, classe: Script) -> Node:
	for filho in m.get_children():
		if filho.get_script() == classe and not filho.is_queued_for_deletion():
			return filho
	return null

func iniciar(m: Node, avatar: String, modo: String, pular: bool, capturar: bool) -> void:
	var c: Node = obter(m, Criacao)
	c.find_child("avatar_"+avatar, true, false).pressed.emit()
	c.find_child("modo_"+modo, true, false).pressed.emit()
	if pular:
		c.find_child("opcao_intro", true, false).pressed.emit()
	await process_frame
	var historia := modo == "historia"
	conferir(c.avatar == avatar and c._origem.visible == historia, "Origem e personagem selecionados")
	conferir(c._objeto_origem.visible == historia, "Vida livre não anuncia uma história")
	if historia:
		var sprite: Texture2D = c._objeto_origem.texture
		var esperado := sprite.resource_path.ends_with("barco_f1.png") if avatar == "feminino" else sprite == Mobiliario.textura("mesa_feira")
		conferir(esperado and sprite.get_size() == c._objeto_origem.size, "Objeto da memória em tamanho natural")
		conferir(not c._objeto_origem.get_rect().intersects(c.previa.get_rect()), "Objeto e personagem separados")
		conferir(c._descricao_modo.get_line_count() <= 2, "Primeiro passo cabe em duas linhas")
		conferir(c._origem.get_rect().end.y <= 213, "Resumo acima da borda")
	if capturar:
		await foto("criacao_"+avatar)
	c.find_child("comecar", true, false).pressed.emit()
	await process_frame

func verificar_roteiro(avatar: String) -> void:
	limpar()
	var m := abrir()
	await iniciar(m, avatar, "historia", false, true)
	var h: Node = obter(m, Carta)
	if h == null or h.prologo == null:
		conferir(false, "Carta pessoal ausente")
		m.free()
		return
	h.set_process(false)
	var salvo: String = FileAccess.get_file_as_string(caminho)
	var antes := JSON.stringify(m.sim.para_dict())
	var hora: float = m.sim.minute
	var pe: Vector2 = m.sim.pos
	conferir(h.prologo.pista == Origens.PISTAS[avatar], "Pista da primeira missão")
	conferir(m.pausado and not m.hud.visible and not m.touch.visible and not m.touch.ativo, "Lembrança sem HUD, toque ou simulação")
	m._process(0.6)
	var tema := "rio" if avatar=="feminino" else "banca"
	conferir(m.audio.musica_alvo == tema and m.audio.volume_atual(tema)>0.0 and m.audio._mus[tema].player.playing, "Tema próprio durante a lembrança")
	var partida: Vector2 = m.world.camera.position
	if not saida.is_empty() and DisplayServer.get_name()!="headless" and OS.get_environment("PROLOGO_FILME")=="1":
		DirAccess.make_dir_recursive_absolute(saida.path_join("filme"))
		for i in 72:
			h._process(.05)
			await foto("filme/%s_%03d" % [avatar,i])
	else:
		h._process(3.8)
	await process_frame
	focos[avatar] = m.world.camera.position
	cores[avatar] = m.world.luz.color
	var pista: Vector2 = root.get_canvas_transform() * h.prologo.ancora
	var painel: Control = h.texto.get_parent()
	conferir(pista.y < painel.position.y - 10 and pista.y > 32 and absf(pista.x-root.get_visible_rect().size.x/2) < 120, "Pista visível acima da carta")
	conferir(m.world.foco_camera != null and partida.distance_to(focos[avatar]) >= 20, "Travelling até o cenário real")
	await foto("prologo_"+avatar)
	h.botao.pressed.emit()
	await foto("lembranca_"+avatar)
	conferir(h.idx == 1 and not h.prologo.fazenda, "Segunda folha ainda na lembrança")
	conferir(m._salvar_sessao() and JSON.stringify(m.sim.para_dict()) == antes, "Salvar a lembrança preserva todo o estado jogável")
	conferir(JSON.parse_string(salvo) == JSON.parse_string(FileAccess.get_file_as_string(caminho)), "Save inalterado após câmera e luz")
	h.botao.pressed.emit()
	await create_timer(0.45).timeout
	conferir(h.idx == 2 and h.prologo.fazenda and m.world.foco_camera == null, "A chave traz a câmera de volta à fazenda")
	conferir(m.sim.minute == hora and m.sim.pos == pe and not Origens.descobriu(m.sim), "Não teletransporta, gasta tempo ou descobre a pista")
	conferir(m.world.luz.color == Ambiente.exterior(m.world._ambiente_luz, hora, m.sim.clima), "Luz restaurada")
	await foto("retorno_"+avatar)
	m.free()
	await create_timer(0.1).timeout
	await process_frame
	# Uma interrupção reabre a carta da mesma pessoa e do mesmo lugar.
	m = abrir()
	conferir(m._escolher_titulo(true), "Retomar após interromper a carta")
	h = obter(m, Carta)
	if h == null or h.prologo == null:
		conferir(false, "Faltou reabrir a carta pessoal após interrupção")
		m.free()
		return
	conferir(h.prologo.pista == Origens.PISTAS[avatar] and m.sim.pos == pe and m.sim.minute == hora, "Retoma o lugar sem perder o save")
	if avatar == "masculino":
		h.find_child("pular_intro", true, false).pressed.emit()
	else:
		for _i in h.paginas.size():
			h.botao.pressed.emit()
	conferir(m.world.foco_camera == null and m.sim.pos == pe, "Concluir e pular devolvem a câmera")
	await process_frame
	await process_frame
	conferir(m.cena != null and m.sim.prog.chegada_pendente(), "A chegada continua ligada à carta")
	if m.cena != null:
		m.cena.pular()
	conferir(m.touch.visible and m.touch.ativo and m.hud.visible and m.sim.prog.historia_vista.count("intro")==1, "Controles restaurados sem repetir a história")
	print("PROLOGO ", avatar, " foco=", focos[avatar], " cor=", cores[avatar], " pista=", pista)
	m.free()
	await process_frame

func rodar() -> void:
	if not saida.is_empty():
		DirAccess.make_dir_recursive_absolute(saida)
	if DisplayServer.get_name() == "headless":
		root.size = Vector2i(960,540) if "--16x9" in OS.get_cmdline_user_args() else Vector2i(1170,540)
	for avatar in ["feminino", "masculino"]:
		await verificar_roteiro(avatar)
	conferir(focos.size() == 2, "Percorreu ambas as histórias")
	if focos.size() == 2:
		conferir(focos.feminino.distance_to(focos.masculino) > 200 and cores.feminino != cores.masculino, "Aberturas em lugares e horários distintos")
	for opcoes in [["historia", true], ["vida_livre", false], ["vida_livre", true]]:
		limpar()
		var m := abrir()
		await iniciar(m, "masculino", opcoes[0], opcoes[1], false)
		var h := obter(m, Carta)
		conferir((h==null if opcoes[1] else h!=null and h.prologo==null) and m.world.foco_camera==null, "Respeita Vida livre e pular")
		m.free()
		await process_frame
	limpar()
	await create_timer(0.1).timeout
	print("PROLOGO_MM38 checks=", total, " falhas=", falhas)
	if falhas == 0:
		print("PROLOGO_MM38_OK")
	quit(1 if falhas else 0)
