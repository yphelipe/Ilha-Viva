extends CanvasLayer
## Dialogo com morador: fala (clima/estacao/amizade), "Presentear" (escolhe item da mochila) e "Despedir". A regra vive na FarmSim/Moradores.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
signal fechado
var sim: Object
var fonte: Font
var id: String = ""
var caixa: NinePatchRect
var texto: Label
var nome: Label
var opcoes: Control
const LARG: float = 360.0
const ALT: float = 92.0

func abrir(s: Object, f: Font, morador: String) -> void:
	sim = s
	fonte = f
	id = morador
	layer = 20
	var vp: Vector2 = get_viewport().get_visible_rect().size
	caixa = Estilo.painel(self, Vector2((vp.x - LARG) * 0.5, vp.y - ALT - 10).round(), Vector2(LARG, ALT))
	nome = Estilo.rotulo(caixa, fonte, Vector2(14, 8), "", Color(1, 0.86, 0.45))
	texto = Estilo.rotulo(caixa, fonte, Vector2(14, 22), "")
	texto.size = Vector2(LARG - 28, 30)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	opcoes = Control.new()
	opcoes.position = Vector2(12, ALT - 26)
	caixa.add_child(opcoes)
	var r: Dictionary = sim.conversar_com(id)
	nome.text = "%s  (%s)" % [r.nome, _tier_txt(r.tier)]
	texto.text = String(r.texto) + ("   +%d amizade" % int(r.pontos) if int(r.pontos) > 0 else "")
	_menu_principal()

func _tier_txt(t: String) -> String:
	return {"desconhecido": "desconhecido", "conhecido": "conhecido", "amigo": "amigo", "proximo": "próximo"}.get(t, t)

func _limpa() -> void:
	for c in opcoes.get_children():
		opcoes.remove_child(c)          # sai da arvore na hora: nomes dos novos botoes nao colidem com os antigos
		c.queue_free()

func _menu_principal() -> void:
	_limpa()
	Estilo.botao(opcoes, fonte, Vector2(0, 0), Vector2(80, 18), "Presentear", _menu_presentes, false).name = "presentear"
	Estilo.botao(opcoes, fonte, Vector2(86, 0), Vector2(80, 18), "Despedir", fechar_menu, false).name = "despedir"

func _menu_presentes() -> void:
	_limpa()
	var x: float = 0.0
	var n: int = 0
	for k in sim.inv.keys():
		if int(sim.inv[k]) <= 0 or not Defs.ITENS.has(k) or String(Defs.ITENS[k].tipo) in ["semente", "racao"]:
			continue
		var item: String = k
		Estilo.botao(opcoes, fonte, Vector2(x, 0), Vector2(62, 18), "%s x%d" % [String(Defs.ITENS[k].nome).substr(0, 7), int(sim.inv[k])], func() -> void: _dar(item), false).name = "dar_" + k
		x += 64.0
		n += 1
		if n >= 5:
			break
	if n == 0:
		texto.text = "Você não tem nada para dar."
	Estilo.botao(opcoes, fonte, Vector2(x if n < 5 else 0.0, 0 if n < 5 else 20), Vector2(40, 18), "Voltar", _menu_principal, false).name = "voltar"

func _dar(item: String) -> void:
	var r: Dictionary = sim.presentear(id, item)
	if r.ok:
		texto.text = "%s   (%+d amizade%s)" % [r.texto, int(r.pontos), ", aniversário!" if r.aniversario else ""]
	else:
		texto.text = {"ja_presenteou_hoje": "Já dei um presente hoje. Volte amanhã.", "limite_semanal": "Muitos presentes esta semana.", "sem_item": "Você não tem isso.", "item_invalido": "Isso não serve de presente."}.get(String(r.motivo), "Não deu.")
		texto.text = String(Moradores.DADOS[id].nome) + ": " + texto.text if r.motivo in ["ja_presenteou_hoje", "limite_semanal"] else texto.text
	_menu_principal()

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
