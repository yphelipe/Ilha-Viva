extends CanvasLayer
## Fogao e bancada da casa: duas abas (Cozinhar = pratos que dao energia/venda e XP de culinaria; Fabricar = insumos: racao caseira, adubo). Tudo passa pela FarmSim.
const Defs = preload("res://scripts/sim/defs.gd")
const Receitas = preload("res://scripts/sim/receitas.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const ItensUi = preload("res://scripts/ui/itens_ui.gd")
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
const POR_PAG: int = 6
const ALT: float = 240.0
var pagina: int = 0
var anterior: Button
var seguinte: Button
var contador: Label
var flex_id: String = ""
var flex_plano: Dictionary = {}

# Mantém contrato de consulta do tamanho da área visível.
static func linhas() -> int:
	return POR_PAG

func abrir(s: Object, f: Font) -> void:
	sim = s
	fonte = f
	layer = 20
	Estilo.fundo(self, 0.5)
	var alt: float = ALT
	var vp: Vector2 = get_viewport().get_visible_rect().size
	painel = Estilo.painel(self, ((vp - Vector2(LARG, alt)) * 0.5).round(), Vector2(LARG, alt))
	var nivel: int = sim.prog.nivel_mel("cozinha")
	var titulo := "Fogão e bancada"
	if nivel > 0:
		titulo = "%s   ·   pratos +%d%%" % [Defs.MELHORIAS.cozinha.niveis[nivel].nome,sim.prog.bonus_prato()]
		if sim.prog.extra_fabricacao(): titulo += "   ·   fabricação +1"
	Estilo.rotulo(painel, fonte, Vector2(14, 10), titulo)
	Estilo.rotulo(painel, fonte, Vector2(205, 25), "Energia e venda simulada", Color(1, 0.86, 0.45))
	Estilo.botao(painel, fonte, Vector2(14, 22), Vector2(64, 16), "Cozinhar", func() -> void: _trocar_aba("cozinhar"), false).name = "cat_cozinhar"
	Estilo.botao(painel, fonte, Vector2(82, 22), Vector2(64, 16), "Fabricar", func() -> void: _trocar_aba("fabricar"), false).name = "cat_fabricar"
	if not sim.carreira.is_empty():
		Estilo.botao(painel, fonte, Vector2(150,22), Vector2(51,16), "Técnicas", func() -> void: _trocar_aba("variantes"), false).name = "cat_variantes"
	botao_lotes = Estilo.botao(painel, fonte, Vector2(14,42), Vector2(100,18), "Lotes: 1", _alternar_lotes, false)
	botao_lotes.name = "cozinha_lotes"
	botao_despensa = Estilo.botao(painel, fonte, Vector2(120,42), Vector2(140,18), "Despensa: não", _alternar_despensa, false)
	botao_despensa.name = "cozinha_despensa"
	Estilo.rotulo(painel, fonte, Vector2(267,46), "Mochila primeiro")
	lista = Control.new()
	lista.position = Vector2(0, 64)
	painel.add_child(lista)
	anterior = Estilo.botao(painel, fonte, Vector2(14, 188), Vector2(76, 18), "Anterior", func() -> void: _mudar_pagina(-1), false)
	anterior.name = "receitas_anterior"
	seguinte = Estilo.botao(painel, fonte, Vector2(334, 188), Vector2(76, 18), "Próxima", func() -> void: _mudar_pagina(1), false)
	seguinte.name = "receitas_seguinte"
	contador = Estilo.rotulo(painel, fonte, Vector2(180, 192), "")
	contador.name = "receitas_contador"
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

func _trocar_aba(cat: String) -> void:
	pagina = 0
	status.text = ""
	_ir(cat)

func _mudar_pagina(delta: int) -> void:
	pagina += delta
	status.text = ""
	_ir(aba)

func _ir(cat: String) -> void:
	flex_id = ""
	flex_plano = {}
	if cat != aba:
		pagina = 0
	aba = cat
	for c in lista.get_children():
		lista.remove_child(c)          # sai da arvore na hora: nomes dos botoes novos nao colidem
		c.queue_free()
	botoes.clear()
	var y: float = 0.0
	var catalogo: Array = Receitas.variantes() if cat == "variantes" else Defs.RECEITAS
	var elegiveis: Array = []
	for r in catalogo:
		if cat == "variantes" or String(r.get("cat", "cozinhar")) == cat:
			elegiveis.append(r)
	var recorte: Dictionary = ItensUi.recorte_pagina(elegiveis, pagina, POR_PAG)
	pagina = int(recorte.pagina)
	anterior.disabled = pagina == 0
	seguinte.disabled = pagina + 1 >= int(recorte.total)
	contador.text = "%d / %d" % [pagina + 1, int(recorte.total)]
	for r in recorte.ids:
		var tipo: String = String(r.get("cat", "cozinhar"))
		var id: String = String(r.id)
		var ing: Array = []
		for k in r.ing.keys():
			ing.append("%dx %s" % [int(r.ing[k]) * lotes, String(Defs.ITENS[k].nome)])
		var flex: bool = not r.get("grupos",[]).is_empty()
		for grupo in r.get("grupos",[]):
			ing.append("%dx %s" % [int(grupo.qtd)*lotes,grupo.nome])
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
			var q: Dictionary = sim.cotacao_receita(id,lotes,usar_despensa)
			Estilo.rotulo(lista, fonte, Vector2(205, y), "Energia +%d" % int(q.energia), Color(0.75, 0.95, 0.65))
			var valor: String = "Prato %d | insumos %d" % [int(q.venda),int(q.insumos)] if q.get("cotavel",true) else "Prato %d | faltam insumos" % int(q.venda)
			Estilo.rotulo(lista, fonte, Vector2(205, y + 9), valor, Color(0.98, 0.93, 0.78))
		var acao: String = "Cozinhar" if tipo == "cozinhar" else "Fabricar"
		if lotes > 1:
			acao = "Fazer x%d" % lotes
		if bloqueada:
			acao = "Aprender"
		if flex:
			acao = "Ver preparo"
		botoes[id] = Estilo.botao(lista, fonte, Vector2(LARG - 74, y + 1), Vector2(62, 18), acao, func() -> void: _cozinhar(id), false, true)
		botoes[id].tooltip_text = "Disponível: até %d lote(s)" % int(plano.get("maximo",0))
		botoes[id].name = "cozinhar_" + id
		y += PASSO
	_atualiza()

## Receitas flexíveis sempre exibem o débito exato antes de confirmar.
## A consulta não reserva itens; o plano é refeito e comparado no segundo toque.
func _mostrar_flex(id: String) -> void:
	var r: Dictionary = Receitas.receita(id)
	if r.is_empty() or r.get("grupos",[]).is_empty():
		return
	flex_id = id
	flex_plano = sim.plano_receita(id,lotes,usar_despensa)
	for c in lista.get_children():
		lista.remove_child(c)
		c.queue_free()
	botoes.clear()
	anterior.disabled = true
	seguinte.disabled = true
	contador.text = "Preparo"
	var ouro := Color(1,0.86,0.45)
	var verde := Color(0.73,0.94,0.84)
	Estilo.rotulo(lista,fonte,Vector2(14,0),String(r.rotulo)+" · "+str(lotes)+" lote(s)",ouro)
	var origem := "Mochila e depois despensa" if usar_despensa else "Só mochila"
	Estilo.rotulo(lista,fonte,Vector2(14,12),origem+" · Uso automático na ordem abaixo")
	var papeis: Dictionary = {}
	for item in r.ing:
		papeis[item] = "Fixo ×%d" % (int(r.ing[item])*lotes)
	for grupo in r.grupos:
		for item in grupo.opcoes:
			papeis[item] = "%s · %d no total" % [grupo.nome,int(grupo.qtd)*lotes]
	var ids: Array = r.ing.keys()
	for g in r.grupos:
		ids.append_array(g.opcoes)
	var y: int = 26
	for item in ids:
		var m: int = int(flex_plano.get("mochila",{}).get(item,0))
		var d: int = int(flex_plano.get("despensa",{}).get(item,0))
		var cor := verde if m+d>0 else Color(0.8,0.74,0.6)
		Estilo.rotulo(lista,fonte,Vector2(14,y),papeis[item],cor)
		Estilo.rotulo(lista,fonte,Vector2(146,y),Defs.ITENS[item].nome,cor)
		var uso := "%d da mochila" % m
		if usar_despensa:
			uso += " + %d da despensa" % d
		Estilo.rotulo(lista,fonte,Vector2(246,y),uso if m+d>0 else "Sem consumo",cor)
		y+=12
	var msg: String = "Rende %d × %s" % [int(flex_plano.get("qtd",0)),Defs.ITENS[r.saida].nome]
	if not flex_plano.ok:
		match String(flex_plano.motivo):
			"receita_bloqueada": msg = "Requer "+String(r.dica)
			"faltam_ingredientes": 
				var faltas := PackedStringArray()
				for k in flex_plano.faltam:
					var nome_falta: String = String(Defs.ITENS[k].nome) if Defs.ITENS.has(k) else String(r.grupos[int(String(k).trim_prefix("grupo_"))].nome)
					faltas.append("%d %s" % [int(flex_plano.faltam[k]),nome_falta])
				msg = "Faltam "+", ".join(faltas)
			"limite_quantidade": msg = "Libere espaço na mochila."
			_: msg = "Aproxime-se do fogão."
	var l: Label = Estilo.rotulo(lista,fonte,Vector2(14,88),msg,verde if flex_plano.ok else Color(1,0.65,0.55))
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size.x = 396
	Estilo.botao(lista,fonte,Vector2(14,101),Vector2(112,18),"Voltar",func() -> void: _ir(aba),false,true).name = "flex_voltar"
	var bt: Button = Estilo.botao(lista,fonte,Vector2(258,101),Vector2(152,18),"Confirmar produção",_confirmar_flex,false,true)
	bt.name = "flex_confirmar"
	bt.disabled = not flex_plano.ok

func _confirmar_flex() -> void:
	if flex_id=="":
		return
	var p: Dictionary = sim.plano_receita(flex_id,lotes,usar_despensa)
	if not p.ok or p!=flex_plano:
		_mostrar_flex(flex_id)
		status.text = "Estoque ou plano mudou. Confira de novo."
		return
	_produzir(flex_id)

func _cozinhar(id: String) -> void:
	if not Receitas.receita(id).get("grupos",[]).is_empty():
		_mostrar_flex(id)
		return
	_produzir(id)

func _produzir(id: String) -> void:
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
		# Mesmo bloqueada, a técnica flexível permite consultar alternativas e faltas.
		botoes[id].disabled = Receitas.receita(String(id)).get("grupos",[]).is_empty() and not sim.pode_cozinhar(id,lotes,usar_despensa)

func fechar_menu() -> void:
	fechado.emit()
	queue_free()
