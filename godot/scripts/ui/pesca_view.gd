extends CanvasLayer
## Mini-jogo de pesca: lancar -> espera (boia na agua) -> "!" por uma janela curta -> tocar na janela fisga (cedo/tarde demais o peixe escapa)
## -> DUELO DA LINHA: segurar A sobe a zona da vara, soltar desce; manter o peixe dentro da zona enche a barra (regras em sim/pesca_duelo.gd).
## Visual desenhado pelo motor (primitivas; sem arte PixelLab ainda: pendencia registrada). O resultado vem da FarmSim.
const Estilo = preload("res://scripts/ui/estilo.gd")
const Duelo = preload("res://scripts/sim/pesca_duelo.gd")
const Art = preload("res://scripts/art.gd")
signal terminou(resultado: Dictionary)
signal mordeu
enum Fase { ESPERA, MORDIDA, DUELO, FIM }
# A soltura repetida do lançamento não deve antecipar a fisgada.
const PROTECAO_LANCAMENTO := 0.16
var duelo: RefCounted = null
var _segura: bool = false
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
		Fase.DUELO:
			var est: String = duelo.passo(minf(dt, 0.05), _segura)
			if est == "ganhou":
				_resolver(true, "")
			elif est == "perdeu":
				_resolver(false, "A linha afrouxou... o peixe escapou.")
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
		Fase.ESPERA:
			if t>=PROTECAO_LANCAMENTO:
				_resolver(false, "Cedo demais...")
		Fase.MORDIDA: _comeca_duelo()

## Estado do botao A (mantido): alimenta o duelo; nas outras fases nao faz nada.
func segurar(b: bool) -> void:
	_segura = b

func _comeca_duelo() -> void:
	duelo = Duelo.new()
	duelo.iniciar(sim.peixe_da_linha(), sim.nivel("pesca"), sim.prog.bonus_vara(), _pesca_semente())
	fase = Fase.DUELO
	t = 0.0
	msg = "Segure A para subir a vara"

func _pesca_semente() -> int:
	return int(sim._pesca_seed) ^ 0x5bd1

func _resolver(acertou: bool, txt: String) -> void:
	if fase == Fase.FIM:
		return
	resultado = sim.pescar_resolver(acertou)
	var nomes := {"carpa": "uma carpa", "truta": "uma truta", "bagre": "um bagre"}
	msg = ("Pescou %s!" % nomes.get(String(resultado.get("peixe", "")), "um peixe")) if resultado.ok else txt
	if resultado.get("motivo") == "limite_quantidade":
		msg = "Sem espaço. Peixe devolvido à lagoa."
	fase = Fase.FIM
	_fim_t = 1.1

func _texto_legivel(pos: Vector2, texto: String, largura: int, tamanho: int, cor: Color) -> void:
	ctl.draw_string_outline(fonte,pos,texto,HORIZONTAL_ALIGNMENT_CENTER,largura,tamanho,2,Color(0.12,0.08,0.07,0.94))
	ctl.draw_string(fonte,pos,texto,HORIZONTAL_ALIGNMENT_CENTER,largura,tamanho,cor)

func _desenha() -> void:
	var tela: Vector2 = ctl.get_viewport().get_canvas_transform() * boia_mundo
	var tt: float = Time.get_ticks_msec() / 1000.0
	var mord: bool = fase == Fase.MORDIDA
	var bob: float = sin(tt * (14.0 if mord else 3.0)) * (1.6 if mord else 0.6)
	# ondas concentricas
	for i in range(2):
		var r: float = 3.0 + fmod(tt * 6.0 + i * 4.0, 8.0)
		ctl.draw_arc(tela + Vector2(0, 2), r, 0, TAU, 20, Color(0.9, 0.97, 1.0, 0.55 * (1.0 - r / 11.0)), 1.0)
	# A haste afunda no pique. Manter o topo acima da linha de água.
	var b: Vector2 = (tela + Vector2(0, bob+ (4.0 if mord else 0.0))).round()
	var boia:=Art.tex("sprites/oficio_pesqueiro_cortica")
	ctl.draw_texture(boia,b-Vector2(6,18))
	if mord:
		var l: float = clampf(1.0 - t / janela, 0.0, 1.0)
		_texto_legivel(b + Vector2(-6,-34), "!", 12, 14, Color(1,0.9,0.3))
		ctl.draw_rect(Rect2(b + Vector2(-14, 8), Vector2(28, 3)), Color(0.17, 0.10, 0.06))
		ctl.draw_rect(Rect2(b + Vector2(-13, 9), Vector2(26.0 * l, 1)), Color(1, 0.9, 0.3))
	var vp: Vector2 = ctl.size
	if fase == Fase.DUELO:
		_desenha_duelo(tela)
	else:
		_texto_legivel(Vector2(0,56), msg, int(vp.x), 9, Color(0.98,0.93,0.78))
		if fase == Fase.FIM and bool(resultado.get("ok", false)):
			var arq: String = "sprites/icone32_" + String(resultado.get("peixe", ""))
			if ResourceLoader.exists("res://art/%s.png" % arq):     # so ha icone PixelLab da carpa (amostra); sem ele, apenas o texto
				var ic: Texture2D = Art.tex(arq)
				var p: Vector2 = Vector2(vp.x * 0.5 - ic.get_width() * 0.5, 22).round()
				ctl.draw_rect(Rect2(p - Vector2(4, 3), ic.get_size() + Vector2(8, 6)), Color(0.17, 0.10, 0.06, 0.92))
				ctl.draw_texture(ic, p)

## Barra vertical ao lado da boia: fundo, zona da vara (verde), peixe (laranja) e progresso (ao lado). Primitivas provisorias.
func _desenha_duelo(tela: Vector2) -> void:
	var altura: float = 84.0
	var vp: Vector2 = ctl.size
	var x: float = clampf(tela.x + 26.0, 20.0, vp.x - 60.0)
	var y: float = clampf(tela.y - altura * 0.5, 8.0, vp.y - altura - 8.0)
	var k: float = altura / Duelo.ALTURA
	var pista: String = "Segure A para subir" if duelo.tempo < 2.5 else Duelo.PISTAS[duelo.especie]
	_texto_legivel(Vector2(clampf(x-68,0,vp.x-160),maxf(10,y-8)), pista, 160, 8, Color(0.98,0.93,0.78))
	ctl.draw_rect(Rect2(x - 3, y - 3, 30, altura + 6), Color(0.17, 0.10, 0.06, 0.92))
	ctl.draw_rect(Rect2(x, y, 14, altura), Color(0.22, 0.42, 0.55))
	var zt: float = duelo.zona_tam * k
	var zy: float = y + altura - (duelo.zona * k) - zt
	var dentro: bool = duelo.peixe_na_zona()
	ctl.draw_rect(Rect2(x, zy, 14, zt), Color(0.45, 0.78, 0.38, 0.85) if dentro else Color(0.45, 0.78, 0.38, 0.55))
	var py: float = y + altura - duelo.peixe * k
	ctl.draw_rect(Rect2(x + 3, py - 2, 8, 4), Color(0.98, 0.62, 0.2))
	ctl.draw_rect(Rect2(x + 10, py - 1, 2, 2), Color(0.98, 0.62, 0.2))
	# A silhueta nada junto do marcador sem esconder a faixa de acerto.
	var especie:=Art.tex("sprites/oficio_pesqueiro_"+duelo.especie)
	var margem:float=x+29 if x+30+especie.get_width()<vp.x else x-5-especie.get_width()
	ctl.draw_texture(especie,Vector2(margem,py-especie.get_height()/2).round())
	var bx: float = x + 17.0
	ctl.draw_rect(Rect2(bx, y, 6, altura), Color(0.1, 0.06, 0.04))
	var h: float = altura * clampf(duelo.progresso, 0.0, 1.0)
	ctl.draw_rect(Rect2(bx + 1, y + altura - h, 4, h), Color(0.98, 0.85, 0.3) if dentro else Color(0.85, 0.4, 0.3))
