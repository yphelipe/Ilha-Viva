extends SceneTree
## Mede o rótulo já diagramado, incluindo o contorno que aparece sobre o painel.
const Historia = preload("res://scripts/ui/historia.gd")
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
var total := 0
var falhas := 0

func _init() -> void:
	call_deferred("rodar")

func conferir(ok: bool, caso: String) -> void:
	total += 1
	if not ok:
		falhas += 1
		push_error(caso)

func verificar(paginas: Array, pular: bool) -> void:
	var h := Historia.new()
	root.add_child(h)
	h.abrir(ThemeDB.fallback_font, paginas, pular)
	var painel := h.contador.get_parent() as NinePatchRect
	for i in paginas.size():
		await process_frame
		var caso := "%s, página %d" % [paginas[i].quem, i + 1]
		var r := h.contador.get_rect().grow(h.contador.get_theme_constant("outline_size"))
		var limite := painel.size.y - painel.patch_margin_bottom
		conferir(h.contador.text == "%d / %d" % [i + 1, paginas.size()], caso + " contador")
		conferir(h.contador.position.x == h.texto.position.x, caso + " alinhamento com a fala")
		conferir(r.end.y <= limite, caso + " borda inferior %s, limite %s" % [r.end.y, limite])
		conferir(r.position.y >= h.texto.get_rect().end.y, caso + " fala")
		conferir(not h.moldura.visible or not r.intersects(h.moldura.get_rect()), caso + " retrato")
		for b in painel.find_children("*", "Button", false, false):
			conferir(not r.intersects(b.get_rect()), caso + " botão " + b.name)
		h.botao.pressed.emit()
	conferir(h.is_queued_for_deletion(), "Última página fecha a história")
	await process_frame

func rodar() -> void:
	root.content_scale_size = Vector2i(480, 270)
	for tamanho in [Vector2i(480, 270), Vector2i(1170, 540)]:
		root.size = tamanho
		await process_frame
		for avatar in ["feminino", "masculino"]:
			var s = Farm.nova_carreira_configurada(Perfis.criar("historia", "classico"))
			s.avatar = avatar
			await verificar(Progresso.paginas_historia(s, "intro"), true)
			await verificar(Progresso.paginas_historia(s, "intro_recuperacao"), true)
		await verificar([{"quem":"Teo", "texto":"Bom dia!"}, {"quem":"Diário", "texto":"A maré baixou."}], false)
	print("RODAPE_HISTORIA_TESTES ", total, " falhas=", falhas)
	quit(1 if falhas else 0)
