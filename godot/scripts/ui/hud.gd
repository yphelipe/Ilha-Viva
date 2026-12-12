extends CanvasLayer
## HUD mínimo com acabamento: relógio/ouro (topo esquerdo), barra de ferramentas (embaixo), energia, rótulo de contexto e avisos flutuantes.
const Defs = preload("res://scripts/sim/defs.gd")
const Art = preload("res://scripts/art.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
var sim: Object
var raiz: Control
var rotulo_ctx: Label
var painel_relogio: Control
var lbl_dia: Label
var lbl_hora: Label
var lbl_ouro: Label
var lbl_obj: Label
var lbl_guia: Label
var barra: Control
var confirmacao: Label
var _fade_campo: Tween
var fonte: Font
const NOMES_CLIMA := {"sol": "Sol", "nublado": "Nublado", "chuva": "Chuva", "neve": "Neve"}
signal ferramenta_escolhida(i: int)
signal agir_pressionado

func iniciar(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 10
	raiz = Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	painel_relogio = _painel(Vector2(4, 4), Vector2(118, 40))
	raiz.resized.connect(_posiciona_relogio)
	_posiciona_relogio.call_deferred()
	lbl_dia = _label(painel_relogio, Vector2(6, 3), "")
	lbl_hora = _label(painel_relogio, Vector2(6, 14), "")
	lbl_ouro = _label(painel_relogio, Vector2(6, 25), "")
	lbl_obj = _label(raiz, Vector2(0, 0), "")
	lbl_guia = _label(raiz,Vector2.ZERO,"")
	lbl_obj.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	rotulo_ctx = _label(raiz, Vector2(0, 0), "")
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0.11,0.065,0.045,0.90)
	fundo.set_corner_radius_all(2)
	fundo.content_margin_left = 3
	fundo.content_margin_right = 3
	confirmacao = _label(raiz, Vector2.ZERO, "")
	confirmacao.visible = false
	confirmacao.add_theme_color_override("font_color", Color("fff1ae"))
	for aviso_hud in [rotulo_ctx, lbl_guia, lbl_obj, confirmacao]:
		aviso_hud.add_theme_stylebox_override("normal",fundo)
	rotulo_ctx.visible = false
	barra = Control.new()
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(barra)
	barra.draw.connect(_desenha_barra)
	barra.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.resized.connect(barra.queue_redraw)

## Relogio no canto superior DIREITO (ao lado do botao de menu): no esquerdo ele cobria a casa, que e o primeiro marco da fazenda.
func _posiciona_relogio() -> void:
	painel_relogio.position = Vector2(maxf(4.0, raiz.size.x - painel_relogio.size.x - 34.0), 4.0)
	lbl_obj.position = painel_relogio.position + Vector2(2, painel_relogio.size.y + 2)
	lbl_guia.position = lbl_obj.position + Vector2(0,13)

func _label(pai: Control, p: Vector2, t: String) -> Label:
	var l: Label = Label.new()
	l.position = p
	l.text = t
	l.add_theme_font_override("font", fonte)
	l.add_theme_font_size_override("font_size", 8)
	l.add_theme_color_override("font_color", Color(0.98, 0.93, 0.78))
	l.add_theme_color_override("font_outline_color", Color(0.18, 0.1, 0.06))
	l.add_theme_constant_override("outline_size", 2)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(l)
	return l

func _painel(p: Vector2, sz: Vector2) -> Control:
	var np: NinePatchRect = NinePatchRect.new()
	np.texture = Art.tex("ui/painel")
	np.patch_margin_left = 11
	np.patch_margin_right = 11
	np.patch_margin_top = 11
	np.patch_margin_bottom = 11
	np.position = p
	np.size = sz
	np.mouse_filter = Control.MOUSE_FILTER_IGNORE
	np.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	raiz.add_child(np)
	return np

const SLOT: int = Estilo.SLOT_ITEM
func _rect_slot(i: int, vp: Vector2) -> Rect2:
	var n: int = Defs.TOOLS.size()
	var total: float = n * (SLOT + 2) - 2
	return Rect2(Vector2((vp.x - total) * 0.5 + i * (SLOT + 2), vp.y - SLOT - 4), Vector2(SLOT, SLOT))

## Caixa de 9 fatias com a arte do painel (PixelLab); `tom` clareia/escurece sem criar arte nova.
func _caixa(r: Rect2, tom: Color = Color(1, 1, 1)) -> void:
	var tx: Texture2D = Art.tex("ui/painel")
	if tx == null:
		return
	var sb: StyleBoxTexture = StyleBoxTexture.new()
	sb.texture = tx
	for lado in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		sb.set_texture_margin(lado, 8.0)
	sb.modulate_color = tom
	barra.draw_style_box(sb, r)

const NOMES_TOOL := {"enxada": "Enxada", "regador": "Regador", "sementes": "Sementes", "mao": "Mão", "machado": "Machado", "picareta": "Picareta", "foice": "Foice"}

## Barra de ferramentas integrada: slots do mesmo estilo da Mochila (caixa 9 fatias, selecao dourada que sobe, numero da tecla, quantidade das sementes) + nome da ferramenta em maos.
func _desenha_barra() -> void:
	var vp: Vector2 = raiz.size
	for i in range(Defs.TOOLS.size()):
		var r: Rect2 = _rect_slot(i, vp)
		var sel: bool = i == sim.tool_idx
		if sel:
			r.position.y -= 3.0                                   # selecionado "sobe"
		var d: Dictionary = {"sel": sel, "icone": Art.tex("ui/icone_" + Defs.TOOLS[i]), "tecla": str(i + 1)}
		if Defs.MELHORIAS.has(Defs.TOOLS[i]):
			d["nivel"] = sim.prog.nivel_efetivo(Defs.TOOLS[i])
		if Defs.TOOLS[i] == "sementes":
			d["qtd"] = int(sim.inv.get("semente_" + sim.semente_sel, 0))
		Estilo.desenha_slot(barra, fonte, r, d)
	var nome: String = String(NOMES_TOOL.get(Defs.TOOLS[sim.tool_idx], ""))
	if Defs.TOOLS[sim.tool_idx] == "sementes" and Defs.CROPS.has(sim.semente_sel):
		nome = "Sementes: " + String(Defs.CROPS[sim.semente_sel].nome)
	var rs: Rect2 = _rect_slot(sim.tool_idx, vp)
	var centro: float = rs.position.x + SLOT * 0.5
	var largura: float = fonte.get_string_size(nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 8).x
	var pos: Vector2 = Vector2(clampf(centro - largura * 0.5, 4.0, vp.x - largura - 4.0), rs.position.y - 9.0)
	barra.draw_string_outline(fonte, pos, nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, 2, Color(0.18, 0.1, 0.06))
	barra.draw_string(fonte, pos, nome, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.99, 0.93, 0.75))
	# energia: calha vertical (painel 9 fatias) + preenchimento
	var rb: Rect2 = Rect2(vp.x - 18, vp.y - 66, 14, 58)
	_caixa(rb, Color(0.8, 0.72, 0.62))
	var f: float = float(sim.energy) / float(sim.energia_max())
	var altura: int = int(round((rb.size.y - 12) * f))
	barra.draw_rect(Rect2(rb.position.x + 4, rb.position.y + rb.size.y - 6 - altura, rb.size.x - 8, altura), Color(0.45, 0.78, 0.3) if f > 0.35 else Color(0.85, 0.35, 0.2))

func slot_em(p: Vector2) -> int:
	var vp: Vector2 = raiz.size
	for i in range(Defs.TOOLS.size()):
		var r: Rect2 = _rect_slot(i, vp)
		if i == sim.tool_idx:
			r.position.y -= 3.0
		if r.has_point(p):
			return i
	return -1

## Um único retorno das ferramentas. Em sequência, o último toque substitui
## o anterior, sem empilhar texto sobre a muda nem ocultar avisos de missão.
func retorno_campo(txt: String) -> void:
	if _fade_campo != null and _fade_campo.is_valid():
		_fade_campo.kill()
	confirmacao.text = txt
	confirmacao.reset_size()
	confirmacao.position = Vector2((raiz.size.x - confirmacao.size.x) * 0.5, raiz.size.y - 88).round()
	confirmacao.modulate.a = 1.0
	confirmacao.visible = true
	_fade_campo = create_tween()
	_fade_campo.tween_property(confirmacao, "modulate:a", 0.0, 0.3).set_delay(0.7)
	_fade_campo.tween_callback(confirmacao.hide)

func aviso(txt: String, p: Vector2) -> void:
	var l: Label = _label(raiz, p, txt)
	var tw: Tween = create_tween()
	tw.tween_property(l, "position:y", p.y - 14.0, 0.9)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.9).set_delay(0.4)
	tw.tween_callback(l.queue_free)

## Lê a rotina em curso. Não dirige o animal nem escreve no save.
func estado_manejo(ctx: Dictionary) -> String:
	if ctx.has("ave") and sim.bando!=null and ctx.ave>=0 and ctx.ave<sim.bando.birds.size():
		var a: Dictionary=sim.bando.birds[ctx.ave]
		return {"descansando":"Dormindo","parada":"Em repouso","andando":"Caminhando"}.get(a.estado,"")
	if ctx.has("zebu") and sim.rebanho!=null:
		for z in sim.rebanho.donos:
			if z.ativo and z.slot==ctx.zebu:
				var rotina: String=sim.rebanho.estado_rotina(z)
				if rotina!="Pasto":
					return rotina
				return "Caminhando" if sim.rebanho.quadro(z)>=0 else "Em repouso"
	return ""

func atualizar(ctx: Dictionary, pos_tela: Vector2) -> void:
	lbl_dia.text = "%s  %s" % [sim.data_texto(), sim.dia_semana()]
	lbl_hora.text = "%s  %s" % [sim.hora_texto(), NOMES_CLIMA.get(sim.clima, "")]
	lbl_ouro.text = "%d moedas" % sim.gold
	var ativas: Array = sim.prog.ativas(sim)
	lbl_obj.text = ("> %s %d/%d" % [ativas[0].titulo, int(ativas[0].atual), int(ativas[0].meta)]) if sim.historia_guiada() and not ativas.is_empty() else ""
	lbl_guia.text = sim.guia.indicar(sim)
	if sim.guia.caderno in ["vola","tovo"] and sim.Circuitos.perto(sim,sim.guia.destino):
		lbl_guia.text="Chegou · Menu para "+sim.guia.caderno.capitalize()
	lbl_guia.visible = not lbl_guia.text.is_empty()
	lbl_obj.visible = not lbl_obj.text.is_empty()
	if String(ctx.get("rotulo", "")) != "":
		rotulo_ctx.visible = true
		rotulo_ctx.text = String(ctx.get("detalhe_hud",ctx.rotulo)) + (" (amanhã: %s)" % NOMES_CLIMA.get(sim.previsao(), "").to_lower() if String(ctx.get("tipo", "")) == "dormir" else "")
		var estado:=estado_manejo(ctx)
		if estado!="":
			rotulo_ctx.text+=" · "+estado
		var custo: int = sim.custo_pesca() if ctx.tipo == "pescar" else sim.custo_energia(ctx.tipo)
		if ctx.ok and custo > 0:
			rotulo_ctx.text += " · %d energia" % custo if sim.energy >= custo else " · descanse"
		rotulo_ctx.self_modulate = Color.WHITE if ctx.ok and sim.energy >= custo else Color(1,0.87,0.66)
		rotulo_ctx.reset_size()
		var w := rotulo_ctx.size.x
		# Ancorar a instrução à barra, não à câmera que pode se deslocar
		# entre o processamento e o desenho. A mira e os pés ficam livres.
		if sim.loc == "fazenda" and (ctx.tipo in ["lavrar","plantar","regar","colher","encher"] or sim.lay.terreno(sim.alvo()) == "f"):
			rotulo_ctx.position = Vector2((raiz.size.x - w) * 0.5, raiz.size.y - 72).round()
		else:
			rotulo_ctx.position = Vector2(clampf(pos_tela.x-w*0.5,2,maxf(2,raiz.size.x-w-2)),maxf(2,pos_tela.y-42)).round()
	else:
		rotulo_ctx.visible = false
	barra.queue_redraw()
