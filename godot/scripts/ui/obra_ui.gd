extends CanvasLayer
## MM17-H1 | Dialogo de obra da propriedade (ruina ou placa de lote). Mostra custo com o que o jogador tem, prazo, motivo de recusa e
## uma PREVIA translucida da construcao no proprio terreno (o mundo continua visivel atras do painel). A encomenda passa por ObrasProp.
const FarmGado = preload("res://scripts/sim/gado.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const ObrasProp = preload("res://scripts/sim/obras_prop.gd")
signal fechado
var sim: Object
var fonte: Font
var projeto: String = ""
var lote: String = ""
var status: Label
var salvar: Callable
var enviada := false
var construir: Button
var painel: NinePatchRect
const LARG: float = 380.0
const ALT: float = 146.0
const MOTIVOS := {
	"falha_save": "Não foi possível salvar. Nada foi cobrado.",
	"sem_acesso": "Entrada sem passagem até a trilha.",
	"pre_dia": "Ainda é cedo: o povoado precisa de alguns dias.",
	"pre_vagas": "Amplie o galinheiro para 6 vagas antes de construir.",
	"sem_moedas": "Faltam moedas.",
	"sem_madeira": "Falta madeira (galhos da propriedade ou serrada do Bento).",
	"sem_pedra": "Falta pedra (pedras soltas do terreno ou cantaria do Bento).",
	"lote_ocupado": "Este lote já tem uma obra.",
	"terreno_ocupado": "Há canteiro neste lote.",
	"morador_no_terreno": "Tem gente no terreno agora.",
	"jogador_no_terreno": "Saia do terreno para marcar a obra.",
	"ja_encomendada": "Obra já encomendada.",
	"longe_da_obra": "Fique de frente para a placa ou a obra.",
	"obra_local_incorreto": "Use a placa do lote ou da obra escolhida.",
}

func abrir(s: Object, f: Font, pid: String, lt: String) -> void:
	sim = s
	fonte = f
	projeto = pid
	lote = lt
	layer = 20
	var vp: Vector2 = get_viewport().get_visible_rect().size
	painel = Estilo.painel(self, Vector2(((vp.x - LARG) * 0.5), vp.y - ALT - 8.0).round(), Vector2(LARG, ALT))
	_monta()

## Projetos ainda encomendaveis neste lote (um projeto ja encomendado em outro lote some da lista).
func _candidatos() -> Array:
	var out: Array = []
	if lote == "":
		return [projeto]
	for id in ObrasProp.projetos_do_lote(lote):
		if not sim.obras.has(id):
			out.append(String(id))
	if out.is_empty():
		out.append(projeto)
	return out

func _monta() -> void:
	for c in painel.get_children():
		painel.remove_child(c)
		c.queue_free()
	var p: Dictionary = ObrasProp.projeto(projeto)
	var s: Object = sim
	var cand: Array = _candidatos()
	Estilo.rotulo(painel, fonte, Vector2(14, 8), String(p.nome))
	if cand.size() > 1:                                      # lote com varias opcoes: seletor pelo nome curto
		var bx: float = LARG - 14.0
		for i in range(cand.size() - 1, -1, -1):
			var cid: String = String(cand[i])
			var bw: float = 68.0
			bx -= bw
			var sel: Button = Estilo.botao(painel, fonte, Vector2(bx, 3), Vector2(bw - 4, 22), String(ObrasProp.projeto(cid).get("curto", cid)), func() -> void: _trocar(cid), false)
			sel.name = "proj_" + cid
			sel.disabled = cid == projeto
	var efeito := "Reforma · Beneficiamento para %d lotes de cada vez" % ObrasProp.capacidade_beneficio()
	if lote!="":
		var a := ObrasProp.acesso(s,projeto,lote)
		var uso := "%d vasos sem rega" % ObrasProp.est_cap() if projeto=="estufa" else "%d baias e silo para %d rações" % [FarmGado.VAGAS_CELEIRO,ObrasProp.silo_cap()]
		efeito = "%s · %s" % [s.lay.lotes[lote].nome,uso]
		Estilo.rotulo(painel,fonte,Vector2(14,39),"Base %d × %d   ·   Entrada ao sul   ·   %d acessos à trilha" % [a.area.size.x,a.area.size.y,a.livres])
	var res: Label = Estilo.rotulo(painel, fonte, Vector2(14, 26), efeito, Color(0.82,0.94,0.74))
	res.size = Vector2(LARG - 28, 22)
	res.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var c: Dictionary = p.custo
	var y: float = 55.0
	var linhas: Array = [["Moedas", int(c.get("ouro", 0)), s.gold]]
	for m in ObrasProp.MATERIAIS:
		if int(c.get(m, 0)) > 0:
			linhas.append([String(Defs.ITENS[m].nome), int(c[m]), int(s.inv.get(m, 0))])
	var x: float = 14.0
	for l in linhas:
		var ok: bool = int(l[2]) >= int(l[1])
		Estilo.rotulo(painel, fonte, Vector2(x, y), "%s %d/%d" % [String(l[0]), int(l[2]), int(l[1])], Color(0.75, 0.95, 0.65) if ok else Color(1, 0.62, 0.5))
		x += 119.0
	var fim := int(s.day+p.prazo)
	var saldo := int(s.gold)-int(c.ouro)
	var caixa := "Sobram %d" % saldo if saldo>=0 else "Faltam %d" % -saldo
	Estilo.rotulo(painel, fonte, Vector2(14,y+14),"Entrega em %d dias   ·   %s %d   ·   %s moedas" % [p.prazo,Defs.ESTACOES[s.estacao(fim)],s.dia_da_estacao(fim),caixa], Color(0.98, 0.93, 0.78))
	status = Estilo.rotulo(painel, fonte, Vector2(14, ALT - 59), "")
	status.size = Vector2(LARG - 28, 14)
	construir = Estilo.botao(painel, fonte, Vector2(14, ALT - 38), Vector2(124, 27), "Pagar e construir", _construir, false)
	construir.name = "construir"
	Estilo.botao(painel, fonte, Vector2(LARG - 103, ALT - 38), Vector2(89, 27), "Cancelar", fechar_menu, false).name = "fechar"
	_previa(p)
	_atualiza()

func _trocar(pid: String) -> void:
	if enviada:return
	projeto = pid
	sim.previa_obra = {}
	_monta()

func _previa(p: Dictionary) -> void:
	var pv: Dictionary = p.get("previa", {})
	if pv.is_empty():
		return
	if String(p.local) == "lote":
		var r: Array = sim.lay.lotes[lote].rect
		sim.previa_obra = {"arte": String(pv.arte), "x": int(r[0]), "y": int(r[3]) - 2, "ox": int(pv.get("ox", 0))}
	else:
		sim.previa_obra = {"arte": String(pv.arte), "x": int(pv.x), "y": int(pv.y), "ox": int(pv.get("ox", 0))}

func _atualiza() -> void:
	var m: String = ObrasProp.bloqueio(sim, projeto, lote)
	construir.disabled = m != ""
	status.text = String(MOTIVOS.get(m, "Pronta para encomendar." if m == "" else "Não dá agora."))

func _construir() -> void:
	if enviada:return
	var r: Dictionary = ObrasProp.encomendar(sim, projeto, lote, salvar)
	if r.ok:
		var p: Dictionary = ObrasProp.projeto(projeto)
		enviada = true
		for b in painel.get_children():
			if b is Button:
				b.disabled = b.name!="fechar"
		painel.get_node("fechar").text="Fechar"
		status.text = "Obra paga · %d dias até a entrega." % int(p.prazo)
		construir.disabled = true
		sim.previa_obra = {}
	else:
		status.text = String(MOTIVOS.get(String(r.motivo), "Não dá agora."))

func fechar_menu() -> void:
	sim.previa_obra = {}
	fechado.emit()
	queue_free()
