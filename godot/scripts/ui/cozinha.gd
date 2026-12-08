extends CanvasLayer
## Fogao da casa: lista de receitas com ingredientes; cozinhar passa pela FarmSim.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
signal fechado
var sim: Object
var fonte: Font
var status: Label
var botoes: Dictionary = {}
const LARG: float = 280.0

func abrir(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 20
	Estilo.fundo(self, 0.5)
	var alt: float = 54.0 + 26.0 * Defs.RECEITAS.size()
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var np: NinePatchRect = Estilo.painel(self, ((vp - Vector2(LARG, alt)) * 0.5).round(), Vector2(LARG, alt))
	Estilo.rotulo(np, fonte, Vector2(14, 10), "Fogão")
	var y: float = 26.0
	for r in Defs.RECEITAS:
		var id: String = String(r.id)
		var ing: Array = []
		for k in r.ing.keys():
			ing.append("%dx %s" % [int(r.ing[k]), String(Defs.ITENS[k].nome)])
		Estilo.rotulo(np, fonte, Vector2(14, y), String(r.rotulo))
		Estilo.rotulo(np, fonte, Vector2(14, y + 10), ", ".join(ing), Color(0.8, 0.74, 0.6))
		botoes[id] = Estilo.botao(np, fonte, Vector2(LARG - 74, y + 2), Vector2(62, 18), "Cozinhar", func() -> void: _cozinhar(id), false)
		botoes[id].name = "cozinhar_" + id
		y += 26.0
	status = Estilo.rotulo(np, fonte, Vector2(14, y + 2), "")
	Estilo.botao(np, fonte, Vector2(LARG - 58, alt - 24), Vector2(46, 18), "Fechar", fechar_menu, false).name = "fechar"
	_atualiza()

func _cozinhar(id: String) -> void:
	var r: Dictionary = sim.cozinhar(id)
	status.text = ("Pronto: %s (+%d energia ao comer)" % [String(Defs.ITENS[id].nome), sim.energia_do_item(id)]) if r.ok else {"faltam_ingredientes": "Faltam ingredientes.", "longe_do_fogao": "Só dá para cozinhar em casa."}.get(String(r.motivo), "Não deu.")
	_atualiza()

func _atualiza() -> void:
	for id in botoes.keys():
		botoes[id].disabled = not sim.pode_cozinhar(id)

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
