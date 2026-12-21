extends CanvasLayer
## Relógio, objetivos e guia junto dos atalhos. A coluna de informações
## muda de lado quando encobriria o jogador. Os botões permanecem fixos.
const Defs = preload("res://scripts/sim/defs.gd")
const Art = preload("res://scripts/art.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const Toque = preload("res://scripts/ui/touch.gd")
const Mini = preload("res://scripts/ui/minimapa.gd")
const LARGURA_RELOGIO := 74.0
const RECUO_CONTEXTO := 72.0
const PASSO_AVISO := 16.0
var _esquerda := false
var _topo := Rect2()
var _alcance_direito := 0.0
var _farol := Rect2()
var sim: Object
var raiz: Control
var rotulo_ctx: Label
var painel_relogio: Control
var terreno: Texture2D
var minimapa: Control
var _carta: Mini
var lbl_dia: Label
var lbl_hora: Label
var lbl_ouro: Label
var lbl_obj: Label
var lbl_guia: Label
var lbl_ferramenta: Label
var barra: Control
var _estado_barra: Array = []
var confirmacao: Label
var boletim: Label
var leitura: Label
var _placas := {}
var _tempo_placa := 0.0
var _recados := PackedStringArray()
var _pagina := 0
var _tempo_leitura := 0.0
const LINHAS_MANHA := 3
const SEGUNDOS_MANHA := 3.8
var _fade_campo: Tween
var _recusa_alcance := false
var _faixa_superior := false
var _sala_avisos := ""
const SALAS_AVISOS := ["casa","farol","aviario","beneficiamento","padaria","moinho","remendos","teo","secagem","trancado","mercearia",
	"tinturaria","estufim","entreposto","cura","apiario","estufa","celeiro","oficina"]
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
	painel_relogio = _painel(Vector2(4, 4), Vector2(LARGURA_RELOGIO, Toque.ALTURA))
	lbl_dia = _label(painel_relogio, Vector2.ZERO, "")
	lbl_hora = _label(painel_relogio, Vector2.ZERO, "")
	lbl_ouro = _label(painel_relogio, Vector2.ZERO, "")
	lbl_ouro.add_theme_color_override("font_color", Color("ffdf7a"))
	lbl_obj = _label(raiz, Vector2(0, 0), "")
	lbl_guia = _label(raiz,Vector2.ZERO,"")
	lbl_obj.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	lbl_guia.add_theme_color_override("font_color", Color("b9f1d5"))
	rotulo_ctx = _label(raiz, Vector2(0, 0), "")
	lbl_ferramenta = _label(raiz, Vector2.ZERO, "")
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0.11,0.065,0.045,0.90)
	fundo.set_corner_radius_all(2)
	fundo.content_margin_left = 3
	fundo.content_margin_right = 3
	confirmacao = _label(raiz, Vector2.ZERO, "")
	confirmacao.visible = false
	confirmacao.add_theme_color_override("font_color", Color("fff1ae"))
	leitura = _label(raiz, Vector2.ZERO, "")
	leitura.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	leitura.size.x = 300
	leitura.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	leitura.hide()
	for objeto in sim.lay.objects:
		if objeto.get("tipo") == "farol_1712":
			# A torre de 3×5 células fica no limite de rolagem da câmera.
			_farol = Rect2((objeto.x-1)*Defs.TILE,(objeto.y-4)*Defs.TILE,3*Defs.TILE,5*Defs.TILE)
		for g in objeto.get("gatilhos", []):
			if g.get("tipo") == "ler" and not String(g.get("texto","")).is_empty():
				_placas[g.texto] = true
	boletim = _label(raiz, Vector2.ZERO, "")
	boletim.visible = false
	boletim.add_theme_color_override("font_color", Color("fff1ae"))
	for aviso_hud in [rotulo_ctx, lbl_guia, lbl_obj, confirmacao, lbl_ferramenta, boletim, leitura]:
		aviso_hud.add_theme_stylebox_override("normal",fundo)
	lbl_obj.visible = false
	lbl_guia.visible = false
	raiz.resized.connect(_posiciona_relogio)
	_posiciona_relogio()
	rotulo_ctx.visible = false
	barra = Control.new()
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(barra)
	barra.draw.connect(_desenha_barra)
	barra.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.resized.connect(barra.queue_redraw)
	raiz.resized.connect(_posiciona_ferramenta)
	_atualiza_ferramenta()

## Medir só quando o texto muda. Números grandes não podem invadir a
## moldura nem as áreas de toque. A altura das dicas inclui o fundo.
func _texto(l: Label, t: String) -> bool:
	if l.text == t:
		return false
	l.text = t
	l.reset_size()
	l.visible = not t.is_empty()
	return true

func _posiciona_relogio() -> void:
	var painel := painel_relogio as NinePatchRect
	var largura := 0.0
	var altura := 0.0
	for l: Label in [lbl_dia, lbl_hora, lbl_ouro]:
		largura = maxf(largura, l.size.x)
		altura += l.size.y
	# Deixar o contorno lateral do texto no miolo liso da arte de nove fatias.
	largura += painel.patch_margin_left + painel.patch_margin_right + 2
	var tam := Vector2(maxf(LARGURA_RELOGIO, ceilf(largura)), altura + painel.patch_margin_top + painel.patch_margin_bottom)
	painel_relogio.size = tam
	painel_relogio.position = Vector2(Toque.MARGEM if _esquerda else raiz.size.x - Toque.COLUNA - tam.x, Toque.MARGEM).round()
	var y := floorf((tam.y - altura) / 2.0)
	for l: Label in [lbl_dia, lbl_hora, lbl_ouro]:
		l.position = Vector2(floorf((tam.x - l.size.x) / 2.0), y)
		y += l.size.y
	_topo = painel_relogio.get_rect()
	_alcance_direito = tam.x + Toque.COLUNA
	y = _topo.end.y + Toque.INTERVALO
	for l: Label in [lbl_guia, lbl_obj]:
		if not l.visible:
			continue
		l.position = Vector2(Toque.MARGEM if _esquerda else raiz.size.x - Toque.MARGEM - l.size.x, y).round()
		_topo = _topo.merge(l.get_rect())
		_alcance_direito = maxf(_alcance_direito, l.size.x + Toque.MARGEM)
		y += l.size.y + Toque.INTERVALO

func _atualiza_topo(pos_tela: Vector2) -> void:
	var mudou := _texto(lbl_dia, sim.data_texto())
	mudou = _texto(lbl_hora, "%s %s %s" % [sim.dia_semana(), sim.hora_texto(), NOMES_CLIMA.get(sim.clima, "")]) or mudou
	mudou = _texto(lbl_ouro, "%d moedas" % sim.gold) or mudou
	var ativas: Array = sim.prog.ativas(sim, true) if sim.historia_guiada() else []
	var objetivo := "%s %d/%d" % [ativas[0].titulo, int(ativas[0].atual), int(ativas[0].meta)] if not ativas.is_empty() else ""
	mudou = _texto(lbl_obj, objetivo) or mudou
	var guia: String = sim.guia.indicar(sim)
	if sim.guia.caderno in ["vola","tovo"] and sim.Circuitos.perto(sim,sim.guia.destino):
		guia = "Chegou · Menu para " + sim.guia.caderno.capitalize()
	mudou = _texto(lbl_guia, guia) or mudou
	if mudou:
		_posiciona_relogio()
	# Reservar corpo, mira e 1 tile adicional na volta para não oscilar
	# quando o jogador anda junto ao limite da câmera.
	var folga := 16.0 if _esquerda else 0.0
	var esquerda := pos_tela.x > raiz.size.x - _alcance_direito - 24.0 - folga and pos_tela.y < _topo.end.y + 32.0 + folga
	# No extremo da praia o jogador já não está centrado. Liberar a luz
	# e a entrada quando o relógio as cobriria, sem deslocar os botões.
	if not esquerda and _farol.has_area() and sim.loc == "fazenda" and sim.pos.x + raiz.size.x > _farol.position.x:
		var torre := _farol
		torre.position += pos_tela - sim.pos
		var direita := Rect2(raiz.size.x - _alcance_direito, 0, _alcance_direito, _topo.end.y)
		esquerda = torre.intersects(direita.grow(folga))
	if esquerda != _esquerda:
		_esquerda = esquerda
		_posiciona_relogio()
		_posiciona_ferramenta()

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
		var d: Dictionary = {"sel": sel, "icone": Art.tex("sprites/r92_uso_" + Defs.TOOLS[i]), "tecla": str(i + 1)}
		if Defs.MELHORIAS.has(Defs.TOOLS[i]):
			d["nivel"] = sim.prog.nivel_efetivo(Defs.TOOLS[i])
		if Defs.TOOLS[i] == "sementes":
			d["qtd"] = int(sim.inv.get("semente_" + sim.semente_sel, 0))
		Estilo.desenha_slot(barra, fonte, r, d)
	# energia: calha vertical (painel 9 fatias) + preenchimento
	var rb: Rect2 = Rect2(vp.x - 18, vp.y - 66, 14, 58)
	_caixa(rb, Color(0.8, 0.72, 0.62))
	var f: float = float(sim.energy) / float(sim.energia_max())
	var altura: int = int(round((rb.size.y - 12) * f))
	barra.draw_rect(Rect2(rb.position.x + 4, rb.position.y + rb.size.y - 6 - altura, rb.size.x - 8, altura), Color(0.45, 0.78, 0.3) if f > 0.35 else Color(0.85, 0.35, 0.2))

func _atualiza_ferramenta() -> void:
	var id := Defs.TOOLS[sim.tool_idx]
	var nome: String = NOMES_TOOL.get(id, "")
	if id == "sementes" and Defs.CROPS.has(sim.semente_sel):
		nome = "Sementes: " + String(Defs.CROPS[sim.semente_sel].nome)
	if _texto(lbl_ferramenta, nome):
		_posiciona_ferramenta()

func _posiciona_ferramenta() -> void:
	if _sala_avisos!="":
		# A reentrância a oeste do salão fica vazia abaixo da despensa.
		# Nas demais salas há espaço sobre a viga superior.
		var esquerda:=_sala_avisos=="padaria" or not _esquerda
		lbl_ferramenta.position=Vector2(6 if esquerda else _topo.end.x+6,156 if _sala_avisos=="padaria" else 5)
		return
	var slot := _rect_slot(sim.tool_idx, raiz.size)
	var p := Vector2(slot.get_center().x - lbl_ferramenta.size.x * 0.5, slot.position.y - 8 - lbl_ferramenta.size.y)
	lbl_ferramenta.position = p.round()

func _atualiza_minimapa(pe: Vector2) -> void:
	if terreno == null or sim.loc != "fazenda" or not lbl_guia.visible:
		if minimapa != null:
			minimapa.hide()
			_carta.terreno = null
		return
	if minimapa == null:
		_carta = Mini.new()
		minimapa = _painel(Vector2.ZERO, _carta.size + 2 * Mini.BORDA)
		minimapa.add_child(_carta)
		_carta.position = Mini.BORDA
	var relogio := painel_relogio.get_rect()
	var x := relogio.end.x + Toque.INTERVALO if _esquerda else relogio.position.x - minimapa.size.x - Toque.INTERVALO
	minimapa.position = Vector2(x, relogio.position.y)
	var caixa := minimapa.get_rect()
	# Avisos, corpo e célula interativa têm precedência sobre a navegação.
	minimapa.visible = not caixa.intersects(Rect2(pe - Vector2(28, 48), Vector2(56, 76)))
	for l: Label in [rotulo_ctx, confirmacao, leitura, boletim]:
		if l.visible and l.get_rect().grow(2.0).intersects(caixa):
			minimapa.hide()
	if minimapa.visible:
		_carta.atualizar(sim, terreno, lbl_guia.text)

func tocou_mini(p: Vector2) -> bool:
	return minimapa != null and minimapa.is_visible_in_tree() and minimapa.get_global_rect().has_point(p)

func slot_em(p: Vector2) -> int:
	var vp: Vector2 = raiz.size
	for i in range(Defs.TOOLS.size()):
		var r: Rect2 = _rect_slot(i, vp)
		if i == sim.tool_idx:
			r.position.y -= 3.0
		if r.has_point(p):
			return i
	return -1

## A ação e a confirmação ocupam duas linhas estáveis. No limite sul
## da câmera, ambas sobem para liberar o corpo e a célula de interação.
func _posicao_faixa(l: Label) -> Vector2:
	if _sala_avisos=="padaria":
		return Vector2(6,120 if l==confirmacao else 138)
	if _sala_avisos!="":
		var x:=lbl_ferramenta.get_rect().end.x+6
		var fim:float=raiz.size.x-Toque.COLUNA-4 if _esquerda else _topo.position.x-4
		return Vector2(clampf((raiz.size.x-l.size.x)*0.5,x,maxf(x,fim-l.size.x)),4 if l==confirmacao else 20).round()
	var y := raiz.size.y - RECUO_CONTEXTO
	if _faixa_superior:
		y = _topo.end.y + Toque.INTERVALO
		if l == rotulo_ctx:
			y += l.size.y + Toque.INTERVALO
	elif l == confirmacao:
		y -= PASSO_AVISO
	return Vector2((raiz.size.x - l.size.x) * 0.5, y).round()

## Um único retorno das ferramentas. Em sequência, o último toque substitui
## o anterior, sem empilhar texto sobre a muda nem ocultar avisos de missão.
func retorno_campo(txt: String, recusa_alcance := false) -> void:
	if _fade_campo != null and _fade_campo.is_valid():
		_fade_campo.kill()
	_recusa_alcance = recusa_alcance
	confirmacao.text = txt
	confirmacao.reset_size()
	confirmacao.position = _posicao_faixa(confirmacao)
	confirmacao.modulate.a = 1.0
	confirmacao.visible = true
	_fade_campo = create_tween()
	_fade_campo.tween_property(confirmacao, "modulate:a", 0.0, 0.3).set_delay(0.7)
	_fade_campo.tween_callback(confirmacao.hide)

## Nova mira substitui só a recusa da anterior. Confirmações de
## plantio, colheita, pedidos e outras ações mantêm a duração normal.
func limpar_recusa_alcance() -> void:
	if _recusa_alcance:
		confirmacao.hide()
		_recusa_alcance = false

## Cada manhã substitui a anterior. O relógio de leitura avança apenas
## com a partida ativa e as linhas ficam fora da área de interação.
func limpar_manha() -> void:
	fechar_leitura()
	_recados.clear()
	_pagina = 0
	_tempo_leitura = 0.0
	_texto(boletim, "")
	boletim.hide()

func recado(txt: String) -> void:
	if txt.is_empty() or txt in _recados:
		return
	_recados.append(txt)
	if _recados.size() <= _pagina + LINHAS_MANHA:
		_mostrar_pagina()

func _mostrar_pagina() -> void:
	_texto(boletim, "\n".join(_recados.slice(_pagina, _pagina + LINHAS_MANHA)))
	_tempo_leitura = SEGUNDOS_MANHA
	boletim.modulate.a = 1.0

func fechar_leitura() -> void:
	_tempo_placa = 0.0
	leitura.hide()

func ler_manha(dt: float, pe: Vector2) -> void:
	if _tempo_placa > 0:
		# Reservar o lado livre do relógio. O boletim retoma o tempo restante.
		boletim.hide()
		var inicio := _topo.end.x + 6 if _esquerda else 6.0
		var fim := raiz.size.x - Toque.COLUNA - 6 if _esquerda else _topo.position.x - 6
		var largura := minf(300, fim - inicio)
		leitura.size = Vector2(largura, leitura.get_minimum_size().y)
		leitura.position = Vector2((inicio + fim - largura)*0.5, 6).round()
		if leitura.get_rect().intersects(Rect2(pe - Vector2(18, 36), Vector2(36, 48))):
			leitura.position.y = ceilf(pe.y + 14)
		if _sala_avisos=="padaria":
			leitura.size.x=floorf(raiz.size.x*0.5)-82
			leitura.size.y=leitura.get_minimum_size().y
			leitura.position=Vector2(6,114)
		leitura.show()
		if minimapa != null and minimapa.get_rect().intersects(leitura.get_rect()):
			minimapa.hide()
		_tempo_placa = maxf(0, _tempo_placa - dt)
		return
	leitura.hide()
	if _recados.is_empty():
		return
	var corpo := Rect2(pe - Vector2(22, 46), Vector2(44, 70))
	var zona := Rect2(raiz.size.x-Toque.COLUNA, 0, Toque.COLUNA, Toque.ALTURA+Toque.MARGEM)
	var tam := boletim.size
	boletim.visible = false
	for x: float in [4.0, (raiz.size.x-tam.x)/2.0, raiz.size.x-tam.x-Toque.COLUNA-2.0]:
		var caixa := Rect2(Vector2(x, 4).round(), tam)
		if caixa.intersects(_topo.grow(2)) or caixa.intersects(zona) or caixa.intersects(corpo):
			continue
		if rotulo_ctx.visible and caixa.intersects(rotulo_ctx.get_rect().grow(2)):
			continue
		if minimapa != null and minimapa.get_rect().intersects(caixa):
			minimapa.hide()
		boletim.position = caixa.position
		boletim.visible = true
		break
	if not boletim.visible:
		return
	_tempo_leitura -= dt
	boletim.modulate.a = clampf(_tempo_leitura / 0.28, 0.0, 1.0)
	if _tempo_leitura <= 0.0:
		_pagina += LINHAS_MANHA
		if _pagina >= _recados.size():
			limpar_manha()
		else:
			_mostrar_pagina()
			ler_manha(0.0, pe)

func ler_placa(txt: String) -> void:
	leitura.text = txt
	_tempo_placa = maxf(4.0, txt.length()/18.0)

func aviso(txt: String, p: Vector2) -> void:
	# A releitura não traz o prefixo. Reutilizar a faixa, sem empilhar tweens.
	if _placas.has(txt.trim_prefix("Memória anotada · ")):
		ler_placa(txt)
		return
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

## Indicação da célula sob a mira. Não substitui serviços, coleta ou diálogo.
## Os prazos supõem noites com água e descontam só o adubo já aplicado.
func leitura_solo(c: Vector2i, ctx: Dictionary) -> Dictionary:
	if not sim.alvo_agricola(c):
		return ctx
	if c != sim.alvo():
		ctx = sim.contexto_canteiro(c)
	if sim.lay.terreno(c) != "f":
		return ctx
	if not ctx.tipo in ["nada", "lavrar", "plantar", "regar", "colher", "adubar"]:
		return ctx
	var st: Dictionary = sim.soil.get(c, {})
	var linha := ""
	if not st.get("lavrado", false):
		if ctx.tipo == "lavrar" and ctx.ok and sim.Passagens.tem_pedra(sim, c):
			linha = "Lavrar sob a pedra solta"
		elif ctx.tipo != "nada":
			return ctx
		else:
			linha = "Espaço ocupado" if sim.lay.objeto_em(c) != "" else "Prepare com a enxada"
	else:
		var cultura := String(st.cultura)
		var umidade := "úmido" if st.molhado else "seco"
		if cultura.is_empty():
			linha = "Solo preparado · " + umidade
			if ctx.tipo == "plantar":
				var prev: Dictionary = sim.previsao_plantio(ctx.cultura)
				var prazo := "%d noites" % prev.noites if prev.estado == "seguro" else "fim de estação"
				linha = "%s · %s · %s" % [ctx.rotulo, umidade, prazo] if ctx.ok else ctx.rotulo
			elif ctx.tipo != "regar":
				linha += " · use sementes"
		else:
			var dados: Dictionary = Defs.CROPS[cultura]
			var idade := int(st.idade)
			var fase := Defs.estagio_visual(idade, dados.dias)
			var nome := String(dados.nome)
			if fase == 3:
				linha = "%s · %s · %s" % [nome, umidade, "colher com a mão" if ctx.tipo != "colher" else "colher"]
				if ctx.tipo == "colher" and "+10%" in ctx.rotulo:
					linha += " (+10%)"
			else:
				var noites := maxi(1, int(dados.dias) - idade - int(bool(st.get("adubado",false))))
				var prazo := "1 noite" if noites == 1 else "%d noites" % noites
				if not sim.estacao(sim.day + noites) in dados.estacoes:
					prazo = "risco de estação"
				linha = "%s · %s · %s · %s" % [nome, ["semente","broto","crescendo"][fase], umidade, prazo]
				if ctx.tipo == "adubar":
					linha += " · A aduba"
				elif not st.molhado and ctx.tipo != "regar":
					linha += " · regue hoje"
				elif st.get("adubado",false):
					linha += " · adubado"
		if ctx.tipo == "regar":
			linha += " · regar" if ctx.ok else " · regador vazio"
	var aviso := ctx.duplicate()
	aviso.rotulo = linha
	aviso.detalhe_hud = linha
	return aviso

func atualizar(ctx: Dictionary, pos_tela: Vector2) -> void:
	_atualiza_topo(pos_tela)
	var sala:String=sim.loc if sim.loc in SALAS_AVISOS else ""
	if sala!=_sala_avisos:
		_sala_avisos=sala
		_posiciona_ferramenta()
	_atualiza_ferramenta()
	var inicio_avisos := raiz.size.y - RECUO_CONTEXTO - PASSO_AVISO
	_faixa_superior = sim.loc == "fazenda" and pos_tela.y + 2 * Defs.TILE > inicio_avisos
	if confirmacao.visible:
		confirmacao.position = _posicao_faixa(confirmacao)
	# Na Vigia, a resposta entra sozinha e depois dá lugar à próxima
	# ação. A faixa de leitura da placa tem prioridade sobre ambas.
	var vigia:=String(ctx.get("tipo","")).begins_with("vigia_") or String(ctx.get("tipo","")) in ["trama","restinga","florada","bilhete_kanto","falar_kanto","falar_bako","broa","natureza","reparo","fibras","tinturaria","oficio_flores"]
	var ocupado:=(_sala_avisos!="" and (leitura.visible or _tempo_placa>0.0 or confirmacao.visible)) or (vigia and (confirmacao.visible or leitura.visible))
	if String(ctx.get("rotulo", "")) != "" and not ocupado:
		rotulo_ctx.visible = true
		rotulo_ctx.text = String(ctx.get("detalhe_hud",ctx.rotulo)) + (" (amanhã: %s)" % NOMES_CLIMA.get(sim.previsao(), "").to_lower() if String(ctx.get("tipo", "")) == "dormir" else "")
		var estado:=estado_manejo(ctx)
		if estado!="":
			rotulo_ctx.text+=" · "+estado
		var custo: int = sim.custo_pesca() if ctx.tipo == "pescar" else sim.custo_energia(ctx.tipo)
		if ctx.ok and custo > 0:
			rotulo_ctx.text += " · %d energia" % custo if sim.energy >= custo else " · descanse"
		rotulo_ctx.self_modulate = Color.WHITE if ctx.ok and sim.energy >= custo else Color(1,0.87,0.66)
		# Verde do guia para operações disponíveis, dourado para a
		# confirmação. O verbo e o tempo continuam legíveis sem cor.
		var tinta:=Color("b9f1d5") if ctx.tipo=="broa" and ctx.ok else Color(0.98, 0.93, 0.78)
		if rotulo_ctx.get_theme_color("font_color")!=tinta:
			rotulo_ctx.add_theme_color_override("font_color",tinta)
		rotulo_ctx.reset_size()
		var w := rotulo_ctx.size.x
		# O terreiro usa a mesma faixa do cultivo, inclusive quando o
		# cocho cheio ou a portinhola só oferecem uma indicação.
		var perto := Vector2(clampf(pos_tela.x-w*0.5,2,maxf(2,raiz.size.x-w-2)),maxf(2,pos_tela.y-42)).round()
		var aviso := Rect2(perto, rotulo_ctx.size)
		var atalhos := Rect2(raiz.size.x - Toque.COLUNA, Toque.MARGEM, Toque.COLUNA, Toque.ALTURA)
		if sim.loc=="aviario" or _sala_avisos!="" or ctx.get("faixa",false) or ctx.tipo in ["bilhete_kanto","falar_kanto","falar_bako","broa","natureza","reparo","fibras","tinturaria","oficio_flores"] or sim.loc == "fazenda" or aviso.intersects(_topo.grow(2.0)) or aviso.intersects(atalhos):
			rotulo_ctx.position = _posicao_faixa(rotulo_ctx)
		else:
			rotulo_ctx.position = perto
	else:
		rotulo_ctx.visible = false
	_atualiza_minimapa(pos_tela)
	# Posição e relógio mudam na marcha. Os sete slots e a calha de
	# energia conservam os comandos de desenho até o conteúdo mudar.
	var estado_barra := [sim.tool_idx, sim.energy, sim.energia_max(), sim.semente_sel,
		int(sim.inv.get("semente_" + sim.semente_sel, 0))]
	for ferramenta in Defs.TOOLS:
		if Defs.MELHORIAS.has(ferramenta):
			estado_barra.append(sim.prog.nivel_efetivo(ferramenta))
	if _estado_barra != estado_barra:
		_estado_barra = estado_barra
		barra.queue_redraw()
