extends Node
## Audio do jogo: SFX por evento, passos por superficie, ambiencias em camadas (vento/chuva/grilos/lagoa), passaros e galinhas esporadicos e musica diurna/noturna com crossfade.
## Barramentos Musica/Ambiente/Efeitos com volume persistido. Acervo WAV em audio/MANIFEST.json e trilha original em audio/ilha/.
const Defs = preload("res://scripts/sim/defs.gd")
const DIR: String = "res://audio/"
const BUSES := {"musica": "Musica", "ambiente": "Ambiente", "efeitos": "Efeitos"}
## evento do log da FarmSim -> som (prefixos terminam em "_")
const LOG_SOM := {"lavrar": "enxada", "regar": "regador", "encher": "encher", "plantar": "plantar", "colher": "colher", "colher_flor": "flor", "colher_fruta": "colher", "ovos": "ovo",
	"alimentar": "racao", "remessa": "moeda", "chocar": "ovo", "pescar": "pesca_lancar", "entrou_casa": "porta", "saiu_casa": "porta", "entrou_mercearia": "porta", "saiu_mercearia": "porta", "dormiu": "dormir", "dormiu_tarde": "dormir",
	"pinto_nasceu": "pinto_0", "pinto_cresceu": "galinha_1", "virou_estacao": "nivel"}
const LOG_PREFIXO := {"comprou_": "moeda", "comeu_": "comer", "cozinhou_": "cozinhar", "pescou_": "pesca_pegou", "nivel_": "nivel", "presenteou_": "flor", "missao:": "nivel"}
const AMBIENTES := ["vento", "chuva", "grilos", "lagoa"]
const MUSICAS := ["musica_dia", "musica_noite"]
const ESTACOES := ["primavera", "verao", "outono", "inverno"]
const TEMAS := {"feminino":"rio", "masculino":"banca"}
const CANTOS := ["canto_pomar", "canto_lago", "canto_praca", "canto_nascente", "canto_enseada", "canto_clareira"]
const Seroes = preload("res://scripts/sim/seroes.gd")
const SEROES := ["serao_roca", "serao_aves", "serao_pesca", "serao_cozinha", "serao_pomar", "serao_vila", "serao_viveiro", "serao_mares"]
const ALBUM := CANTOS + SEROES
var cancioneiro := ""
var _retomar := ""
var _volume_retomar := 0.0
var cfg: Dictionary = {}
var tocados: Array = []                 # [{nome, t}] (aparado): serve de prova nos testes e de depuracao
var faltando: Array = []
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _cache: Dictionary = {}
var _pool: Array = []
var _amb: Dictionary = {}               # nome -> {player, vol}
var _mus: Dictionary = {}               # nome -> {player, vol}
var _passo_t: float = 0.0
var _ave_t: float = 6.0
var _galo_t: float = 12.0
var _distancias: Dictionary = {}  # água estática do mapa, uma consulta por célula visitada
var _inverno := false
var _agua: Array = []                   # celulas de agua para o som da lagoa
var _coop: Vector2 = Vector2(-999, -999)
var ambiente_alvo: Dictionary = {}      # nome -> volume linear alvo (0..1), exposto para testes
var musica_alvo: String = ""

func iniciar(config: Dictionary, layout: Object) -> void:
	_agua.clear()
	_distancias.clear()
	cfg = config
	rng.seed = 12345
	for k in BUSES.keys():
		var nome: String = BUSES[k]
		if AudioServer.get_bus_index(nome) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, nome)
		definir_volume(k, float(cfg.get("vol_" + k, 0.8)))
	for i in range(8):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = BUSES.efeitos
		add_child(p)
		_pool.append(p)
	for n in AMBIENTES:
		_amb[n] = _novo_loop(n, BUSES.ambiente)
	for n in MUSICAS:
		_mus[n] = _novo_loop(n, BUSES.musica)
	for y in range(layout.h):
		for x in range(layout.w):
			if layout.terreno(Vector2i(x, y)) == "w":
				_agua.append(Vector2i(x, y))
	for o in layout.objects:
		if String(o.tipo) == "galinheiro":
			_coop = Vector2((int(o.x) + 2) * Defs.TILE, int(o.y) * Defs.TILE)

func _novo_loop(nome: String, bus: String) -> Dictionary:
	var p: AudioStreamPlayer = AudioStreamPlayer.new()
	p.bus = bus
	if nome in ESTACOES or nome in TEMAS.values() or nome in ALBUM:
		var caminho := DIR + "ilha/" + nome + ".ogg"
		var faixa := load(caminho) as AudioStreamOggVorbis if ResourceLoader.exists(caminho) else null
		if faixa:
			faixa.loop = true
			p.stream = faixa
		else:
			faltando.append(nome)
	else:
		p.stream = _som(nome, true)
	p.volume_db = -80.0
	add_child(p)
	return {"player": p, "vol": 0.0}

func _som(nome: String, em_loop: bool = false) -> AudioStream:
	var chave: String = nome + ("#loop" if em_loop else "")
	if _cache.has(chave):
		return _cache[chave]
	var caminho: String = DIR + nome + ".wav"
	var s: AudioStreamWAV = load(caminho) as AudioStreamWAV if ResourceLoader.exists(caminho) else null
	if s == null:
		if not nome in faltando:
			faltando.append(nome)
		return null
	if em_loop:
		s = s.duplicate() as AudioStreamWAV
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = s.data.size() / 2          # 16 bit mono
	_cache[chave] = s
	return s

func definir_volume(chave: String, v: float) -> void:
	var idx: int = AudioServer.get_bus_index(BUSES[chave])
	if idx < 0:
		return
	cfg["vol_" + chave] = clampf(v, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, v <= 0.001)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(v, 0.001)))

func tocar(nome: String, db: float = 0.0, variar: bool = true) -> bool:
	var s: AudioStream = _som(nome)
	if s == null:
		return false
	tocados.append({"nome": nome, "t": Time.get_ticks_msec()})
	if tocados.size() > 300:
		tocados = tocados.slice(-150)
	for p in _pool:
		if not p.playing:
			p.stream = s
			p.volume_db = db
			p.pitch_scale = rng.randf_range(0.94, 1.06) if variar else 1.0
			p.play()
			return true
	return true                              # pool cheio: o som e descartado mas fica registrado (nao ha enfileiramento infinito)

func clique() -> void:
	tocar("clique", -8.0, false)

## Converte um evento do log da simulacao em som. Devolve o nome tocado ou "".
func evento(e: String) -> String:
	var n: String = String(LOG_SOM.get(e, ""))
	if n == "":
		for pre in LOG_PREFIXO.keys():
			if e.begins_with(pre):
				n = String(LOG_PREFIXO[pre])
	if n == "":
		return ""
	tocar(n)
	return n

func _superficie(sim: Object) -> String:
	if sim.loc != "fazenda":
		return "passo_madeira"
	return "passo_terra" if sim.lay.terreno(sim.celula()) == "p" else "passo_grama"

func hora(sim: Object) -> float:
	return fposmod(sim.minute / 60.0, 24.0)

func _dist_agua(sim: Object) -> float:
	var c: Vector2i = sim.celula()
	if _inverno != (sim.estacao() == 3):
		_inverno = sim.estacao() == 3
		_distancias.clear()
	if _distancias.has(c):
		return _distancias[c]
	var melhor: float = 999.0
	for a in _agua:
		if _inverno and sim.lay.congela(a):
			continue
		var d: float = Vector2(a - c).length()
		if d < melhor:
			melhor = d
	_distancias[c] = melhor
	return melhor

## Chamado todo quadro pelo jogo. `andando`: o jogador realmente se moveu neste quadro.
func atualizar(dt: float, sim: Object, andando: bool) -> void:
	var fora: bool = sim.loc == "fazenda"
	var h: float = hora(sim)
	var noite: bool = h < 5.5 or h >= 19.5
	# passos: cadencia fixa enquanto anda (para ao parar)
	if andando:
		_passo_t -= dt
		if _passo_t <= 0.0:
			_passo_t = 0.31
			tocar("%s_%d" % [_superficie(sim), rng.randi() % 3], -6.0)
	else:
		_passo_t = 0.0
	# ambiencias
	var chuva: bool = sim.clima == "chuva"
	ambiente_alvo = {
		"vento": 0.0 if not fora else (0.18 if noite else 0.32) * (1.4 if sim.clima in ["nublado", "neve"] else 1.0),
		"chuva": (0.75 if fora else 0.3) if chuva else 0.0,
		"grilos": 0.4 if (fora and noite and not chuva and sim.clima != "neve" and sim.estacao() != 3) else 0.0,
		"lagoa": clampf(1.0 - (_dist_agua(sim) - 2.0) / 9.0, 0.0, 1.0) * 0.55 if fora else 0.0,
	}
	for n in AMBIENTES:
		_fade(_amb[n], float(ambiente_alvo[n]), dt, 1.2)
	# musica: dia/noite com crossfade; mais baixa dentro de casa e na chuva
	var base: float = 0.5 * (0.7 if not fora else 1.0) * (0.7 if chuva else 1.0)
	var faixa := "musica_noite" if noite else "musica_dia"
	if not noite and not sim.carreira.is_empty():
		faixa = ESTACOES[sim.estacao()]
		# A primeira manhã continua o tema da carta. Pular a apresentação
		# leva diretamente à faixa da estação. A chuva deixa ouvir o telhado.
		if sim.historia_guiada() and not sim.carreira.pular_intro and sim.day == 1 and h < 9.0:
			faixa = TEMAS[sim.avatar]
		elif chuva:
			faixa = "musica_dia"
	_misturar(faixa,base,dt)
	# eventos esporadicos
	if fora and not noite and not chuva and sim.clima != "neve":
		_ave_t -= dt
		if _ave_t <= 0.0:
			_ave_t = rng.randf_range(7.0, 17.0)
			tocar("passaro_%d" % (rng.randi() % 3), -12.0)
	if fora and sim.galinhas > 0 and not chuva and not noite:
		_galo_t -= dt
		if _galo_t <= 0.0:
			_galo_t = rng.randf_range(9.0, 22.0)
			var d: float = sim.pos.distance_to(_coop)
			if d < 190.0:
				tocar("pinto_%d" % (rng.randi() % 2) if (sim.pintos.size() > 0 and rng.randf() < 0.5) else "galinha_%d" % (rng.randi() % 3), lerpf(-6.0, -20.0, clampf(d / 190.0, 0.0, 1.0)))

## Nos diálogos o mundo está pausado. Só avançar a música da carta
## ou da lembrança pessoal, sem passos, fauna ou tempo de simulação.
func atualizar_abertura(dt: float, sim: Object) -> void:
	if cancioneiro != "":
		_misturar(cancioneiro, 0.43, dt, 2.5)
		return
	if _retomar != "":
		_misturar(_retomar, _volume_retomar, dt, 2.5)
		if is_equal_approx(volume_atual(_retomar), _volume_retomar) and not _ha_canto():
			_retomar = ""
		return
	if sim.carreira.is_empty() or not sim.historia_guiada():
		return
	var marco: String = sim.prog.proxima_historia()
	if "intro" not in sim.prog.historia_vista or marco in ["lembranca_origem","epilogo_origem"] or marco.begins_with("lua_") or marco.begins_with("banca_"):
		_misturar(TEMAS[sim.avatar], 0.36, dt)

## A página pausa a simulação. A seleção nunca muda o relógio nem o volume salvo.
func selecionar_canto(id: String, sim: Object) -> bool:
	if id == "":
		cancioneiro = ""
		return true
	if id in SEROES:
		if not Seroes.liberado(sim, id.trim_prefix("serao_")):
			return false
	elif id not in CANTOS or not preload("res://scripts/sim/cancoes_ilha.gd").liberada(sim, id):
		return false
	if not _mus.has(id):
		_mus[id] = _novo_loop(id, BUSES.musica)
	if _mus[id].player.stream == null:
		_mus[id].player.queue_free()
		_mus.erase(id)
		return false
	if cancioneiro == "" and _retomar == "":
		_retomar = musica_alvo if musica_alvo != "" else "musica_dia"
		_volume_retomar = maxf(0.18, volume_atual(_retomar))
	cancioneiro = id
	return true

func _ha_canto() -> bool:
	for id in ALBUM:
		if _mus.has(id):
			return true
	return false

func fechar_cancioneiro() -> void:
	cancioneiro = ""
	_retomar = ""

func _misturar(faixa: String, base: float, dt: float, taxa: float = 0.35) -> void:
	# Carregamento sob demanda. Só as duas faixas da transição decodificam.
	if not _mus.has(faixa):
		_mus[faixa] = _novo_loop(faixa, BUSES.musica)
	musica_alvo = faixa if _mus[faixa].player.stream != null else "musica_dia"
	for n in _mus:
		if n == musica_alvo or _mus[n].vol > 0:
			_fade(_mus[n], base if n == musica_alvo else 0.0, dt, taxa)
	# Libera o áudio comprimido das canções anteriores depois do fade no celular.
	for id in ALBUM:
		if id != musica_alvo and _mus.has(id) and _mus[id].vol <= 0.0:
			_mus[id].player.queue_free()
			_mus.erase(id)

func _fade(l: Dictionary, alvo: float, dt: float, taxa: float) -> void:
	var v: float = move_toward(float(l.vol), alvo, taxa * dt * maxf(alvo, 0.3))
	l.vol = v
	var p: AudioStreamPlayer = l.player
	if p.stream == null:
		return
	if v <= 0.002:
		if p.playing:
			p.stop()
		return
	p.volume_db = linear_to_db(v)
	if not p.playing:
		p.play()

func volume_atual(nome: String) -> float:
	if _amb.has(nome):
		return float(_amb[nome].vol)
	if _mus.has(nome):
		return float(_mus[nome].vol)
	return 0.0
