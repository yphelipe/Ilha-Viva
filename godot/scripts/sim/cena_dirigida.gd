extends RefCounted
## MM17-H1-C5 | Cutscene animada DIRIGIDA POR DADOS (sem codigo por cena): atores que andam, camera que segue, falas e pausas, com PULAR e RETOMAR.
## Simulacao pura e deterministica (passo fixo): a cena de render so le `atores`, `camera` e os eventos devolvidos por `avancar`.
## Passos (campo "t"): camera{foco,dur} | mover{ator,para,vel?,paralelo?} | fala{ator,texto} | esperar{s} | fim.
## `mover` bloqueia ate o ator chegar (salvo "paralelo": true); `fala` espera `confirmar()`; `pular()` aplica o estado final sem falas nem esperas.
## `para_dict`/`de_dict` serializam o progresso (retomar apos pausa/save). Nada aqui toca arte; a integracao visual e da cena de mundo.
const Expressoes = preload("res://scripts/sim/expressoes.gd")
const PASSO: float = 1.0 / 60.0
const VEL_PADRAO: float = 2.5          # celulas por segundo
const TIPOS: Array = ["camera", "mover", "fala", "esperar", "fim"]
const CAMERA_LERP_MIN: float = 0.05

var id: String = ""
var passos: Array = []
var idx: int = 0
var t_passo: float = 0.0               # tempo decorrido no passo atual (esperar/camera)
var atores: Dictionary = {}            # id -> Vector2 (celulas, float)
var camera: Vector2 = Vector2.ZERO
var camera_de: Vector2 = Vector2.ZERO
var camera_para: Vector2 = Vector2.ZERO
var camera_dur: float = 0.0
var movimentos: Array = []             # [{ator, para: Vector2, vel}] em curso
var aguarda_fala: bool = false
var fim: bool = false
var pulada: bool = false
var falas_vistas: int = 0

## "" se valida. `atores_validos` = ids que a cena pode usar (jogador, moradores...).
static func validar(d: Variant, atores_validos: Array) -> String:
	if not d is Dictionary or not d.get("id", null) is String or String(d.id) == "":
		return "cena sem id"
	if not d.get("passos", null) is Array or (d.passos as Array).is_empty() or (d.passos as Array).size() > 200:
		return "cena sem passos (1..200)"
	if not d.get("atores", null) is Dictionary:
		return "cena sem atores iniciais"
	for k in d.atores.keys():
		if not String(k) in atores_validos:
			return "ator desconhecido: " + String(k)
		if not _celula_ok(d.atores[k]):
			return "posicao inicial invalida: " + String(k)
	if d.has("camera_inicial") and not _celula_ok(d.camera_inicial):
		return "camera inicial invalida"
	var tem_fim: bool = false
	for p in d.passos:
		if tem_fim:
			return "passo apos fim"
		if not p is Dictionary or not String(p.get("t", "")) in TIPOS:
			return "passo desconhecido"
		match String(p.t):
			"camera":
				if not _celula_ok(p.get("foco", null)) or float(p.get("dur", 0.0)) < 0.0 or float(p.get("dur", 0.0)) > 30.0:
					return "camera invalida"
			"mover":
				if not d.atores.has(String(p.get("ator", ""))) or not _celula_ok(p.get("para", null)):
					return "mover: ator sem posicao inicial ou destino invalido"
				var v: float = float(p.get("vel", VEL_PADRAO))
				if v <= 0.0 or v > 12.0:
					return "mover: velocidade fora de faixa"
			"fala":
				if not d.atores.has(String(p.get("ator", ""))) or String(p.get("texto", "")).strip_edges() == "" or String(p.texto).length() > 240:
					return "fala invalida"
				if p.has("expressao") and not Expressoes.valida(p.expressao):
					return "expressao de fala invalida"
			"esperar":
				if float(p.get("s", -1.0)) < 0.0 or float(p.get("s", 0.0)) > 30.0:
					return "esperar fora de faixa"
			"fim":
				tem_fim = true
	if not tem_fim or String((d.passos as Array)[(d.passos as Array).size() - 1].t) != "fim":
		return "cena precisa terminar em fim"
	return ""

static func _celula_ok(v: Variant) -> bool:
	return v is Array and (v as Array).size() == 2 and (v[0] is int or v[0] is float) and (v[1] is int or v[1] is float) and absf(float(v[0])) < 4000.0 and absf(float(v[1])) < 4000.0

static func _v(a: Variant) -> Vector2:
	return Vector2(float(a[0]), float(a[1]))

func iniciar(d: Dictionary) -> void:
	id = String(d.id)
	passos = (d.passos as Array).duplicate(true)
	idx = 0
	t_passo = 0.0
	atores = {}
	for k in d.atores.keys():
		atores[String(k)] = _v(d.atores[k])
	camera = _v(d.get("camera_inicial", d.atores.get("jogador", [0, 0]) if d.atores.has("jogador") else [0, 0]))
	camera_de = camera
	camera_para = camera
	camera_dur = 0.0
	movimentos = []
	aguarda_fala = false
	fim = false
	pulada = false
	falas_vistas = 0
	_evento_fala_emitido = -1
	_fim_emitido = false
	_entrar_passo()

func _entrar_passo() -> void:
	# prepara o passo atual (pode encadear passos instantaneos)
	while idx < passos.size() and not fim:
		var p: Dictionary = passos[idx]
		t_passo = 0.0
		match String(p.t):
			"camera":
				camera_de = camera
				camera_para = _v(p.foco)
				camera_dur = float(p.get("dur", 0.0))
				if camera_dur <= 0.0:
					camera = camera_para
					idx += 1
					continue
				return
			"mover":
				movimentos.append({"ator": String(p.ator), "para": _v(p.para), "vel": float(p.get("vel", VEL_PADRAO))})
				if bool(p.get("paralelo", false)):
					idx += 1
					continue
				return
			"fala":
				aguarda_fala = true
				return
			"esperar":
				return
			"fim":
				# Movimentos paralelos ainda em curso precisam chegar antes de encerrar.
				fim = movimentos.is_empty()
				return
		idx += 1

## Avanca `dt` segundos; devolve os eventos do intervalo ({"tipo":"fala","ator","texto"} | {"tipo":"fim"}).
func avancar(dt: float) -> Array:
	var ev: Array = []
	if fim:
		# confirmar() pode ter entrado no ultimo passo entre dois frames.
		_coleta_eventos(ev)
		return ev
	var restante: float = dt
	while restante > 0.0 and not fim:
		var h: float = minf(restante, PASSO)
		restante -= h
		_mover_atores(h)
		if aguarda_fala:
			continue
		var p: Dictionary = passos[idx]
		t_passo += h
		match String(p.t):
			"camera":
				var a: float = clampf(t_passo / maxf(camera_dur, CAMERA_LERP_MIN), 0.0, 1.0)
				a = a * a * (3.0 - 2.0 * a)      # suavizacao
				camera = camera_de.lerp(camera_para, a)
				if t_passo >= camera_dur:
					camera = camera_para
					idx += 1
					_entrar_passo()
			"mover":
				if _ator_chegou(String(p.ator)):
					idx += 1
					_entrar_passo()
			"esperar":
				if t_passo >= float(p.s):
					idx += 1
					_entrar_passo()
			"fim":
				fim = movimentos.is_empty()
		_coleta_eventos(ev)
	_coleta_eventos(ev)
	return ev

var _evento_fala_emitido: int = -1
func _coleta_eventos(ev: Array) -> void:
	if aguarda_fala and _evento_fala_emitido != idx:
		var p: Dictionary = passos[idx]
		var fala: Dictionary = {"tipo": "fala", "ator": String(p.ator), "texto": String(p.texto)}
		if p.has("expressao"):
			fala["expressao"] = String(p.expressao)
		ev.append(fala)
		_evento_fala_emitido = idx
	if fim and not _fim_emitido:
		_fim_emitido = true
		ev.append({"tipo": "fim", "pulada": pulada})
var _fim_emitido: bool = false

func _mover_atores(h: float) -> void:
	var feitos: Array = []
	for m in movimentos:
		var pos: Vector2 = atores[m.ator]
		var d: Vector2 = (m.para as Vector2) - pos
		var passo: float = float(m.vel) * h
		if d.length() <= passo:
			atores[m.ator] = m.para
			feitos.append(m)
		else:
			atores[m.ator] = pos + d.normalized() * passo
	for m in feitos:
		movimentos.erase(m)

func _ator_chegou(ator: String) -> bool:
	for m in movimentos:
		if String(m.ator) == ator:
			return false
	return true

## O jogador confirma a fala atual (toque/botao); segue para o proximo passo.
func confirmar() -> void:
	if aguarda_fala and not fim:
		aguarda_fala = false
		falas_vistas += 1
		idx += 1
		_entrar_passo()

## Pula a cena: aplica o estado final (atores no destino, camera no ultimo foco) sem falas nem esperas.
func pular() -> Array:
	var ev: Array = []
	if fim:
		_coleta_eventos(ev)
		return ev
	pulada = true
	aguarda_fala = false
	for m in movimentos:
		atores[m.ator] = m.para
	movimentos = []
	while idx < passos.size():
		var p: Dictionary = passos[idx]
		match String(p.t):
			"camera":
				camera = _v(p.foco)
			"mover":
				atores[String(p.ator)] = _v(p.para)
			"fim":
				fim = true
		if fim:
			break
		idx += 1
	fim = true
	_coleta_eventos(ev)
	return ev

func para_dict() -> Dictionary:
	var mv: Array = []
	for m in movimentos:
		mv.append({"ator": m.ator, "para": [m.para.x, m.para.y], "vel": m.vel})
	var at: Dictionary = {}
	for k in atores.keys():
		at[k] = [atores[k].x, atores[k].y]
	return {"id": id, "idx": idx, "t": t_passo, "atores": at, "camera": [camera.x, camera.y], "camera_de": [camera_de.x, camera_de.y], "camera_para": [camera_para.x, camera_para.y],
		"camera_dur": camera_dur, "mov": mv, "fala": aguarda_fala, "fim": fim, "pulada": pulada, "falas": falas_vistas, "fala_emitida": _evento_fala_emitido, "fim_emitido": _fim_emitido}

## Retoma a partir do progresso salvo; `dados` = a mesma definicao da cena. "" se ok.
func de_dict(dados: Dictionary, s: Variant) -> String:
	if not s is Dictionary or String(s.get("id", "")) != String(dados.get("id", "")):
		return "progresso de outra cena"
	var n: int = (dados.passos as Array).size()
	if not (s.get("idx", -1) is int or s.get("idx", -1) is float) or int(s.idx) < 0 or int(s.idx) >= n:
		return "indice de passo invalido"
	iniciar(dados)
	idx = int(s.idx)
	t_passo = float(s.t)
	for k in s.atores.keys():
		if not atores.has(String(k)) or not _celula_ok(s.atores[k]):
			return "ator invalido no progresso"
		atores[String(k)] = _v(s.atores[k])
	camera = _v(s.camera)
	camera_de = _v(s.camera_de)
	camera_para = _v(s.camera_para)
	camera_dur = float(s.camera_dur)
	movimentos = []
	for m in s.mov:
		if not atores.has(String(m.ator)) or not _celula_ok(m.para):
			return "movimento invalido no progresso"
		movimentos.append({"ator": String(m.ator), "para": _v(m.para), "vel": float(m.vel)})
	aguarda_fala = bool(s.fala)
	fim = bool(s.fim)
	pulada = bool(s.pulada)
	falas_vistas = int(s.falas)
	_evento_fala_emitido = int(s.fala_emitida)
	_fim_emitido = bool(s.get("fim_emitido", false))
	return ""
