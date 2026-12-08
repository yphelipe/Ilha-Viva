extends CanvasLayer
## Mini-jogo de pesca: lancar -> espera (boia na agua) -> "!" por uma janela curta -> tocar na janela fisga; cedo/tarde demais o peixe escapa.
## Visual desenhado pelo motor (sem arte PixelLab ainda: pendencia registrada). A regra e o resultado vem da FarmSim.
const Estilo = preload("res://scripts/ui/estilo.gd")
signal terminou(resultado: Dictionary)
signal mordeu
enum Fase { ESPERA, MORDIDA, FIM }
var sim: Object
var fonte: Font
var fase: int = Fase.ESPERA
var t: float = 0.0
var espera: float = 2.0
var janela: float = 1.0
var boia_mundo: Vector2 = Vector2.ZERO
var ctl: Control
var msg: String = "Esperando..."
var _fim_t: float = 0.0
var resultado: Dictionary = {}
var _entregue: bool = false

func abrir(s: Object, f: Font, alvo_mundo: Vector2) -> void:
	sim = s
	fonte = f
	layer = 15
	boia_mundo = alvo_mundo
	espera = sim.pesca_espera()
	janela = sim.pesca_janela()
	ctl = Control.new()
	ctl.set_anchors_preset(Control.PRESET_FULL_RECT)
	ctl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ctl)
	ctl.draw.connect(_desenha)

func _process(dt: float) -> void:
	t += dt
	match fase:
		Fase.ESPERA:
			if t >= espera:
				fase = Fase.MORDIDA
				t = 0.0
				mordeu.emit()
				msg = "Agora!"
		Fase.MORDIDA:
			if t >= janela:
				_resolver(false, "Escapou...")
		Fase.FIM:
			_fim_t -= dt
			if _fim_t <= 0.0 and not _entregue:
				_entregue = true
				set_process(false)
				terminou.emit(resultado)
				queue_free()
	ctl.queue_redraw()

## A (botao de acao / espaco) fisga. Cedo demais = o peixe desconfia.
func apertar() -> void:
	match fase:
		Fase.ESPERA: _resolver(false, "Cedo demais...")
		Fase.MORDIDA: _resolver(true, "")

func _resolver(acertou: bool, txt: String) -> void:
	if fase == Fase.FIM:
		return
	resultado = sim.pescar_resolver(acertou)
	var nomes := {"carpa": "uma carpa", "truta": "uma truta", "bagre": "um bagre"}
	msg = ("Pescou %s!" % nomes.get(String(resultado.get("peixe", "")), "um peixe")) if resultado.ok else txt
	fase = Fase.FIM
	_fim_t = 1.1

func _desenha() -> void:
	var tela: Vector2 = ctl.get_viewport().get_canvas_transform() * boia_mundo
	var tt: float = Time.get_ticks_msec() / 1000.0
	var mord: bool = fase == Fase.MORDIDA
	var bob: float = sin(tt * (14.0 if mord else 3.0)) * (1.6 if mord else 0.6)
	# ondas concentricas
	for i in range(2):
		var r: float = 3.0 + fmod(tt * 6.0 + i * 4.0, 8.0)
		ctl.draw_arc(tela + Vector2(0, 2), r, 0, TAU, 20, Color(0.9, 0.97, 1.0, 0.55 * (1.0 - r / 11.0)), 1.0)
	# boia: topo vermelho/base branca (primitivas; arte final pendente)
	var b: Vector2 = (tela + Vector2(0, bob)).round()
	ctl.draw_rect(Rect2(b + Vector2(-2, -3), Vector2(4, 3)), Color(0.88, 0.2, 0.16))
	ctl.draw_rect(Rect2(b + Vector2(-2, 0), Vector2(4, 2)), Color(0.96, 0.95, 0.9))
	if mord:
		var l: float = clampf(1.0 - t / janela, 0.0, 1.0)
		ctl.draw_string(fonte, b + Vector2(-2, -12), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1, 0.9, 0.3))
		ctl.draw_rect(Rect2(b + Vector2(-14, 8), Vector2(28, 3)), Color(0.17, 0.10, 0.06))
		ctl.draw_rect(Rect2(b + Vector2(-13, 9), Vector2(26.0 * l, 1)), Color(1, 0.9, 0.3))
	var vp: Vector2 = ctl.size
	ctl.draw_string(fonte, Vector2(vp.x * 0.5 - 40, 56), msg, HORIZONTAL_ALIGNMENT_CENTER, 80, 8, Color(0.98, 0.93, 0.78))
