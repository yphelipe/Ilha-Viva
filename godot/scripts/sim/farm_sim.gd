extends RefCounted
## Simulação pura da fazenda (sem cena): estado, movimento por colisão em grade, ferramentas, cultivo, tempo, sono, galinheiro, remessa, salvamento.
## Tudo que o jogador faz passa por aqui, então é testável em headless (positivo e negativo).
const Defs = preload("res://scripts/sim/defs.gd")
const Layout = preload("res://scripts/sim/layout.gd")

var lay: Object
var day: int = 1
var minute: float = float(Defs.DAY_START_MIN)
var gold: int = 100
var energy: int = Defs.ENERGY_MAX
var water: int = Defs.CAN_CAPACITY
var tool_idx: int = 0
var inv: Dictionary = {"semente_nabo": 12, "nabo": 0, "ovo": 0}
var soil: Dictionary = {}                 # Vector2i -> {"lavrado":bool,"molhado":bool,"cultura":String,"idade":int}
var remessa: Dictionary = {}              # item -> quantidade (vendida ao dormir)
var ovos_prontos: int = 0
var galinhas: int = 2
var loc: String = "fazenda"               # fazenda | casa
var pos: Vector2 = Vector2.ZERO          # px do PÉ do jogador (centro da base), no espaço da localização atual
var facing: String = "baixo"
var log: Array = []                       # eventos recentes ("lavrou", "plantou"...) para feedback e testes
var dormiu_tarde: bool = false

func _init(layout: Object = null) -> void:
	lay = layout if layout != null else Layout.carregar()
	pos = _centro(lay.spawn)

static func _centro(c: Vector2i) -> Vector2:
	return Vector2(c.x * Defs.TILE + Defs.TILE * 0.5, c.y * Defs.TILE + Defs.TILE - 2)

static func cell_of(p: Vector2) -> Vector2i:
	return Vector2i(int(floorf(p.x / Defs.TILE)), int(floorf((p.y - 1.0) / Defs.TILE)))

func tool_name() -> String:
	return Defs.TOOLS[tool_idx]

func next_tool() -> void:
	tool_idx = (tool_idx + 1) % Defs.TOOLS.size()

# ---------------------------------------------------------------- movimento
func bloqueada(c: Vector2i) -> bool:
	return lay.bloqueada(c) if loc == "fazenda" else lay.sala_bloqueada(c)

## caixa do pé: 10 px de largura x 6 px de altura (centrada em pos); bloqueia se algum canto cair numa célula bloqueada.
func _pe_livre(p: Vector2) -> bool:
	for dx in [-5.0, 4.99]:
		for dy in [-5.0, -0.01]:
			if bloqueada(cell_of(p + Vector2(dx, dy + 1.0))):
				return false
	return true

## Passos de no máximo 1 px por eixo impedem saltar uma célula bloqueada.
## Aproximação do contato evita sobras dependentes do FPS; eixo sem deslocamento
## não conta como caminhada. Joystick parcial preserva sua intensidade.
func _mover_eixo(delta: Vector2) -> bool:
	if delta == Vector2.ZERO:
		return false
	var destino: Vector2 = pos + delta
	if _pe_livre(destino):
		pos = destino
		return true
	var lo: float = 0.0
	var hi: float = 1.0
	for i in range(12):
		var meio: float = (lo + hi) * 0.5
		if _pe_livre(pos + delta * meio):
			lo = meio
		else:
			hi = meio
	if delta.length() * lo < 0.001:
		return false
	pos += delta * lo
	return true

func mover(dir: Vector2, dt: float, vel: float = 70.0) -> bool:
	if not dir.is_finite() or not is_finite(dt) or not is_finite(vel) or dir == Vector2.ZERO or dt <= 0.0 or vel <= 0.0:
		return false
	if absf(dir.x) > absf(dir.y):
		facing = "dir" if dir.x > 0 else "esq"
	else:
		facing = "baixo" if dir.y > 0 else "cima"
	# Após uma pausa longa, não compensar o tempo perdido com um salto.
	var passo: Vector2 = dir.limit_length(1.0) * minf(vel, 256.0) * minf(dt, 0.25)
	var n: int = maxi(1, ceili(maxf(absf(passo.x), absf(passo.y))))
	var delta: Vector2 = passo / float(n)
	var movido: bool = false
	var local_inicial: String = loc
	for i in range(n):
		var mx: bool = _mover_eixo(Vector2(delta.x, 0.0))
		var my: bool = _mover_eixo(Vector2(0.0, delta.y))
		if not mx and not my:
			break
		movido = true
		_gatilhos_de_passo()
		if loc != local_inicial:
			break
	return movido

func celula() -> Vector2i:
	return cell_of(pos)

func alvo() -> Vector2i:
	return celula() + Defs.DIRS[facing]

func _gatilhos_de_passo() -> void:
	var c: Vector2i = celula()
	if loc == "fazenda":
		var g: Dictionary = lay.gatilho(c)
		if g.get("tipo", "") == "entrar_casa":
			loc = "casa"
			pos = _centro(Vector2i(int(lay.interior.spawn[0]), int(lay.interior.spawn[1])))
			facing = "cima"
			log.append("entrou_casa")
	else:
		if lay.sala_saida(c):
			loc = "fazenda"
			pos = _centro(Vector2i(7, 9))
			facing = "baixo"
			log.append("saiu_casa")

# ---------------------------------------------------------------- tempo
func avancar_minutos(m: float) -> void:
	minute += m
	if minute >= float(Defs.DAY_END_MIN):
		dormir(true)

func hora_texto() -> String:
	var t: int = int(minute) % (24 * 60)
	return "%02d:%02d" % [t / 60, (t % 60) / 10 * 10]

# ---------------------------------------------------------------- contexto e ferramentas
## O que acontece se o jogador usar a ferramenta atual / interagir na célula alvo. {tipo, rotulo, ok}
func contexto() -> Dictionary:
	var c: Vector2i = alvo()
	if loc == "casa":
		if lay.sala_cama(c):
			return {"tipo": "dormir", "rotulo": "Dormir", "ok": true}
		return {"tipo": "nada", "rotulo": "", "ok": false}
	var g: Dictionary = lay.gatilho(c)
	if g.get("tipo", "") == "galinheiro":
		return {"tipo": "ovos", "rotulo": "Pegar ovos (%d)" % ovos_prontos, "ok": ovos_prontos > 0}
	if g.get("tipo", "") == "remessa":
		var n: int = int(inv.get("nabo", 0)) + int(inv.get("ovo", 0))
		return {"tipo": "remessa", "rotulo": "Despachar (%d)" % n, "ok": n > 0}
	var terr: String = lay.terreno(c)
	var s: Dictionary = soil.get(c, {})
	match tool_name():
		"enxada":
			if terr == "f" and not s.get("lavrado", false) and lay.objeto_em(c) == "":
				return {"tipo": "lavrar", "rotulo": "Lavrar", "ok": true}
		"regador":
			if terr == "w":
				return {"tipo": "encher", "rotulo": "Encher regador", "ok": water < Defs.CAN_CAPACITY}
			if s.get("lavrado", false) and not s.get("molhado", false):
				return {"tipo": "regar", "rotulo": "Regar", "ok": water > 0}
		"sementes":
			if s.get("lavrado", false) and String(s.get("cultura", "")) == "":
				return {"tipo": "plantar", "rotulo": "Plantar nabo", "ok": int(inv.semente_nabo) > 0}
		"mao":
			var cu: String = String(s.get("cultura", ""))
			if cu != "":
				var madura: bool = int(s.idade) >= int(Defs.CROPS[cu].dias)
				return {"tipo": "colher", "rotulo": "Colher" if madura else "Crescendo", "ok": madura}
	return {"tipo": "nada", "rotulo": "", "ok": false}

## Usa a ferramenta/interação no alvo. Devolve {ok, tipo, motivo}. Nunca muda o estado quando falha.
func usar() -> Dictionary:
	var ctx: Dictionary = contexto()
	var tipo: String = String(ctx.tipo)
	if tipo == "nada":
		return {"ok": false, "tipo": "nada", "motivo": "nada_aqui"}
	if not ctx.ok:
		return {"ok": false, "tipo": tipo, "motivo": _motivo(tipo)}
	var custo: int = int(Defs.ENERGY_COST.get(tool_name(), 0)) if tipo in ["lavrar", "regar", "plantar"] else 0
	if custo > energy:
		return {"ok": false, "tipo": tipo, "motivo": "sem_energia"}
	var c: Vector2i = alvo()
	var s: Dictionary = soil.get(c, {"lavrado": false, "molhado": false, "cultura": "", "idade": 0})
	match tipo:
		"lavrar":
			s.lavrado = true
			soil[c] = s
		"encher":
			water = Defs.CAN_CAPACITY
		"regar":
			s.molhado = true
			soil[c] = s
			water -= 1
		"plantar":
			s.cultura = "nabo"
			s.idade = 0
			soil[c] = s
			inv.semente_nabo = int(inv.semente_nabo) - 1
		"colher":
			var cu: String = String(s.cultura)
			inv[Defs.CROPS[cu].item] = int(inv.get(Defs.CROPS[cu].item, 0)) + 1
			s.cultura = ""
			s.idade = 0
			soil[c] = s
		"ovos":
			inv.ovo = int(inv.ovo) + ovos_prontos
			ovos_prontos = 0
		"remessa":
			for k in ["nabo", "ovo"]:
				if int(inv.get(k, 0)) > 0:
					remessa[k] = int(remessa.get(k, 0)) + int(inv[k])
					inv[k] = 0
		"dormir":
			dormir(false)
	energy -= custo
	log.append(tipo)
	return {"ok": true, "tipo": tipo, "motivo": ""}

func _motivo(tipo: String) -> String:
	match tipo:
		"regar": return "regador_vazio"
		"plantar": return "sem_sementes"
		"colher": return "ainda_crescendo"
		"ovos": return "sem_ovos"
		"remessa": return "nada_para_despachar"
		"encher": return "regador_cheio"
	return "invalido"

# ---------------------------------------------------------------- fim do dia
## Dormir: cultivos regados crescem 1 dia, solo seca, ovos novos, remessa é vendida, energia volta. `tarde` = desmaiou às 02:00.
func dormir(tarde: bool) -> void:
	for c in soil.keys():
		var s: Dictionary = soil[c]
		if String(s.cultura) != "" and s.molhado:
			s.idade = int(s.idade) + 1
		s.molhado = false
		soil[c] = s
	var venda: int = 0
	for k in remessa.keys():
		venda += int(remessa[k]) * (int(Defs.CROPS.nabo.venda) if k == "nabo" else Defs.EGG_PRICE)
	gold += venda
	remessa.clear()
	ovos_prontos = galinhas
	day += 1
	minute = float(Defs.DAY_START_MIN)
	energy = Defs.ENERGY_MAX / 2 if tarde else Defs.ENERGY_MAX
	water = Defs.CAN_CAPACITY
	dormiu_tarde = tarde
	if loc == "casa" or tarde:
		loc = "casa"
		pos = _centro(Vector2i(int(lay.interior.cama_pe[0]), int(lay.interior.cama_pe[1])))
		facing = "baixo"
	log.append("dormiu_tarde" if tarde else "dormiu")

# ---------------------------------------------------------------- salvamento
func para_dict() -> Dictionary:
	var sl: Array = []
	for c in soil.keys():
		var s: Dictionary = soil[c]
		sl.append([c.x, c.y, 1 if s.lavrado else 0, 1 if s.molhado else 0, String(s.cultura), int(s.idade)])
	return {"versao": Defs.SAVE_VERSION, "dia": day, "minuto": minute, "ouro": gold, "energia": energy, "agua": water, "ferramenta": tool_idx,
			"inv": inv.duplicate(), "remessa": remessa.duplicate(), "ovos": ovos_prontos, "galinhas": galinhas, "loc": loc,
			"pos": [pos.x, pos.y], "facing": facing, "solo": sl}

## Valida um dicionário de save SEM tocar no estado. Devolve "" se válido, senão o motivo.
static func validar(d: Variant) -> String:
	if not d is Dictionary:
		return "raiz nao e objeto"
	for k in ["versao", "dia", "minuto", "ouro", "energia", "agua", "ferramenta", "inv", "remessa", "ovos", "galinhas", "loc", "pos", "facing", "solo"]:
		if not d.has(k):
			return "campo ausente: " + k
	if int(d.versao) != Defs.SAVE_VERSION:
		return "versao desconhecida: %s" % str(d.versao)
	if int(d.dia) < 1 or float(d.minuto) < 0.0 or float(d.minuto) > float(Defs.DAY_END_MIN) + 1.0:
		return "tempo fora de faixa"
	if int(d.energia) < 0 or int(d.energia) > Defs.ENERGY_MAX or int(d.agua) < 0 or int(d.agua) > Defs.CAN_CAPACITY or int(d.ouro) < 0:
		return "recursos fora de faixa"
	if int(d.ferramenta) < 0 or int(d.ferramenta) >= Defs.TOOLS.size():
		return "ferramenta invalida"
	if not (d.loc in ["fazenda", "casa"]) or not (d.facing in Defs.DIRS.keys()):
		return "localizacao/direcao invalida"
	if not d.pos is Array or d.pos.size() != 2 or not is_finite(float(d.pos[0])) or not is_finite(float(d.pos[1])):
		return "posicao invalida"
	if not d.inv is Dictionary or not d.remessa is Dictionary or not d.solo is Array:
		return "tipos invalidos"
	for k in d.inv.keys():
		if int(d.inv[k]) < 0:
			return "inventario negativo"
	for s in d.solo:
		if not s is Array or s.size() != 6:
			return "linha de solo malformada"
		var cu: String = String(s[4])
		if cu != "" and not Defs.CROPS.has(cu):
			return "cultura desconhecida: " + cu
		if int(s[5]) < 0 or int(s[5]) > 99:
			return "idade de cultura invalida"
	return ""

## Carrega de um dicionário já validado. Devolve "" ou o motivo; em caso de erro o estado atual não é alterado.
func de_dict(d: Variant) -> String:
	var motivo: String = validar(d)
	if motivo != "":
		return motivo
	day = int(d.dia); minute = float(d.minuto); gold = int(d.ouro); energy = int(d.energia); water = int(d.agua); tool_idx = int(d.ferramenta)
	inv = {"semente_nabo": 0, "nabo": 0, "ovo": 0}
	for k in d.inv.keys():
		inv[k] = int(d.inv[k])
	remessa = {}
	for k in d.remessa.keys():
		remessa[k] = int(d.remessa[k])
	ovos_prontos = int(d.ovos); galinhas = int(d.galinhas); loc = String(d.loc); facing = String(d.facing)
	pos = Vector2(float(d.pos[0]), float(d.pos[1]))
	soil = {}
	for s in d.solo:
		soil[Vector2i(int(s[0]), int(s[1]))] = {"lavrado": int(s[2]) == 1, "molhado": int(s[3]) == 1, "cultura": String(s[4]), "idade": int(s[5])}
	return ""

const SAVE_PATH: String = "user://save_slot1.json"

## Salva de forma atômica (escreve .tmp e renomeia): uma queda no meio não corrompe o save anterior.
func salvar(path: String = SAVE_PATH) -> bool:
	var tmp: String = path + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	var conteudo: String = JSON.stringify(para_dict())
	f.store_string(conteudo)
	f.flush()
	var erro: Error = f.get_error()
	f.close()
	if erro != OK or FileAccess.get_file_as_string(tmp) != conteudo:
		return false
	return _publicar_save(tmp, path)

## Não apagar o destino: DirAccess.rename_absolute substitui o arquivo existente.
## A gravação temporária precisa existir antes de tentar publicá-la.
static func _publicar_save(tmp: String, path: String) -> bool:
	if not FileAccess.file_exists(tmp):
		return false
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path)) == OK

func carregar(path: String = SAVE_PATH) -> String:
	if not FileAccess.file_exists(path):
		return "sem save"
	var j: JSON = JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK:
		return "json invalido"
	return de_dict(j.data)
