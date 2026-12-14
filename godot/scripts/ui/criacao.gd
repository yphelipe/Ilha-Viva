extends CanvasLayer
const Origens = preload("res://scripts/sim/origens.gd")
const Art = preload("res://scripts/art.gd")
const Mobiliario = preload("res://scripts/world/mobiliario_vila.gd")
const PRIMEIRO_PASSO := {
	"feminino":"Procure o desenho na cozinha.\nConfira as marcas no barco de Teo.",
	"masculino":"Abra o livro de pedidos na cozinha.\nProcure a placa na mercearia."
}
## Criacao de personagem: nome da fazendeira e da fazenda (validados pela FarmSim) e cor da roupa (recolor seletivo PROVISORIO, world/aparencia.gd).
## Cabelo/rosto/corpo aguardam arte PixelLab: pendencia registrada (PLANO_LOTE_B_PIXELLAB.md).
const Estilo = preload("res://scripts/ui/estilo.gd")
const Aparencia = preload("res://scripts/world/aparencia.gd")
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const Avatares = preload("res://scripts/sim/avatares.gd")
signal concluido(nome: String, fazenda: String)
var fonte: Font
var campo_nome: LineEdit
var campo_fazenda: LineEdit
var aviso: Label
var roupa: int = 0
var avatar: String = Avatares.PADRAO
var _botoes_avatar: Dictionary = {}
var previa: TextureRect
var _amostras: Array = []
const LARG: float = 440.0
const ALT: float = 220.0
var perfil: Dictionary = Perfis.criar("historia", "classico")
var _modos: Dictionary = {}
var _dificuldades: Dictionary = {}
var _descricao_modo: Label
var _resumo_dificuldade: Label
var _botao_intro: Button
var _origem: Label
var _objeto_origem: TextureRect


func abrir(f: Font, nome: String, fazenda: String, tex_previa: Texture2D = null, roupa_ini: int = 0) -> void:
	fonte = f
	roupa = roupa_ini if Aparencia.valida(roupa_ini) else 0
	layer = 50
	Estilo.fundo(self, 0.8)
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var np: NinePatchRect = Estilo.painel(self, ((vp - Vector2(LARG, ALT)) * 0.5).round(), Vector2(LARG, ALT))
	Estilo.rotulo(np, fonte, Vector2(14, 10), "Nova fazenda", Color(1, 0.86, 0.45))
	Estilo.rotulo(np, fonte, Vector2(14, 28), "Seu nome")
	campo_nome = _campo(np, Vector2(100, 24), nome)
	Estilo.rotulo(np, fonte, Vector2(14, 60), "Nome da fazenda")
	campo_fazenda = _campo(np, Vector2(100, 56), fazenda)
	aviso = Estilo.rotulo(np, fonte, Vector2(14, 86), "Até %d letras, números, espaço, ' ou -." % FarmSim.NOME_MAX, Color(0.8, 0.74, 0.6))
	Estilo.rotulo(np, fonte, Vector2(14, 104), "Cor da roupa")
	for i in range(Aparencia.total()):
		var b: Button = Estilo.botao(np, fonte, Vector2(14 + i * 22, 117), Vector2(18, 18), "", func() -> void: escolher_roupa(i), false)
		b.name = "roupa_%d" % i
		for estado in ["normal", "hover", "pressed", "focus"]:
			var sb: StyleBoxFlat = b.get_theme_stylebox(estado).duplicate()
			sb.bg_color = Aparencia.PALETAS[i].cor
			b.add_theme_stylebox_override(estado, sb)
		_amostras.append(b)
	# O mesmo barco ou banca reaparece na carta. Sem redimensionar os sprites
	# e sem aplicar a cor da roupa ao objeto da lembrança.
	_objeto_origem = TextureRect.new()
	_objeto_origem.name = "objeto_origem"
	_objeto_origem.stretch_mode = TextureRect.STRETCH_KEEP
	_objeto_origem.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_objeto_origem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	np.add_child(_objeto_origem)
	previa = TextureRect.new()
	previa.texture = tex_previa
	previa.position = Vector2(196, 110)
	previa.stretch_mode = TextureRect.STRETCH_KEEP
	previa.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	previa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	np.add_child(previa)
	Estilo.rotulo(np, fonte, Vector2(14, 146), "Personagem", Color(1, 0.86, 0.45))
	for i in range(2):
		var id: String = ["feminino", "masculino"][i]
		var b: Button = Estilo.botao(np, fonte, Vector2(14 + i * 104, 160), Vector2(100, 20), "", func() -> void: escolher_avatar(id), false)
		b.name = "avatar_" + id
		_botoes_avatar[id] = b
	_origem = Estilo.rotulo(np, fonte, Vector2(14,182), "", Color(1,0.86,0.45))
	_origem.name = "origem"
	if not Avatares.disponivel("masculino"):
		Estilo.rotulo(np, fonte, Vector2(14, 183), "Masculino: arte em produção.", Color(0.8, 0.74, 0.6))
	_atualizar_avatar()
	escolher_roupa(roupa)
	_montar_perfil(np)
	Estilo.botao(np, fonte, Vector2(LARG - 112, ALT - 32), Vector2(98, 22), "Começar", confirmar, false).name = "comecar"

func _montar_perfil(np: Control) -> void:
	Estilo.rotulo(np, fonte, Vector2(250,10), "Modo de jogo", Color(1,0.86,0.45))
	for i in range(2):
		var id: String = ["historia","vida_livre"][i]
		var b: Button = Estilo.botao(np, fonte, Vector2(250+i*88,27), Vector2(84,20), "", func() -> void: selecionar_modo(id), false)
		b.name = "modo_" + id
		_modos[id] = b
	_descricao_modo = Estilo.rotulo(np,fonte,Vector2(250,51),"")
	_descricao_modo.size = Vector2(176,26)
	_descricao_modo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Estilo.rotulo(np,fonte,Vector2(250,82),"Dificuldade",Color(1,0.86,0.45))
	for i in range(3):
		var id: String = ["tranquilo","classico","desafio"][i]
		var b: Button = Estilo.botao(np,fonte,Vector2(250+i*59,98),Vector2(56,20),"",func() -> void: selecionar_dificuldade(id),false)
		b.name = "dificuldade_" + id
		_dificuldades[id] = b
	_resumo_dificuldade = Estilo.rotulo(np,fonte,Vector2(250,120),"")
	_resumo_dificuldade.size = Vector2(176,35)
	_botao_intro = Estilo.botao(np,fonte,Vector2(250,164),Vector2(176,20),"",alternar_intro,false)
	_botao_intro.name = "opcao_intro"
	_atualizar_perfil()

func selecionar_modo(id: String) -> void:
	if Perfis.MODOS.has(id):
		perfil.modo = id
		_atualizar_perfil()
		_confirmar_perfil()

func selecionar_dificuldade(id: String) -> void:
	if Perfis.DIFICULDADES.has(id):
		perfil.dificuldade = id
		_atualizar_perfil()

func alternar_intro() -> void:
	perfil.pular_intro = not bool(perfil.pular_intro)
	_atualizar_perfil()
	_confirmar_perfil()

func _confirmar_perfil() -> void:
	if OS.is_debug_build() and (OS.has_feature("android") or "--prova-perfil" in OS.get_cmdline_user_args()):
		RenderingServer.frame_post_draw.connect(_registrar_perfil, CONNECT_ONE_SHOT)

func _registrar_perfil() -> void:
	if is_inside_tree() and visible and _botao_intro.is_visible_in_tree():
		var intro := "pular" if perfil.pular_intro else "assistir"
		print("ILHA_VIVA_PERFIL t=%d valor=%s_%s_%s" % [Time.get_ticks_usec(), avatar, perfil.modo, intro])

func _mostrar_origem() -> void:
	if is_instance_valid(_origem):
		var guiada := Perfis.historia_guiada(perfil)
		_origem.text = Origens.TITULOS[avatar] + "\n" + Origens.ROTAS[avatar].resumo
		_origem.visible = guiada and Avatares.disponivel("masculino")
		_objeto_origem.visible = guiada
		_objeto_origem.texture = null
		if guiada:
			_objeto_origem.texture = Art.tex("sprites/barco_f1") if avatar == "feminino" else Mobiliario.textura("mesa_feira")
		if _objeto_origem.texture != null:
			_objeto_origem.size = _objeto_origem.texture.get_size()
			_objeto_origem.position = Vector2(149, 142 - _objeto_origem.texture.get_height())
		if is_instance_valid(_descricao_modo):
			_descricao_modo.text = PRIMEIRO_PASSO[avatar] if guiada else "Explore no seu ritmo. Objetivos no diário."

func _atualizar_perfil() -> void:
	_mostrar_origem()
	if not is_instance_valid(_descricao_modo):
		return
	for id in _modos:
		_modos[id].text = ("* " if perfil.modo == id else "") + String(Perfis.MODOS[id].nome)
	for id in _dificuldades:
		_dificuldades[id].text = ("* " if perfil.dificuldade == id else "") + String(Perfis.DIFICULDADES[id].nome)
	var d: Dictionary = Perfis.DIFICULDADES[perfil.dificuldade]
	var r: Dictionary = Perfis.inicio(perfil)
	_resumo_dificuldade.text = "%d moedas | %d sementes\nEnergia ferramentas/pesca: %d%%\nVendas: %d%% | Dia: %d s" % [int(r.ouro),int(r.inv.semente_nabo),int(d.energia_pct),int(d.venda_pct),int(1200.0/float(d.min_por_segundo))]
	_botao_intro.text = "Introdução: pular" if perfil.pular_intro else "Introdução: assistir"


func escolher_avatar(id: String) -> void:
	if not Avatares.disponivel(id):
		return
	avatar = id
	if campo_nome.text in ["Fazendeira", "Fazendeiro"]:
		campo_nome.text = "Fazendeiro" if avatar == "masculino" else "Fazendeira"
	_atualizar_avatar()
	_confirmar_perfil()

func _atualizar_avatar() -> void:
	_mostrar_origem()
	for id in _botoes_avatar:
		var b: Button = _botoes_avatar[id]
		b.text = ("* " if avatar == id else "") + ("Feminino" if id == "feminino" else "Masculino")
		b.disabled = not Avatares.disponivel(String(id))
	if previa != null:
		previa.texture = Avatares.previa(avatar)

func escolher_roupa(i: int) -> void:
	if not Aparencia.valida(i):
		return
	roupa = i
	if previa != null:
		previa.material = Aparencia.material(i)
	for k in range(_amostras.size()):
		var sel: bool = k == i
		_amostras[k].text = "•" if sel else ""

func _campo(pai: Control, pos: Vector2, texto: String) -> LineEdit:
	var l: LineEdit = LineEdit.new()
	l.position = pos
	l.size = Vector2(136, 16)
	l.custom_minimum_size = Vector2(136, 16)
	l.text = texto
	l.max_length = FarmSim.NOME_MAX
	l.add_theme_font_override("font", fonte)
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_color_override("font_color", Color(0.98, 0.93, 0.78))
	l.add_theme_color_override("caret_color", Color(1, 0.9, 0.4))
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.20, 0.12, 0.07)
	sb.border_color = Color(0.5, 0.36, 0.2)
	sb.set_border_width_all(1)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 1
	sb.content_margin_bottom = 1
	for e in ["normal", "focus", "read_only"]:
		l.add_theme_stylebox_override(e, sb)
	pai.add_child(l)
	return l

func confirmar() -> void:
	var n: String = FarmSim.nome_valido(campo_nome.text)
	var f: String = FarmSim.nome_valido(campo_fazenda.text)
	if n == "":
		aviso.text = "Seu nome não é válido."
		return
	if f == "":
		aviso.text = "O nome da fazenda não é válido."
		return
	if not Avatares.disponivel(avatar):
		aviso.text = "Personagem ainda indisponível."
		return
	if not Perfis.valido(perfil):
		aviso.text = "Selecione um perfil válido."
		return
	concluido.emit(n, f)
	queue_free()
