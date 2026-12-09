extends CanvasLayer
## Fogao e bancada da casa: duas abas (Cozinhar = pratos que dao energia/venda e XP de culinaria; Fabricar = insumos: racao caseira, adubo). Tudo passa pela FarmSim.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
signal fechado
var sim: Object
var fonte: Font
var status: Label
var botoes: Dictionary = {}
var aba: String = "cozinhar"
var painel: NinePatchRect
var lista: Control
const LARG: float = 424.0
const PASSO: float = 20.0                    # altura de cada receita
static func linhas() -> int:                 # altura fixa: o maior grupo de receitas define o painel (nada pula ao trocar de aba)
	var n: Dictionary = {}
	for r in Defs.RECEITAS:
		var c: String = String(r.get("cat", "cozinhar"))
		n[c] = int(n.get(c, 0)) + 1
	var m: int = 0
	for c in n.keys():
		m = maxi(m, int(n[c]))
	return m

func abrir(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 20
	Estilo.fundo(self, 0.5)
	var alt: float = 78.0 + PASSO * linhas()
	var vp: Vector2 = get_viewport().get_visible_rect().size
	painel = Estilo.painel(self, ((vp - Vector2(LARG, alt)) * 0.5).round(), Vector2(LARG, alt))
	Estilo.rotulo(painel, fonte, Vector2(14, 10), "Fogão e bancada")
	Estilo.rotulo(painel, fonte, Vector2(205, 25), "Energia e cotação de hoje", Color(1, 0.86, 0.45))
	Estilo.botao(painel, fonte, Vector2(14, 22), Vector2(64, 16), "Cozinhar", func() -> void: _ir("cozinhar"), false).name = "cat_cozinhar"
	Estilo.botao(painel, fonte, Vector2(82, 22), Vector2(64, 16), "Fabricar", func() -> void: _ir("fabricar"), false).name = "cat_fabricar"
	lista = Control.new()
	lista.position = Vector2(0, 42)
	painel.add_child(lista)
	status = Estilo.rotulo(painel, fonte, Vector2(14, alt - 20), "")
	status.size = Vector2(LARG - 80, 16)
	Estilo.botao(painel, fonte, Vector2(LARG - 58, alt - 24), Vector2(46, 18), "Fechar", fechar_menu, false).name = "fechar"
	_ir("cozinhar")

func _ir(cat: String) -> void:
	aba = cat
	for c in lista.get_children():
		lista.remove_child(c)          # sai da arvore na hora: nomes dos botoes novos nao colidem
		c.queue_free()
	botoes.clear()
	var y: float = 0.0
	for r in Defs.RECEITAS:
		if String(r.get("cat", "cozinhar")) != cat:
			continue
		var id: String = String(r.id)
		var ing: Array = []
		for k in r.ing.keys():
			ing.append("%dx %s" % [int(r.ing[k]), String(Defs.ITENS[k].nome)])
		var qtd: String = " (x%d)" % int(r.qtd) if int(r.get("qtd", 1)) > 1 else ""
		Estilo.rotulo(lista, fonte, Vector2(14, y), String(r.rotulo) + qtd)
		Estilo.rotulo(lista, fonte, Vector2(14, y + 9), ", ".join(ing), Color(0.8, 0.74, 0.6))
		if cat == "cozinhar":
			var q: Dictionary = sim.cotacao_receita(id)
			Estilo.rotulo(lista, fonte, Vector2(205, y), "Energia +%d" % int(q.energia), Color(0.75, 0.95, 0.65))
			Estilo.rotulo(lista, fonte, Vector2(205, y + 9), "Prato %d | insumos %d" % [int(q.venda), int(q.insumos)], Color(0.98, 0.93, 0.78))
		botoes[id] = Estilo.botao(lista, fonte, Vector2(LARG - 74, y + 1), Vector2(62, 18), "Cozinhar" if cat == "cozinhar" else "Fabricar", func() -> void: _cozinhar(id), false)
		botoes[id].name = "cozinhar_" + id
		y += PASSO
	_atualiza()

func _cozinhar(id: String) -> void:
	var r: Dictionary = sim.cozinhar(id)
	if r.ok:
		status.text = ("Pronto: %s (+%d energia ao comer)" % [String(Defs.ITENS[id].nome), sim.energia_do_item(id)]) if String(Defs.ITENS[id].tipo) == "prato" else "Fabricado: %s x%d" % [String(Defs.ITENS[id].nome), int(r.qtd)]
	else:
		status.text = {"faltam_ingredientes": "Faltam ingredientes.", "longe_do_fogao": "Só dá para cozinhar em casa."}.get(String(r.motivo), "Não deu.")
	# XP culinaria pode mudar a energia mostrada; reconstruir sem perder a aba.
	_ir(aba)

func _atualiza() -> void:
	for id in botoes.keys():
		botoes[id].disabled = not sim.pode_cozinhar(id)

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
