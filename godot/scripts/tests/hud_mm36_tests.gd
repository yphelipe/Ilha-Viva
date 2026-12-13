extends SceneTree
## Geometria com os próprios controles e textos do jogo, em pixels lógicos.
const HUD = preload("res://scripts/ui/hud.gd")
const Toque = preload("res://scripts/ui/touch.gd")
const F = preload("res://scripts/sim/farm_sim.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
var checks := 0
var falhas := 0

func _init() -> void:
	call_deferred("rodar")

func conferir(ok: bool, caso: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("HUD: " + caso)

func conferir_caixas(h: CanvasLayer, t: CanvasLayer) -> void:
	var tela := Rect2(Vector2.ZERO, h.raiz.size)
	var painel: Rect2 = h.painel_relogio.get_rect()
	var caixas := [painel, t.rect_mapa, t.rect_menu]
	for l in [h.lbl_obj, h.lbl_guia, h.rotulo_ctx, h.boletim]:
		if l.visible:
			caixas.append(l.get_rect())
	for i in caixas.size():
		conferir(tela.encloses(caixas[i]), "fora da tela " + str(caixas[i]))
		for j in i:
			conferir(not caixas[i].intersects(caixas[j]), "sobreposição %s / %s" % [caixas[i], caixas[j]])
	var y := 0.0
	for l in [h.lbl_dia, h.lbl_hora, h.lbl_ouro]:
		conferir(Rect2(Vector2.ZERO,painel.size).encloses(l.get_rect()), "rótulo cortado " + l.text)
		conferir(l.position.y >= y, "linhas sobrepostas " + l.text)
		y = l.get_rect().end.y

func medir(tam: Vector2i) -> void:
	var tela := SubViewport.new()
	tela.size = tam
	root.add_child(tela)
	var s := F.nova_carreira_configurada(Perfis.criar("historia","classico",true))
	var h := HUD.new()
	var t := Toque.new()
	tela.add_child(h)
	tela.add_child(t)
	h.iniciar(s,ThemeDB.fallback_font)
	t.iniciar(ThemeDB.fallback_font)
	t._layout()
	var centro := Vector2(tam) * 0.5
	h.atualizar({},centro)
	await process_frame
	conferir(h.raiz.size == Vector2(tam) and t.ctl.size == Vector2(tam), "viewport real " + str(tam))
	conferir(h.lbl_obj.visible and not h.lbl_guia.visible,"objetivo sem guia")
	conferir(t.rect_mapa.size.x >= 26 and t.rect_mapa.size.y >= 19 and t.rect_menu.size.x >= 22 and t.rect_menu.size.y >= 18,"alvos táteis preservados")
	conferir(t.rect_mapa.has_point(Vector2(tam.x - 17,36)) and t.rect_menu.has_point(Vector2(tam.x - 17,15)), "toques anteriores do APK")
	var area := h.painel_relogio.get_rect().get_area() + t.rect_mapa.get_area() + t.rect_menu.get_area()
	print("HUD_TOPO ",tam," area=",area," relogio=",h.painel_relogio.size)
	conferir(area < 118 * 40 + 22 * 18 + 26 * 19, "reduz área coberta na abertura")
	conferir_caixas(h,t)
	s.day = 28
	s.clima = "nublado"
	s.gold = F.MAX_OURO
	s.guia.marcar(s, s.celula(), "Barco de Teo", "Chegou · Mão para cima")
	h.atualizar({},centro)
	conferir(h.lbl_obj.visible and h.lbl_guia.visible and h.lbl_ouro.text.contains(str(F.MAX_OURO)), "todos os valores preservados")
	conferir_caixas(h,t)
	var alto := Vector2(tam.x - 18,41)
	var ctx := {"tipo":"ler","rotulo":"Anotar memória do lugar","ok":true}
	h.atualizar(ctx,alto)
	conferir(h.painel_relogio.position.x == Toque.MARGEM and not h._topo.has_point(alto), "não cobre o jogador no canto")
	conferir_caixas(h,t)
	for i in 3:
		h.atualizar(ctx,alto)
		conferir(h.painel_relogio.position.x == Toque.MARGEM,"lado estável")
	s.carreira = Perfis.criar("vida_livre","classico",true)
	s.gold = 100
	h.atualizar({}, centro)
	conferir(h.painel_relogio.position.x > centro.x and not h.lbl_obj.visible and h.lbl_guia.visible, "só o guia, à direita")
	conferir(h.lbl_guia.position.y == h.painel_relogio.get_rect().end.y + Toque.INTERVALO, "sem linha vazia")
	conferir_caixas(h,t)
	var recados := ["Primavera 3 · Sol", "Janela · colha no vaso 1 e regue o vaso 2.", "Queijo pronto na prensa", "Nova correspondência no Diário"]
	for texto in recados:
		h.recado(texto)
		h.recado(texto)
	for pe in [centro, Vector2(10,36), alto]:
		h.atualizar(ctx,pe)
		h.ler_manha(0.05,pe)
		conferir(h.boletim.visible and h.boletim.text.split("\n").size()==3, "três avisos únicos")
		conferir(not h.boletim.get_rect().intersects(Rect2(pe-Vector2(16,34),Vector2(32,40))), "avisos fora do corpo")
		conferir_caixas(h,t)
	h.ler_manha(HUD.SEGUNDOS_MANHA,alto)
	conferir(h.boletim.visible and h.boletim.text==recados[3], "correio na segunda página")
	h.ler_manha(HUD.SEGUNDOS_MANHA,alto)
	conferir(not h.boletim.visible and h._recados.is_empty(), "fim da leitura libera o canto")
	h.recado("Ontem")
	h.limpar_manha()
	h.recado("Hoje")
	h.ler_manha(0.1,alto)
	conferir(h.boletim.text=="Hoje" and h.boletim.visible, "sem misturar as datas")
	tela.free()

func rodar() -> void:
	for largura in [480,540,585]:
		await medir(Vector2i(largura,270))
	print("HUD_MM36 checks=",checks," falhas=",falhas)
	if falhas == 0:
		print("HUD_MM36_OK")
	quit(0 if falhas == 0 else 1)
