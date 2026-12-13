extends SceneTree
## As três linhas do relógio precisam ficar na área lisa da moldura PixelLab.
const HUD = preload("res://scripts/ui/hud.gd")
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const Defs = preload("res://scripts/sim/defs.gd")
var total := 0
var falhas := 0

func _init() -> void:
	call_deferred("rodar")

func conferir(ok: bool, caso: String) -> void:
	total += 1
	if not ok:
		falhas += 1
		push_error(caso)

func relogio(h: HUD) -> void:
	var p := h.painel_relogio as NinePatchRect
	var area := Rect2(Vector2.ZERO, p.size).grow_individual(-p.patch_margin_left, -p.patch_margin_top, -p.patch_margin_right, -p.patch_margin_bottom)
	for l: Label in [h.lbl_dia, h.lbl_hora, h.lbl_ouro]:
		conferir(area.encloses(l.get_rect()), "Moldura sobre %s em %s, área livre %s" % [l.text, l.get_rect(), area])
	var texto := " ".join([h.lbl_dia.text, h.lbl_hora.text, h.lbl_ouro.text])
	for valor in [h.sim.data_texto(), h.sim.dia_semana(), h.sim.hora_texto(), HUD.NOMES_CLIMA[h.sim.clima], str(h.sim.gold)]:
		conferir(texto.contains(valor), "Informação ausente no relógio: " + valor)

func ferramenta(h: HUD, nome: String) -> void:
	var etiqueta := h.lbl_ferramenta
	var r := etiqueta.get_rect()
	var slot := h._rect_slot(h.sim.tool_idx, h.raiz.size)
	conferir(etiqueta.visible and etiqueta.text.contains(nome), "Nome de " + nome)
	conferir(etiqueta.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Etiqueta não recebe toque")
	conferir(etiqueta.get_theme_stylebox("normal") is StyleBoxFlat, "Fundo de leitura sobre o terreno")
	conferir(absf(r.get_center().x - slot.get_center().x) <= 0.5, "Nome centralizado sobre " + nome)
	conferir(h.rotulo_ctx.visible and h.rotulo_ctx.get_rect().end.y < r.position.y, "Instrução separada de " + nome)
	conferir(r.end.y < slot.position.y - 3 and h.slot_em(r.get_center()) == -1, "Nome fora da seleção")
	conferir(h.slot_em(slot.get_center()) == h.sim.tool_idx, "Toque da barra preservado")

func rodar() -> void:
	var s := Farm.nova_carreira_configurada(Perfis.criar("historia", "classico", true))
	var h := HUD.new()
	var tela := SubViewport.new()
	root.add_child(tela)
	tela.add_child(h)
	h.iniciar(s, ThemeDB.fallback_font)
	for largura in [480, 540, 585]:
		tela.size = Vector2i(largura, 270)
		await process_frame
		var centro := Vector2(tela.size) * 0.5
		for dados in [[1, "sol", 250], [28, "nublado", Farm.MAX_OURO], [35, "chuva", 0], [100, "neve", 12000]]:
			s.day = dados[0]
			s.clima = dados[1]
			s.gold = dados[2]
			h.atualizar({}, centro)
			relogio(h)
		var dica := {"tipo":"lavrar", "rotulo":"Preparar o canteiro", "ok":true}
		for i in Defs.TOOLS.size():
			s.tool_idx = i
			if Defs.TOOLS[i] == "sementes":
				for planta in Defs.CROPS:
					s.semente_sel = planta
					h.atualizar(dica, centro)
					ferramenta(h, Defs.CROPS[planta].nome)
			else:
				h.atualizar(dica, centro)
				ferramenta(h, HUD.NOMES_TOOL[Defs.TOOLS[i]])
	tela.free()
	print("HUD_LEITURA checks=", total, " falhas=", falhas)
	quit(0 if falhas == 0 else 1)
