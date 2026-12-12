extends CanvasLayer
const Origens = preload("res://scripts/sim/origens.gd")
## MM17-H1-C5 | Exibe uma cena dirigida por dados NO MUNDO: o jogador e os moradores andam de verdade (mesma arte da caminhada), a camera segue o foco da cena,
## as falas aparecem numa caixa (toque/A confirma) e o botao Pular leva ao estado final. A regra vive em cena_dirigida.gd; aqui so ha apresentacao.
## Nada do estado de jogo e perdido: posicao do jogador, presenca/posicao dos moradores sao restauradas ao terminar (a cena nao e salva pela metade).
const Defs = preload("res://scripts/sim/defs.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const Art = preload("res://scripts/art.gd")
const Retratos = preload("res://scripts/ui/retratos.gd")
const CenaDirigida = preload("res://scripts/sim/cena_dirigida.gd")
signal fechado(pulada: bool)
signal fala_iniciada(ator: String)     # H1: o jogo toca o som de fala (a apresentacao so avisa)

var sim: Object
var world: Node
var fonte: Font
var cena: RefCounted
var ativa: bool = false
var pulada: bool = false
var caixa: NinePatchRect
var retrato: TextureRect
var moldura: ColorRect
var nome: Label
var texto: Label
var dica: Label
var _bak_jogador: Dictionary = {}
var _bak_moradores: Dictionary = {}
var _anterior: Dictionary = {}          # ator -> posicao anterior (para saber se andou e para onde olha)
var _aguarda_fala: bool = false
var _agir_antes: bool = true
var _tempo_fala: float = 0.0

static func carregar(id: String) -> Dictionary:
	var p: String = "res://data/cenas/%s.json" % id
	if not FileAccess.file_exists(p):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return d if d is Dictionary else {}

static func posicao_de_celula(c: Vector2) -> Vector2:
	return Vector2((c.x + 0.5) * Defs.TILE, (c.y + 1.0) * Defs.TILE - 2.0)

## "" se iniciou; senao o motivo (cena invalida, local errado, ator ausente).
func iniciar(s: Object, w: Node, f: Font, dados: Dictionary) -> String:
	sim = s
	world = w
	fonte = f
	if String(sim.loc) != "fazenda":
		return "so toca ao ar livre na fazenda"
	var validos: Array = ["jogador"] + (sim.vizinhos.estado.keys() as Array)
	_resolver_atuais(dados)
	var erro: String = CenaDirigida.validar(dados, validos)
	if erro != "":
		return erro
	cena = CenaDirigida.new()
	cena.iniciar(Origens.cena(sim,dados))
	_bak_jogador = {"pos": sim.pos, "facing": sim.facing}
	_bak_moradores = {}
	for k in cena.atores.keys():
		if String(k) != "jogador":
			var st: Dictionary = sim.vizinhos.estado[k]
			_bak_moradores[k] = {"pos": st.pos, "presente": st.presente, "caminho": (st.caminho as Array).duplicate(), "facing": st.facing}
			st.presente = true
			st.caminho = []
	layer = 22
	_montar_ui()
	ativa = true
	_aplicar(true)
	return ""

## H1: "atual" no lugar da celula inicial = onde o ator ESTA agora (cena social no meio do dia: ninguem teleporta para comecar).
func _resolver_atuais(dados: Dictionary) -> void:
	if not dados.get("atores", null) is Dictionary:
		return
	for k in (dados.atores as Dictionary).keys():
		if dados.atores[k] is String and String(dados.atores[k]) == "atual":
			var p: Vector2 = sim.pos if String(k) == "jogador" else Vector2(sim.vizinhos.estado[k].pos) if sim.vizinhos.estado.has(k) else Vector2.ZERO
			# inverso EXATO de posicao_de_celula (celula fracionaria): comecar a cena nao move ninguem nem meio tile
			dados.atores[k] = [p.x / Defs.TILE - 0.5, (p.y + 2.0) / Defs.TILE - 1.0]

func _montar_ui() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	caixa = Estilo.painel(self, Vector2(roundf((vp.x - 366.0) * 0.5), vp.y - 62.0), Vector2(366, 52))
	caixa.mouse_filter = Control.MOUSE_FILTER_STOP
	caixa.gui_input.connect(_toque)
	nome = Estilo.rotulo(caixa, fonte, Vector2(14, 6), "", Color(1, 0.86, 0.45))
	texto = Estilo.rotulo(caixa, fonte, Vector2(14, 18), "")
	texto.size = Vector2(338, 30)
	moldura = ColorRect.new()                         # H1: mesmo retrato PixelLab do dialogo (so quem tem arte; sem placeholder), ao lado da caixa
	moldura.color = Color(0.17, 0.10, 0.06)
	moldura.position = Vector2(-72, -17)
	moldura.size = Vector2(68, 68)
	moldura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	moldura.visible = false
	caixa.add_child(moldura)
	retrato = TextureRect.new()
	retrato.name = "retrato"
	Retratos.configurar(retrato)
	retrato.position = Vector2(-70, -15)
	retrato.visible = false
	caixa.add_child(retrato)
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dica = Estilo.rotulo(caixa, fonte, Vector2(330, 38), "▶", Color(1, 0.86, 0.45))
	caixa.visible = false
	var b: Button = Estilo.botao(self, fonte, Vector2(6.0, 6.0), Vector2(48, 16), "Pular", pular, false)
	b.name = "pular"
	b.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventScreenTouch and e.pressed and not e.canceled:
			b.accept_event()
			pular())

func _toque(ev: InputEvent) -> void:
	if (ev is InputEventScreenTouch or ev is InputEventMouseButton) and ev.pressed:
		confirmar()

func confirmar() -> void:
	if not ativa or not _aguarda_fala or _tempo_fala < 0.25:
		return
	_aguarda_fala = false
	caixa.visible = false
	cena.confirmar()

func atualizar(dt: float) -> void:
	if not ativa:
		return
	var agir: bool = Input.is_action_pressed("agir")
	if agir and not _agir_antes:
		confirmar()
	_agir_antes = agir
	if _aguarda_fala:
		_tempo_fala += dt
	for ev in cena.avancar(dt):
		match String(ev.tipo):
			"fala":
				_aguarda_fala = true
				_tempo_fala = 0.0
				var quem: String = String(ev.ator)
				nome.text = String(sim.nome) if quem == "jogador" else _nome_de(quem)
				texto.text = String(ev.texto).replace("{nome}", String(sim.nome))
				_mostrar_retrato(quem, String(ev.get("expressao", "neutro")))
				caixa.visible = true
				fala_iniciada.emit(quem)
			"fim":
				_encerrar()
				return
	_aplicar(false)

func pular() -> void:
	if not ativa:
		return
	pulada = true
	cena.pular()
	_encerrar()

func _mostrar_retrato(quem: String, expressao: String = "neutro") -> void:
	var tex: Texture2D = Retratos.textura(quem, expressao)
	var tem: bool = tex != null
	retrato.texture = tex
	retrato.visible = tem
	moldura.visible = tem
	# Center the entire portrait+dialogue composition on the viewport.
	var extra: float = 74.0 if tem else 0.0
	caixa.position.x = roundf((get_viewport().get_visible_rect().size.x - caixa.size.x + extra) * 0.5)

func _nome_de(id: String) -> String:
	var Moradores = preload("res://scripts/sim/moradores.gd")
	return String(Moradores.DADOS[id].nome) if Moradores.DADOS.has(id) and Moradores.DADOS[id].has("nome") else id.capitalize()

## Copia o estado da cena para o jogo: jogador em sim.pos, moradores em vizinhos.estado, camera em world.foco_camera.
func _aplicar(inicial: bool) -> void:
	for k in cena.atores.keys():
		var alvo: Vector2 = posicao_de_celula(cena.atores[k])
		var antes: Vector2 = _anterior.get(k, alvo)
		var d: Vector2 = alvo - antes
		var andou: bool = d.length() > 0.01 and not inicial
		var face: String = ""
		if andou:
			face = ("dir" if d.x > 0.0 else "esq") if absf(d.x) > absf(d.y) else ("baixo" if d.y > 0.0 else "cima")
		_anterior[k] = alvo
		if String(k) == "jogador":
			sim.pos = alvo
			if face != "":
				sim.facing = face
			world.marcar_andando(andou)
		else:
			var st: Dictionary = sim.vizinhos.estado[k]
			st.pos = alvo
			if face != "":
				st.facing = face
			st.caminho = [alvo] if andou else []
	world.foco_camera = posicao_de_celula(cena.camera) - Vector2(0, Defs.TILE * 0.5)

func _encerrar() -> void:
	if not ativa:
		return
	ativa = false
	# estado final da cena: quem terminou onde a cena os deixou; os moradores voltam a rotina (posicao/presenca originais)
	for k in _bak_moradores.keys():
		var st: Dictionary = sim.vizinhos.estado[k]
		var b: Dictionary = _bak_moradores[k]
		st.pos = b.pos
		st.presente = b.presente
		st.caminho = b.caminho
		st.facing = b.facing
	sim.pos = _bak_jogador.pos
	sim.facing = _bak_jogador.facing
	world.marcar_andando(false)
	world.foco_camera = null
	sim.cena_marcar(String(cena.id))
	fechado.emit(pulada)
	queue_free()
