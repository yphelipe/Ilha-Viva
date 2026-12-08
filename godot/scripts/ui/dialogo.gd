extends CanvasLayer
## Dialogo com morador: fala (clima/estacao/amizade), "Presentear" (escolhe item da mochila) e "Despedir". A regra vive na FarmSim/Moradores.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
const Art = preload("res://scripts/art.gd")
signal fechado
var sim: Object
var fonte: Font
var id: String = ""
var caixa: NinePatchRect
var texto: Label
var nome: Label
var opcoes: Control
const LARG: float = 360.0
const RETRATO_X: float = 66.0                # espaco reservado ao retrato (quando o morador tem arte de retrato)
const ALT: float = 92.0

func abrir(s: Object, f: Font, morador: String) -> void:
	sim = s
	fonte = f
	id = morador
	layer = 20
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var arq: String = "sprites/retrato_%s_a" % id
	var tem: bool = ResourceLoader.exists("res://art/%s.png" % arq)    # so Teo tem retrato PixelLab; os demais ficam sem (nada de placeholder)
	var larg: float = LARG + (RETRATO_X if tem else 0.0)
	var dx: float = RETRATO_X if tem else 0.0
	caixa = Estilo.painel(self, Vector2((vp.x - larg) * 0.5, vp.y - ALT - 10).round(), Vector2(larg, ALT))
	if tem:
		var moldura: ColorRect = ColorRect.new()
		moldura.color = Color(0.17, 0.10, 0.06)
		moldura.position = Vector2(9, 10)
		moldura.size = Vector2(54, 70)
		caixa.add_child(moldura)
		var ret: TextureRect = TextureRect.new()
		ret.texture = Art.tex(arq)
		ret.stretch_mode = TextureRect.STRETCH_KEEP
		ret.position = Vector2(11, 14)
		ret.name = "retrato"
		caixa.add_child(ret)
	nome = Estilo.rotulo(caixa, fonte, Vector2(14 + dx, 8), "", Color(1, 0.86, 0.45))
	texto = Estilo.rotulo(caixa, fonte, Vector2(14 + dx, 22), "")
	texto.size = Vector2(larg - 28 - dx, 30)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	opcoes = Control.new()
	opcoes.position = Vector2(12 + dx, ALT - 26)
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
	if id == "teo":
		var p: Dictionary = sim.pedido_ativo()
		var rot: String = "Pedido"
		if not p.is_empty() and int(sim.inv.get(String(p.item), 0)) >= int(p.qtd):
			rot = "Entregar"
		Estilo.botao(opcoes, fonte, Vector2(172, 0), Vector2(80, 18), rot, _pedido, false).name = "pedido"

## Pedido semanal do Teo: mostra o que ele precisa e, com os itens na mochila, entrega pela recompensa.
func _pedido() -> void:
	var p: Dictionary = sim.pedido_ativo()
	if p.is_empty():
		texto.text = "Teo: Por enquanto não preciso de nada. Passe por aqui na semana que vem."
		return
	var nome_item: String = String(Defs.ITENS[String(p.item)].nome).to_lower()
	if int(sim.inv.get(String(p.item), 0)) >= int(p.qtd):
		var r: Dictionary = sim.entregar_pedido()
		if r.ok:
			texto.text = "Teo: Era disso mesmo. Obrigado!   +%d ouro, +%d amizade" % [int(r.ouro), int(r.pontos)]
		else:
			texto.text = "Teo: Hoje não dá."
		_menu_principal()
		return
	texto.text = "Teo: Preciso de %d %s até o dia %d. Pago %d de ouro. (você tem %d)" % [int(p.qtd), nome_item, int(p.prazo), sim.recompensa_pedido(p), int(sim.inv.get(String(p.item), 0))]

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
