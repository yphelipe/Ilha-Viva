extends SceneTree
## Usa os gatilhos reais do terreiro, inclusive os dois contextos sem ação.
const HUD = preload("res://scripts/ui/hud.gd")
const Farm = preload("res://scripts/sim/farm_sim.gd")
var falhas := 0
var checks := 0

func _init() -> void:
	call_deferred("rodar")

func conferir(ok: bool, caso: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error(caso)

func verificar(h: HUD, pos: Vector2, nome: String) -> void:
	var ctx: Dictionary = h.sim.contexto()
	h.atualizar(ctx, pos)
	var r := h.rotulo_ctx.get_rect()
	var tela := Rect2(Vector2.ZERO, h.raiz.size)
	conferir(h.rotulo_ctx.visible and h.rotulo_ctx.text.contains(nome), nome)
	conferir(absf(r.get_center().x - tela.get_center().x) <= 0.5, "Centralizar " + nome)
	if pos.y <= tela.get_center().y:
		conferir(r.position.y == tela.end.y - 72, "Faixa do cultivo em " + nome)
	var corpo := Rect2(pos - Vector2(24, 32), Vector2(48, 56))
	var caixas := [r, h.lbl_ferramenta.get_rect(), h._topo]
	if h.confirmacao.visible:
		caixas.append(h.confirmacao.get_rect())
		conferir(h.confirmacao.get_rect().end.y < r.position.y, "Confirmação acima de " + nome)
		conferir(not corpo.intersects(h.confirmacao.get_rect()), "Retorno fora do alvo")
	conferir(not corpo.intersects(r), "Mira e corpo livres em " + nome)
	for i in caixas.size():
		conferir(tela.encloses(caixas[i]), "Fora da tela em " + nome)
		for j in i:
			conferir(not caixas[i].intersects(caixas[j]), "Colisão do HUD em " + nome)

func rodar() -> void:
	for largura in [480, 540, 585]:
		var tela := SubViewport.new()
		tela.size = Vector2i(largura, 270)
		root.add_child(tela)
		var h := HUD.new()
		tela.add_child(h)
		var s := Farm.new()
		h.iniciar(s, ThemeDB.fallback_font)
		await process_frame
		var centro := Vector2(tela.size) * 0.5
		s.tool_idx = 3
		s.pos = Farm._centro(Vector2i(18, 10))
		s.facing = "dir"
		verificar(h, centro, "Abrir porteira")
		s.facing = "cima"
		s.pos = Farm._centro(Vector2i(19, 8))
		s.alimentadas = 0
		verificar(h, centro, "Dar ração")
		conferir(s.usar().ok, "Alimentar")
		h.retorno_campo("Ração · 2 galinhas e 0 pintinhos")
		verificar(h, centro, "Cocho · bando alimentado")
		s.pos = Farm._centro(Vector2i(21, 8))
		verificar(h, centro, "Portinhola")
		s.guia.marcar(s, s.celula(), "Cocho", "Chegou · Mão para cima")
		for y in [150, 151, 155, 182, 198, 225]:
			verificar(h, Vector2(centro.x, y), "Portinhola")
		h.atualizar({}, centro)
		conferir(not h.rotulo_ctx.visible and h.confirmacao.visible, "Sair do alcance preserva o retorno")
		tela.free()
	print("ROTULO_MM40B checks=", checks, " falhas=", falhas)
	quit(0 if falhas == 0 else 1)
