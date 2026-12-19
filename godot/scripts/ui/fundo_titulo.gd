extends TextureRect
## O título é uma pausa. Guardar uma cópia efêmera da fazenda já iluminada
## e escurecida, à resolução da janela. Os botões e avisos continuam ao vivo.
var _ocultos: Array[Node] = []
var _botoes: Control
var _ativo := false
var _geracao := 0

func iniciar(botoes: Control, mundo: Node2D, hud: CanvasLayer, toque: CanvasLayer) -> void:
	if DisplayServer.get_name() == "headless":
		return
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_botoes = botoes
	# CanvasLayers não herdam a visibilidade do Node2D. Guardar apenas
	# os que estavam visíveis, inclusive a gradação e o clima.
	for no in [mundo, hud, toque] + mundo.find_children("*", "CanvasLayer", true, false):
		if no.visible:
			_ocultos.append(no)
	_ativo = true
	get_viewport().size_changed.connect(_fotografar)
	_fotografar()

func _repor() -> void:
	texture = null
	get_parent().self_modulate.a = 1.0
	for no in _ocultos:
		if is_instance_valid(no):
			no.show()
	if is_instance_valid(_botoes):
		_botoes.modulate.a = 1.0

func liberar() -> void:
	if not _ativo:
		return
	_ativo = false
	_repor()
	_ocultos.clear()

func _fotografar() -> void:
	if not _ativo:
		return
	_repor()
	_geracao += 1
	var atual := _geracao
	# Não gravar uma segunda cópia dos botões sob o foco ou sob uma
	# mensagem de save inválido. O toque continua disponível desde o início.
	_botoes.modulate.a = 0.0
	await RenderingServer.frame_post_draw
	if not _ativo or atual != _geracao or not is_inside_tree():
		return
	_botoes.modulate.a = 1.0
	var imagem := get_viewport().get_texture().get_image()
	if imagem == null or imagem.is_empty():
		return
	texture = ImageTexture.create_from_image(imagem)
	get_parent().self_modulate.a = 0.0 # A imagem já contém o véu do título.
	for no in _ocultos:
		no.hide()
