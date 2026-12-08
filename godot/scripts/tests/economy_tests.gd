extends SceneTree
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Caixa = preload("res://scripts/ui/remessa.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
var checks: int = 0
var falhas: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	call_deferred("rodar")

func toque(tela: Node, nome: String) -> void:
	var b = tela.find_child(nome, true, false)
	check(b != null and not b.disabled, "botao acessivel: " + nome)
	if b == null or b.disabled:
		return
	var ev := InputEventScreenTouch.new()
	ev.pressed = true
	ev.index = 0
	b.gui_input.emit(ev)

func abrir(s: Object) -> CanvasLayer:
	var c = Caixa.new()
	root.add_child(c)
	c.abrir(s, ThemeDB.fallback_font)
	return c

func rodar() -> void:
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	s.inv.nabo = 3
	s.inv.ovo = 2
	s.inv.truta = 1
	var original: Dictionary = s.para_dict()
	check(not s.configurar_remessa({"nabo": 1}).ok and s.para_dict() == original, "recusa remessa remota")
	s.pos = FarmSim._centro(Vector2i(12,11))
	s.facing = "cima"
	var base: Dictionary = s.para_dict()
	for plano in [{"nabo":4}, {"nabo":-1}, {"nabo":1.5}, {"nabo":"1"}, {"racao":1}, {"desconhecido":0}, {"nabo":1,"ovo":3}]:
		check(not s.configurar_remessa(plano).ok and s.para_dict() == base, "plano invalido sem efeito parcial: " + str(plano))
	check(s.usar().ok and s.para_dict() == base, "abrir caixa sem efeito")
	var c = abrir(s)
	await process_frame
	toque(c, "mais_nabo")
	toque(c, "tudo_ovo")
	check(s.para_dict() == base and c.plano.nabo == 1 and c.plano.ovo == 2, "rascunho e cotacao sem mutacao")
	check(s.cotar_remessa(c.plano) == 64, "cotacao soma preco dos produtos")
	toque(c, "cancelar")
	await process_frame
	check(s.para_dict() == base, "cancelar preserva tudo")
	c = abrir(s)
	await process_frame
	toque(c, "mais_nabo")
	toque(c, "tudo_ovo")
	toque(c, "confirmar")
	await process_frame
	check(s.inv.nabo == 2 and s.inv.ovo == 0 and s.inv.truta == 1 and s.gold == int(base.ouro), "selecao preserva produtos e nao adianta dinheiro")
	check(s.remessa == {"nabo":1,"ovo":2}, "caixa guarda quantidades selecionadas")
	c = abrir(s)
	await process_frame
	toque(c, "menos_ovo")
	toque(c, "confirmar")
	await process_frame
	check(s.inv.ovo == 1 and s.remessa.ovo == 1, "retirada antes da venda")
	var path := "user://qa_remessa_mm04.json"
	check(s.salvar(path), "salva remessa pendente")
	var l = FarmSim.new()
	check(l.carregar(path) == "" and l.remessa == s.remessa and l.inv == s.inv, "reabre remessa exata")
	var ouro: int = l.gold
	l.dormir(false)
	check(l.gold == ouro + 52 and l.remessa.is_empty(), "recebe apenas a selecao na manha")
	l.dormir(false)
	check(l.gold == ouro + 52, "nao vende duas vezes")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var d: Dictionary = s.para_dict()
	for ruim in [{"ovo":-1},{"racao":1},{"ovo":"2"},{"ovo":1.5}]:
		d.remessa = ruim
		check(FarmSim.validar(d) != "", "save de remessa invalido recusado")
	# Inventário completo: nenhuma categoria fica inacessível por falta de espaço.
	var full = FarmSim.new()
	full.energy = 30
	for id in Defs.ITENS:
		full.inv[id] = 2
	var m = Menu.new()
	root.add_child(m)
	m.abrir(full, ThemeDB.fallback_font, {})
	await process_frame
	check(m.find_child("mochila_seguinte", true, false) == null, "mochila 12x3 comporta o catalogo inteiro sem paginas")
	check(m.find_child("slot_salada", true, false) != null and m.find_child("slot_adubo", true, false) != null, "todas as categorias visiveis na grade")
	toque(m, "slot_salada")
	await process_frame
	check(m.sel_item == "salada" and m.find_child("comer_salada", true, false) != null, "selecionar mostra o botao de comer")
	toque(m, "comer_salada")
	check(full.inv.salada == 1 and m.sel_item == "salada", "comer preserva a selecao")
	m.queue_free()
	await process_frame
	print("ECONOMIA_TESTES checks=", checks, " falhas=", falhas)
	if falhas == 0:
		print("ECONOMIA_TESTES_OK")
	quit(0 if falhas == 0 else 1)
