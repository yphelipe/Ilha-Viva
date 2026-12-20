extends CanvasLayer
## Catalogo da estrada (placa): compra paga na hora, entrega na manha seguinte. Lista dinamica (`sim.catalogo()`): itens fixos + proximo degrau das melhorias.
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const ItensUi = preload("res://scripts/ui/itens_ui.gd")
const Art = preload("res://scripts/art.gd")
signal fechado
signal comprado
var sim: Object
var salvar_animal: Callable
var _oferta: Dictionary = {}
const Previa = preload("res://scripts/ui/previa_animal.gd")
const DOURADO := Color(1.0,0.87,0.47)
const CLARO := Color(1.0,0.96,0.83)
const ALERTA := Color(1.0,0.77,0.53)
const VERDE := Color(0.77,1.0,0.73)
var fonte: Font
var status: Label
var ouro: Label
var botoes: Array = []
var painel: NinePatchRect
var entradas: Array = []
var pagina: int = 0
var modo: String = "geral"
const POR_PAG: int = 5                       # MM17: 5 linhas de 36 px (icone PixelLab 32x32 inteiro, sem sigla): o painel cabe nos 270 px de altura
const LINHA: float = 36.0
const LARG: float = 340.0
const SIGLAS_EXTRA := {"galinha": "Gal", "ampliacao": "Amp", "mel_vara": "Var", "mel_casa": "Cas", "mel_vigor": "Vig", "mel_lagoa": "Lag", "mel_cozinha": "Coz"}

func abrir(s: Object, f: Font, servico: String = "geral") -> void:
	sim = s
	fonte = f
	modo = servico
	layer = 20
	Estilo.fundo(self, 0.45)
	_monta({"mercearia": "Animais chegam amanhã.", "oficina": "Obras: entrega na manhã seguinte.", "teo": "Equipamento de pesca: entrega na manhã seguinte."}.get(modo, "Entrega na manhã seguinte."))
	Estilo.entrada(painel)

## Lista, prévia e recibo ocupam o mesmo painel. Cada troca invalida os botões anteriores.
func _painel(tam: Vector2) -> void:
	if painel != null:
		remove_child(painel)
		painel.queue_free()
	var vp := get_viewport().get_visible_rect().size
	painel = Estilo.painel(self, ((vp-tam)*0.5).round(),tam)
	botoes.clear()

func _tem_orcamento(id: String) -> bool:
	return id in sim.REFORMAS or id=="ampliacao" or (modo=="oficina" and id.begins_with("mel_"))

func _monta(msg: String) -> void:
	_oferta = {}
	entradas = sim.catalogo_oficina() if modo == "oficina" else sim.catalogo_teo() if modo == "teo" else (sim.catalogo_mercearia() if modo == "mercearia" else sim.catalogo())
	var paginas: int = maxi(1, ceili(float(entradas.size()) / POR_PAG))
	pagina = clampi(pagina, 0, paginas - 1)
	var todas: Array = entradas
	entradas = todas.slice(pagina * POR_PAG, (pagina + 1) * POR_PAG)
	var alt: float = 48.0 + LINHA * entradas.size() + 26.0
	_painel(Vector2(LARG, alt))
	var titulo: String = {"oficina": "Encomendas de Bento", "mercearia": "Mercearia da Lúcia", "teo": "Equipamento do Teo"}.get(modo, "Catálogo da estrada")
	Estilo.rotulo(painel, fonte, Vector2(14, 10), titulo)
	ouro = Estilo.rotulo(painel, fonte, Vector2(LARG - 84, 10), "", Color(1, 0.86, 0.45))
	var y: float = 26.0
	for e in entradas:
		var id: String = String(e.id)
		var tile: Button = Estilo.slot(painel, fonte, Vector2(12, y), Vector2(Estilo.SLOT_ITEM, Estilo.SLOT_ITEM), "tile_" + id, _consultar.bind(id))
		tile.disabled = id not in sim.ENCOMENDAS_MERCEARIA and not _tem_orcamento(id) and not id.begins_with("semente_")
		tile.mostrar(_dados_tile(e))
		var b: Button = Estilo.botao(painel, fonte, Vector2(48, y + 4), Vector2(LARG - 60, 24), String(e.rotulo), func() -> void: _comprar(id), true, true)
		b.name = "item_" + id
		if e.has("estoque_restante"):
			var restantes: int = int(e.estoque_restante)
			b.text = "%s (%d lotes)" % [String(e.rotulo), restantes] if restantes > 0 else "%s (esgotado)" % String(e.rotulo)
		if id.begins_with("semente_"):
			var lote: Dictionary = sim.lote_sementes(id,modo=="mercearia")
			if not lote.is_empty():
				b.text = "%s ×%d   ·   %s" % [lote.nome,e.qtd,lote.safra]
				if lote.estado!="seguro":
					b.add_theme_color_override("font_color",ALERTA)
		if e.has("bloqueio_rotulo"):
			b.text = "Zebu: " + String(e.bloqueio_rotulo) if id == "zebu" else String(e.bloqueio_rotulo)
		if _tem_orcamento(id):
			var obra: Dictionary = sim.previa_reforma(id,modo)
			b.text = "%s   ·   Ver custo" % obra.nome
		if id in sim.ENCOMENDAS_MERCEARIA:
			var ficha: Dictionary = sim.previa_animal(id)
			var pista := "Ver abrigo"
			if ficha.capacidade == 0:
				pista = "Requer celeiro"
			elif ficha.vagas == 0:
				pista = "Sem vaga"
			elif ficha.falta > 0:
				pista = "Falta 1" if ficha.falta == 1 else "Faltam %d" % ficha.falta
			elif ficha.pendentes > 0:
				pista = "%d a caminho" % ficha.pendentes
			b.text = "%s   ·   %s" % [ficha.nome, pista]
		var preco: Label = Estilo.rotulo(b, fonte, Vector2(LARG - 60 - 46, 7), "%d" % int(e.preco), Color(1, 0.86, 0.45))
		preco.name = "preco"
		preco.visible = int(e.preco) > 0 or not e.has("servico")      # retirada/prazo nao mostram "0"
		preco.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		preco.size = Vector2(40, 10)
		botoes.append(b)
		y += LINHA
	if modo in ["mercearia","geral"] and msg in ["","Animais chegam amanhã.","Entrega na manhã seguinte."]:
		for entrada in entradas:
			if String(entrada.id).begins_with("semente_"):
				msg = ("Balcão hoje · " if modo=="mercearia" else "Entrega amanhã · ") + Defs.ESTACOES[sim.estacao()] + "\nToque no saco para ver"
				break
	status = Estilo.rotulo(painel, fonte, Vector2(14, y + 4), msg)
	status.size = Vector2(LARG - 230 if paginas > 1 else LARG - 100, 20)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Estilo.botao(painel, fonte, Vector2(LARG - 56, alt - 24), Vector2(44, 16), "Fechar", fechar_menu, false).name = "fechar"
	if paginas > 1:
		var ant: Button = Estilo.botao(painel, fonte, Vector2(LARG - 216, alt - 24), Vector2(50, 16), "Anterior", func() -> void: _pag(-1), false, true)
		ant.name = "anterior"
		ant.disabled = pagina == 0
		Estilo.rotulo(painel, fonte, Vector2(LARG - 160, alt - 21), "%d/%d" % [pagina + 1, paginas])
		var seg: Button = Estilo.botao(painel, fonte, Vector2(LARG - 130, alt - 24), Vector2(60, 16), "Próxima", func() -> void: _pag(1), false, true)
		seg.name = "seguinte"
		seg.disabled = pagina + 1 >= paginas
	_atualiza()
	_marcar_botoes()

func _pag(d: int) -> void:
	pagina += d
	_monta("")

func _consultar(id: String) -> void:
	# A ficha só abre após o slot concluir o toque. O ícone nunca confirma.
	if id.begins_with("semente_"):
		_sementes.call_deferred(id)
	elif id in sim.ENCOMENDAS_MERCEARIA and _oferta.is_empty():
		_ficha.call_deferred(id)
	elif _tem_orcamento(id) and _oferta.is_empty():
		_reforma.call_deferred(id)

func _sementes(id:String):
	# O ícone consulta. Só o botão de compra do balcão faz o pedido.
	if not is_inside_tree() or not painel.has_node("tile_"+id):return
	for e in entradas:
		if e.id!=id:continue
		var imediato := modo=="mercearia"
		var lote:Dictionary=sim.lote_sementes(id,imediato)
		if lote.is_empty():return
		var plano:Dictionary=sim.janela_semente(id,imediato)
		var saldo:=int(sim.gold)-int(e.preco)
		_painel(Vector2(330,200))
		var texto := [
			"%s ×%d   ·   %s"%[lote.nome,e.qtd,"Retire hoje" if imediato else "Entrega amanhã"],
			"Na mochila   %d   ·   A caminho   %d"%[sim.inv.get(id,0),sim.entregas.get(id,0)],
			"Preço   %d   ·   Saldo   %d   ·   %s"%[e.preco,sim.gold,("Sobram %d"%saldo if saldo>=0 else "Faltam %d"%(-saldo))],
			"Campo   ·   %d noites com rega diária"%plano.dias,
			"Plante de %s até %s"%[plano.inicio,plano.fim],
			"Primeira colheita possível   ·   %s"%plano.colheita,
			"Pode plantar ao receber." if lote.estado=="seguro" else "Guarde até a próxima janela de plantio."
		]
		for i in texto.size():
			Estilo.rotulo(painel,fonte,Vector2(16,13+i*20),texto[i],DOURADO if i in [0,5] else CLARO)
		Estilo.botao(painel,fonte,Vector2(16,157),Vector2(140,29),"Voltar à lista",_monta.bind(""),false,true).name="voltar_semente"
		return

func _dados_tile(e: Dictionary) -> Dictionary:
	var id: String = String(e.id)
	if Defs.ITENS.has(id):
		return ItensUi.dados_slot(id, -1, false, Estilo.SLOT_ITEM)
	var ferr: String = String(e.get("icone_de", e.get("melhoria", "")))      # servico do Bento (pedido/retirada/prazo) usa o icone da ferramenta
	if ferr != "" and Art.existe("ui/icone_" + ferr):
		var ic: Texture2D = Art.tex("ui/icone_" + ferr)
		if Estilo.cabe_icone(ic, Vector2(Estilo.SLOT_ITEM, Estilo.SLOT_ITEM)):
			return {"icone": ic}
	if id == "zebu":
		# Retira somente a margem alfa da pose frontal, a 1×, sem PNG extra.
		return {"icone": Previa.Marcha.icone()}
	if Art.existe("sprites/icone32_" + id):                # animal (galinha): icone PixelLab do proprio catalogo
		var ia: Texture2D = Art.tex("sprites/icone32_" + id)
		if Estilo.cabe_icone(ia, Vector2(Estilo.SLOT_ITEM, Estilo.SLOT_ITEM)):
			return {"icone": ia}
	return {"sigla": String(SIGLAS_EXTRA.get(id, id.substr(0, 3))), "cor": ItensUi.CORES_TIPO["insumo"] if id.begins_with("mel_") or id == "ampliacao" else ItensUi.CORES_TIPO["animal"]}

func _comprar(id: String) -> void:
	if _tem_orcamento(id):
		_reforma(id)
		return
	if id in sim.ENCOMENDAS_MERCEARIA:
		_ficha(id)
		return
	var r: Dictionary = sim.comprar(id) if modo == "geral" else sim.comprar_servico(id, modo)
	if r.ok:
		comprado.emit()
		var no_balcao: bool = modo == "mercearia" and id in sim.INSUMOS_MERCEARIA
		if modo == "oficina" and id.begins_with("retirar_"):
			_monta("Retirada! Já está nas suas mãos.")
			return
		if modo == "oficina" and r.has("prazo"):
			_monta("Combinado! Fica pronta em %d dia(s); até lá o Bento empresta uma ferramenta simples." % int(r.prazo))
			return
		_monta("Encomendado! Chega amanhã." if modo in ["oficina", "teo"] else ("Comprado! Já está na sua mochila." if no_balcao else "Comprado! Chega amanhã."))
		return
	status.text = {"limite_quantidade": "Limite atingido. Compra cancelada.", "estoque_esgotado": "Estoque esgotado. Reposição amanhã.", "sem_moedas": "Moedas insuficientes.", "galinheiro_cheio": "O galinheiro está cheio.", "sem_celeiro": "Sem celeiro pronto não há baia para o zebu.", "baias_cheias": "As baias do celeiro estão cheias.", "ampliacao_maxima": "Galinheiro já está no tamanho máximo.", "nivel_insuficiente": "Falta nível de perícia para esta melhoria.", "loja_fechada": "Atendimento fechado.", "longe_do_atendimento": "Aproxime-se do balcão.", "fora_do_servico": "Item fora deste serviço.", "fora_de_epoca": "Fora de época: a Lúcia não tem estas sementes agora.", "servico_em_curso": "Essa ferramenta já está na oficina.", "servico_nao_pronto": "Ainda não ficou pronta."}.get(String(r.motivo), "Não foi possível.")
	_atualiza()

func _atualiza() -> void:
	ouro.text = "%d moedas" % sim.gold
	for i in range(botoes.size()):
		var e: Dictionary = entradas[i]
		if String(e.id) in sim.ENCOMENDAS_MERCEARIA or (String(e.id)!="ampliacao" and _tem_orcamento(String(e.id))):
			# A consulta continua disponível mesmo se a compra está bloqueada.
			botoes[i].disabled = false
			continue
		if e.id=="ampliacao" and not sim.previa_reforma("ampliacao").ok:
			botoes[i].disabled=true
			continue
		var trava: bool = e.has("melhoria") and String(e.pericia) != "" and sim.nivel(String(e.pericia)) < int(e.nivel)
		botoes[i].disabled = sim.gold < int(e.preco) or trava or bool(e.get("desabilitado", false))
		if trava:
			botoes[i].text = "%s (exige %s %d)" % [e.rotulo, String(e.pericia), int(e.nivel)]
			(botoes[i].get_node("preco") as Label).visible = false

func fechar_menu() -> void:
	fechado.emit()
	queue_free()

func _marcar_botoes() -> void:
	if not OS.is_debug_build() or not OS.has_feature("android"):
		return
	if modo == "oficina":
		for b: Button in painel.find_children("*","Button",true,false):
			if not b.disabled and b.name in ["item_ampliacao","item_mel_casa","item_mel_cozinha","cancelar_reforma","confirmar_reforma","voltar_reforma","fechar"]:
				var xy:=Vector2i((b.get_global_rect().get_center()*2).round())
				print("ILHA_VIVA_OBRA ",b.name," ",xy.x," ",xy.y)
		return
	if modo != "mercearia":
		return
	for b: Button in painel.find_children("*","Button",true,false):
		if b.disabled or b.name not in ["item_galinha","item_zebu","seguinte","anterior","fechar","cancelar_animal","confirmar_animal","voltar_animal"]:
			continue
		var centro := Vector2i((b.get_global_rect().get_center()*2).round())
		print("ILHA_VIVA_ANIMAL ", b.name, " ", centro.x, " ", centro.y)

func _linha(chave: String, altura: int, texto: String, cor := CLARO) -> void:
	var l := Estilo.rotulo(painel,fonte,Vector2(191,altura),texto,cor)
	l.name = chave

func _voltar_animais() -> void:
	_monta("")

func _ficha(id: String, pago := false, aviso := "") -> void:
	var p: Dictionary = sim.previa_animal(id)
	_oferta = {} if pago else p
	_painel(Vector2(380,224))
	painel.name = "recibo_animal" if pago else "previa_animal"
	var titulo := "Encomenda confirmada" if pago else ("Mercearia da Lúcia" if modo == "mercearia" else "Catálogo da estrada")
	Estilo.rotulo(painel,fonte,Vector2(16,13),titulo,VERDE if pago else CLARO)
	ouro = Estilo.rotulo(painel,fonte,Vector2(191,13),"Saldo    %d moedas" % p.saldo,DOURADO)
	ouro.name = "saldo"
	var miniatura := Previa.new()
	painel.add_child(miniatura)
	miniatura.position = Vector2(16,35)
	miniatura.montar(id,p.capacidade)
	_linha("nome",34,p.nome,DOURADO)
	_linha("preco",51,("Pago    %d moedas" if pago else "Preço    %d moedas") % p.preco)
	if pago:
		_linha("troco",67,"Reserva feita para amanhã",VERDE)
	elif p.falta:
		_linha("falta",67,("Falta 1 moeda" if p.falta == 1 else "Faltam %d moedas" % p.falta),ALERTA)
	else:
		_linha("troco",67,"Após pagar    %d moedas" % (p.saldo-p.preco),VERDE)
	var data := "%s %d" % [Defs.ESTACOES[sim.estacao(p.chegada)],sim.dia_da_estacao(p.chegada)]
	_linha("prazo",90,"Amanhã de manhã · "+data)
	_linha("racao",107,"%d %s por dia" % [p.racao, "ração" if p.racao==1 else "rações"])
	_linha("destino",129,p.abrigo,DOURADO)
	_linha("vagas",145,"Vagas livres    %d de %d" % [p.vagas,p.capacidade])
	_linha("reservadas",161,"Reservas    %d" % p.reservadas)
	var dica := "A vaga é reservada ao pagar."
	if pago:
		dica = "De dia, procure no terreiro." if id == "galinha" else "De dia, procure no pasto."
	elif p.capacidade == 0:
		dica = "Construa o celeiro com Bento."
	elif p.vagas == 0:
		dica = "Abrigo lotado ou reservado."
	elif p.vagas == 1:
		dica = "Última vaga livre."
	elif p.pendentes > 0:
		dica = "Já a caminho    %d" % p.pendentes
	if not aviso.is_empty():
		dica = aviso
	status = Estilo.rotulo(painel,fonte,Vector2(16,155),dica,VERDE if pago else ALERTA)
	status.name = "orientacao"
	status.size = Vector2(160,24)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if pago:
		Estilo.botao(painel,fonte,Vector2(16,185),Vector2(160,26),"Voltar à loja",_voltar_animais,false,true).name = "voltar_animal"
	else:
		Estilo.botao(painel,fonte,Vector2(16,185),Vector2(160,26),"Cancelar",_voltar_animais,false,true).name = "cancelar_animal"
		var pagar := Estilo.botao(painel,fonte,Vector2(191,185),Vector2(173,26),"Pagar %d moedas" % p.preco,_confirmar_animal,false,true)
		pagar.name = "confirmar_animal"
		pagar.disabled = not p.ok
	_marcar_botoes()

func _confirmar_animal() -> void:
	if _oferta.is_empty() or not _oferta.ok:
		return
	var oferta := _oferta
	_oferta = {}
	var r: Dictionary = sim.pagar_animal(oferta,modo,salvar_animal)
	if not r.ok:
		var orientacao: String = {
			"falha_save":"Não foi salvo. Sem cobrança.",
			"loja_fechada":"Atendimento encerrado.",
			"longe_do_atendimento":"Volte ao balcão.",
		}.get(r.motivo, "Oferta alterada. Confira os dados.")
		_ficha(oferta.id,false,orientacao)
		return
	comprado.emit()
	_ficha(oferta.id,true)
	if OS.is_debug_build() and OS.has_feature("android"):
		print("ILHA_VIVA_ANIMAL_PAGO ",oferta.id)

func _reforma(id: String, recibo := {}, erro := "") -> void:
	var paga := not recibo.is_empty()
	var p: Dictionary = recibo if paga else sim.previa_reforma(id,modo)
	if p.is_empty():
		_monta("Confira as obras disponíveis.")
		return
	_oferta = {} if paga else p
	_painel(Vector2(338,211))
	painel.name = "recibo_reforma" if paga else "previa_reforma"
	var data := "%s %d" % [Defs.ESTACOES[sim.estacao(p.chegada)],sim.dia_da_estacao(p.chegada)]
	var restante: int = p.saldo - p.preco
	var troco := "Saldo após pagar   %d" % restante if restante >= 0 else "Faltam %d moedas" % -restante
	var req := "Sem nível mínimo"
	if p.nivel:
		var oficio := String({"agricultura":"Agricultura","coleta":"Coleta"}.get(p.pericia,"Culinária"))
		req = "%s   %d  /  %d exigido" % [oficio,p.atual,p.nivel]
	var linhas := [
		["Pedido confirmado" if paga else "Orçamento de Bento", VERDE if paga else CLARO],
		["%s   →   %s" % [p.anterior,p.nome], DOURADO],
		[(("Retire com Bento   ·   " if p.get("retirar",false) else "Amanhã ao acordar   ·   ")+data), CLARO],
		[p.ganho, VERDE], [p.detalhe, CLARO],
		[req, ALERTA if p.atual<p.nivel else CLARO],
		[("Pago   %d moedas    ·    Saldo   %d" % [p.preco,sim.gold]) if paga else ("Custo   %d moedas    ·    Saldo   %d" % [p.preco,p.saldo]), DOURADO],
		["Pedido salvo." if paga else (troco if erro.is_empty() else erro), VERDE if paga or (erro.is_empty() and restante>=0) else ALERTA]]
	for i in linhas.size():
		Estilo.rotulo(painel,fonte,Vector2(16,13+19*i),linhas[i][0],linhas[i][1])
	var voltar := Estilo.botao(painel,fonte,Vector2(16,169),Vector2(114,28),"Voltar" if paga else "Cancelar",_monta.bind(""),false,true)
	voltar.name = "voltar_reforma" if paga else "cancelar_reforma"
	if not paga:
		var confirmar := Estilo.botao(painel,fonte,Vector2(160,169),Vector2(162,28),"Pagar %d moedas" % p.preco,_confirmar_reforma,false,true)
		confirmar.name = "confirmar_reforma"
		confirmar.disabled = not p.ok
	_marcar_botoes()

func _confirmar_reforma() -> void:
	if not _oferta.get("ok",false):
		return
	var p := _oferta
	_oferta = {}
	var r: Dictionary = sim.pagar_reforma(p,modo,salvar_animal)
	if not r.ok:
		_reforma(p.id,{}, "Falha ao salvar. Sem cobrança." if r.motivo=="falha_save" else "Confira a oferta e o atendimento.")
		return
	comprado.emit()
	_reforma(p.id,p)
