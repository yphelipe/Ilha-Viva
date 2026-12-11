extends CanvasLayer
## Fogao e bancada da casa: duas abas (Cozinhar = pratos que dao energia/venda e XP de culinaria; Fabricar = insumos: racao caseira, adubo). Tudo passa pela FarmSim.
const Defs = preload("res://scripts/sim/defs.gd")
const Receitas = preload("res://scripts/sim/receitas.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
signal fechado
var sim: Object
var fonte: Font
var status: Label
var botoes: Dictionary = {}
var aba: String = "cozinhar"
var painel: NinePatchRect
var lista: Control
var lotes: int = 1
var usar_despensa: bool = false
var botao_lotes: Button
var botao_despensa: Button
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
	var alt: float = 100.0 + PASSO * linhas()
	var vp: Vector2 = get_viewport().get_visible_rect().size
	painel = Estilo.painel(self, ((vp - Vector2(LARG, alt)) * 0.5).round(), Vector2(LARG, alt))
	Estilo.rotulo(painel, fonte, Vector2(14, 10), "Fogão e bancada")
	Estilo.rotulo(painel, fonte, Vector2(205, 25), "Energia e venda simulada", Color(1, 0.86, 0.45))
	Estilo.botao(painel, fonte, Vector2(14, 22), Vector2(64, 16), "Cozinhar", func() -> void: _ir("cozinhar"), false).name = "cat_cozinhar"
	Estilo.botao(painel, fonte, Vector2(82, 22), Vector2(64, 16), "Fabricar", func() -> void: _ir("fabricar"), false).name = "cat_fabricar"
	if not sim.carreira.is_empty():
		Estilo.botao(painel, fonte, Vector2(150,22), Vector2(51,16), "Técnicas", func() -> void: _ir("variantes"), false).name = "cat_variantes"
	botao_lotes = Estilo.botao(painel, fonte, Vector2(14,42), Vector2(100,18), "Lotes: 1", _alternar_lotes, false)
	botao_lotes.name = "cozinha_lotes"
	botao_despensa = Estilo.botao(painel, fonte, Vector2(120,42), Vector2(140,18), "Despensa: não", _alternar_despensa, false)
	botao_despensa.name = "cozinha_despensa"
	Estilo.rotulo(painel, fonte, Vector2(267,46), "Mochila primeiro")
	lista = Control.new()
	lista.position = Vector2(0, 64)
	painel.add_child(lista)
	status = Estilo.rotulo(painel, fonte, Vector2(14, alt - 20), "")
	status.size = Vector2(LARG - 80, 16)
	Estilo.botao(painel, fonte, Vector2(LARG - 58, alt - 24), Vector2(46, 18), "Fechar", fechar_menu, false).name = "fechar"
	_ir("cozinhar")

func _alternar_lotes() -> void:
	var opcoes: Array = [1,5,10,20]
	lotes = int(opcoes[(opcoes.find(lotes)+1) % opcoes.size()])
	botao_lotes.text = "Lotes: %d" % lotes
	_ir(aba)

func _alternar_despensa() -> void:
	usar_despensa = not usar_despensa
	botao_despensa.text = "Despensa: sim" if usar_despensa else "Despensa: não"
	_ir(aba)

func _ir(cat: String) -> void:
	aba = cat
	for c in lista.get_children():
		lista.remove_child(c)          # sai da arvore na hora: nomes dos botoes novos nao colidem
		c.queue_free()
	botoes.clear()
	var y: float = 0.0
	var catalogo: Array = Receitas.variantes() if cat == "variantes" else Defs.RECEITAS
	for r in catalogo:
		var tipo: String = String(r.get("cat","cozinhar"))
		if cat != "variantes" and tipo != cat:
			continue
		var id: String = String(r.id)
		var ing: Array = []
		for k in r.ing.keys():
			ing.append("%dx %s" % [int(r.ing[k]) * lotes, String(Defs.ITENS[k].nome)])
		var plano: Dictionary = sim.plano_receita(id,lotes,usar_despensa)
		var quantidade: int = int(plano.get("qtd",1))
		var qtd: String = " (x%d)" % quantidade if quantidade > 1 else ""
		Estilo.rotulo(lista, fonte, Vector2(14, y), String(r.rotulo) + qtd)
		var bloqueada: bool = plano.get("motivo","") == "receita_bloqueada"
		var detalhe: String = String(r.get("dica","")) if bloqueada else ", ".join(ing)
		var ing_label: Label = Estilo.rotulo(lista, fonte, Vector2(14, y + 9), detalhe, Color(0.8,0.74,0.6) if bool(plano.ok) else Color(1.0,0.65,0.55))
		ing_label.size.x = 187
		ing_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		if tipo == "cozinhar":
			var q: Dictionary = sim.cotacao_receita(id,lotes)
			Estilo.rotulo(lista, fonte, Vector2(205, y), "Energia +%d" % int(q.energia), Color(0.75, 0.95, 0.65))
			Estilo.rotulo(lista, fonte, Vector2(205, y + 9), "Prato %d | insumos %d" % [int(q.venda), int(q.insumos)], Color(0.98, 0.93, 0.78))
		var acao: String = "Cozinhar" if tipo == "cozinhar" else "Fabricar"
		if lotes > 1:
			acao = "Fazer x%d" % lotes
		if bloqueada:
			acao = "Aprender"
		botoes[id] = Estilo.botao(lista, fonte, Vector2(LARG - 74, y + 1), Vector2(62, 18), acao, func() -> void: _cozinhar(id), false)
		botoes[id].tooltip_text = "Disponível: até %d lote(s)" % int(plano.get("maximo",0))
		botoes[id].name = "cozinhar_" + id
		y += PASSO
	_atualiza()

func _cozinhar(id: String) -> void:
	var r: Dictionary = sim.cozinhar(id,lotes,usar_despensa)
	if r.ok:
		var saida: String = String(r.saida)
		status.text = ("Pronto: %s (+%d energia ao comer)" % [String(Defs.ITENS[saida].nome), sim.energia_do_item(saida)]) if String(Defs.ITENS[saida].tipo) == "prato" else "Fabricado: %s x%d" % [String(Defs.ITENS[saida].nome), int(r.qtd)]
		if lotes > 1:
			status.text = "Produzido: %s x%d" % [String(Defs.ITENS[saida].nome), int(r.qtd)]
		if not r.get("despensa",{}).is_empty():
			status.text += " | Usou despensa"
	else:
		status.text = {"faltam_ingredientes": "Faltam ingredientes.", "longe_do_fogao": "Só dá para cozinhar em casa, junto ao fogão para lotes e despensa.", "limite_quantidade":"Mochila cheia para essa produção.", "receita_bloqueada":"Aprenda esta técnica primeiro."}.get(String(r.motivo), "Não deu.")
	# XP culinaria pode mudar a energia mostrada; reconstruir sem perder a aba.
	_ir(aba)

func _atualiza() -> void:
	for id in botoes.keys():
		botoes[id].disabled = not sim.pode_cozinhar(id,lotes,usar_despensa)

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
