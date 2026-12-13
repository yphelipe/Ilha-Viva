extends RefCounted
## As duas primeiras páginas da carta recordam o lugar da infância. Ao
## receber a chave, a câmera já mostra a porta da fazenda onde se vai jogar.
## Só a apresentação muda. A simulação e o relógio da partida ficam parados.
const Origens = preload("res://scripts/sim/origens.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Ambiente = preload("res://scripts/world/ambiente_luz.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const TEMPO := 3.6
const PLANOS := {
	"feminino": {
		"nome":"Barco de Teo  ·  Amanhecer", "hora":370.0,
		"desvio":-32.0, "percurso":-24.0
	},
	"masculino": {
		"nome":"Praça da vila  ·  Fim de tarde", "hora":1135.0,
		"desvio":82.0, "percurso":32.0
	}
}

var mundo: Node2D
var local: Label
var pista := ""
var ancora := Vector2.ZERO
var tempo := 0.0
var fazenda := false
var _plano: Dictionary
var _fundo: ColorRect

func iniciar(carta: CanvasLayer, w: Node2D, fundo: ColorRect) -> bool:
	if w == null or w.sim.loc != "fazenda" or not Origens.guiada(w.sim) or w.foco_camera != null:
		return false
	var avatar: String = w.sim.avatar
	pista = Origens.PISTAS[avatar]
	for obj in w.sim.lay.objects:
		if obj.id != pista:
			continue
		# Centro do objeto, calculado da mesma pegada que a investigação.
		var centro := Vector2.ZERO
		for cel in obj.bloqueia:
			centro += Vector2(cel[0], cel[1])
		ancora = (Vector2(obj.x, obj.y) + centro / obj.bloqueia.size() + Vector2(0.5, 1.0)) * Defs.TILE
		mundo = w
		_plano = PLANOS[avatar]
		_fundo = fundo
		_fundo.color.a = 0.04
		local = Estilo.rotulo(carta, carta.fonte, Vector2(12, 9), _plano.nome)
		local.name = "lugar_origem"
		mundo.atualizar(0.0)
		mundo.luz.color = Ambiente.exterior(mundo._ambiente_luz, _plano.hora, mundo.sim.clima)
		atualizar(0.0)
		return true
	return false

func atualizar(dt: float) -> void:
	if fazenda or tempo >= TEMPO:
		return
	tempo = minf(TEMPO, tempo + dt)
	var deslocamento: float = _plano.desvio + _plano.percurso * (1.0 - smoothstep(0.0, TEMPO, tempo))
	# Reservar a parte inferior para a carta. A âncora e a entrada vizinha
	# ficam acima do painel inclusive no formato 16:9.
	var altura: float = mundo.get_viewport_rect().size.y
	mundo.foco_camera = (ancora + Vector2(deslocamento, altura * 0.5 - 113.0)).round()
	mundo.camera.position = mundo.foco_camera
	mundo.camera.force_update_scroll()

func receber_chave() -> void:
	if fazenda:
		return
	fazenda = true
	mundo.foco_camera = null
	mundo.atualizar(0.0)
	mundo.camera.force_update_scroll()
	local.text = mundo.sim.fazenda + "  ·  A chegada"
	_fundo.color.a = 0.42
	_fundo.create_tween().tween_property(_fundo, "color:a", 0.04, 0.35)

func concluir() -> void:
	if not fazenda and is_instance_valid(mundo):
		mundo.foco_camera = null
		mundo.atualizar(0.0)
		mundo.camera.force_update_scroll()
	mundo = null
