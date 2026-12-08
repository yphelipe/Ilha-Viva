extends SceneTree
## Audio: integridade dos arquivos (manifesto/hash/loop), mapeamento evento->som, passos por superficie, ambiencias por clima/hora/local, musica dia/noite, volumes e falhas.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const AudioManager = preload("res://scripts/audio/audio_manager.gd")
var checks: int = 0
var falhas: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	call_deferred("rodar")

## Le o WAV de origem (PCM 16 bit, cabecalho de 44 bytes): o importador do Godot comprime (QOA), entao a prova de integridade e feita no arquivo-fonte.
func _bytes(nome: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes("res://audio/" + nome)

func _picos(b: PackedByteArray) -> Array:
	var n: int = (b.size() - 44) / 2
	var pico: float = 0.0
	var soma: float = 0.0
	for i in range(n):
		var v: float = float(b.decode_s16(44 + i * 2)) / 32768.0
		pico = maxf(pico, absf(v))
		soma += v
	return [pico, soma / float(maxi(1, n)), float(b.decode_s16(44)) / 32768.0, float(b.decode_s16(44 + (n - 1) * 2)) / 32768.0, n]

func _sim_em(cel: Vector2i, minuto: float, clima: String) -> Object:
	var s = FarmSim.new()
	s.clima_forcado = clima
	s.clima = clima
	s.pos = FarmSim._centro(cel)
	s.minute = minuto
	return s

func _nao_agua_longe(s: Object) -> Vector2i:
	var melhor := Vector2i.ZERO
	var dmax: float = 0.0
	for y in range(s.lay.h):
		for x in range(s.lay.w):
			var c := Vector2i(x, y)
			if s.lay.bloqueada(c):
				continue
			var d: float = 99.0
			for yy in range(s.lay.h):
				for xx in range(0, s.lay.w, 1):
					if s.lay.terreno(Vector2i(xx, yy)) == "w":
						d = minf(d, Vector2(Vector2i(xx, yy) - c).length())
			if d > dmax:
				dmax = d; melhor = c
	return melhor

func rodar() -> void:
	var man: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://audio/MANIFEST.json"))
	check(man is Dictionary and man.has("arquivos") and String(man.aviso).contains("SINTETICO"), "manifesto declara audio sintetico provisorio")
	# ---- integridade
	var lista: Dictionary = man.arquivos
	check(lista.size() >= 40, "manifesto lista os sons (%d)" % lista.size())
	var ruins: Array = []
	for nome in lista.keys():
		var s: AudioStreamWAV = load("res://audio/" + nome) as AudioStreamWAV
		if s == null:
			ruins.append(nome + ":nao carrega no motor")
			continue
		var bytes: PackedByteArray = _bytes(nome)
		var p: Array = _picos(bytes)
		if p[0] < 0.1 or p[0] > 0.99:
			ruins.append("%s:pico %.2f" % [nome, p[0]])
		if absf(p[1]) > 0.05:
			ruins.append("%s:dc %.3f" % [nome, p[1]])
		if lista[nome].loop and absf(p[2] - p[3]) > 0.12:
			ruins.append("%s:loop estala %.3f" % [nome, absf(p[2] - p[3])])
		var h: HashingContext = HashingContext.new()
		h.start(HashingContext.HASH_SHA256)
		h.update(bytes.slice(44))
		if h.finish().hex_encode().substr(0, 16) != String(lista[nome].sha256):
			ruins.append(nome + ":hash difere do manifesto")
		var dur: float = float(p[4]) / 22050.0
		if dur < 0.04 or dur > 40.0 or absf(dur - float(lista[nome].duracao_s)) > 0.02:
			ruins.append("%s:duracao %.2f" % [nome, dur])
	check(ruins.is_empty(), "todos os sons carregam, nao estao mudos/estourados, sem DC, loops sem estalo e hash confere: " + str(ruins))
	# ---- manager
	var s0 = FarmSim.new()
	var cfg: Dictionary = {"vol_musica": 0.8, "vol_ambiente": 0.8, "vol_efeitos": 0.8}
	var a = AudioManager.new()
	root.add_child(a)
	a.iniciar(cfg, s0.lay)
	check(a.faltando.is_empty(), "manager carrega todos os sons que usa: " + str(a.faltando))
	for k in ["Musica", "Ambiente", "Efeitos"]:
		check(AudioServer.get_bus_index(k) >= 0, "barramento %s existe" % k)
	# ---- mapeamento evento -> som (os eventos reais que a FarmSim emite)
	var eventos: Array = ["lavrar", "regar", "encher", "plantar", "colher", "colher_flor", "ovos", "alimentar", "remessa", "chocar", "pescar", "entrou_casa", "saiu_casa", "dormiu", "dormiu_tarde",
		"pinto_nasceu", "pinto_cresceu", "virou_estacao", "comprou_galinha", "comeu_nabo", "cozinhou_omelete", "pescou_truta", "nivel_pesca", "presenteou_teo"]
	var sem_som: Array = []
	for e in eventos:
		var tocado: String = a.evento(e)
		if tocado == "" or not lista.has(tocado + ".wav"):
			sem_som.append(e)
	check(sem_som.is_empty(), "todo evento relevante tem som existente: " + str(sem_som))
	check(a.evento("evento_inexistente") == "" and a.evento("entrega") == "", "evento sem som mapeado nao toca nada")
	var antes: int = a.tocados.size()
	check(not a.tocar("som_que_nao_existe") and a.tocados.size() == antes and "som_que_nao_existe" in a.faltando, "som ausente: falha limpa, nao registra e e reportado")
	# pool nunca estoura memoria
	for i in range(500):
		a.tocar("clique")
	check(a.tocados.size() <= 300, "registro de sons e aparado (%d)" % a.tocados.size())
	# ---- passos por superficie
	a.tocados.clear()
	var grama: Vector2i = Vector2i(-1, -1)
	var caminho: Vector2i = Vector2i(-1, -1)
	for y in range(s0.lay.h):
		for x in range(s0.lay.w):
			var c := Vector2i(x, y)
			if s0.lay.bloqueada(c):
				continue
			if s0.lay.terreno(c) == "g" and grama.x < 0:
				grama = c
			if s0.lay.terreno(c) == "p" and caminho.x < 0:
				caminho = c
	var sg = _sim_em(grama, 600.0, "sol")
	for i in range(30):
		a.atualizar(0.1, sg, true)
	var nomes: Array = a.tocados.map(func(t: Dictionary) -> String: return String(t.nome))
	var passos: Array = nomes.filter(func(n: String) -> bool: return n.begins_with("passo_"))
	check(passos.size() >= 8 and passos.size() <= 12, "caminhar 3 s na grama: ~1 passo a cada 0,31 s (%d)" % passos.size())
	check(passos.all(func(n: String) -> bool: return n.begins_with("passo_grama")), "grama soa como grama")
	a.tocados.clear()
	var sp = _sim_em(caminho, 600.0, "sol")
	for i in range(10):
		a.atualizar(0.1, sp, true)
	check(a.tocados.any(func(t: Dictionary) -> bool: return String(t.nome).begins_with("passo_terra")), "caminho de terra soa como terra")
	a.tocados.clear()
	var sc = _sim_em(Vector2i(10, 8), 600.0, "sol")
	sc.loc = "casa"
	for i in range(10):
		a.atualizar(0.1, sc, true)
	check(a.tocados.any(func(t: Dictionary) -> bool: return String(t.nome).begins_with("passo_madeira")), "dentro de casa o piso e de madeira")
	a.tocados.clear()
	for i in range(30):
		a.atualizar(0.1, sg, false)
	check(a.tocados.filter(func(t: Dictionary) -> bool: return String(t.nome).begins_with("passo_")).is_empty(), "parado: nenhum passo")
	# ---- ambiencias
	a.tocados.clear()
	var chuva = _sim_em(grama, 600.0, "chuva")
	for i in range(80):
		a.atualizar(0.1, chuva, false)
	check(a.ambiente_alvo.chuva > 0.5 and a.volume_atual("chuva") > 0.4, "chuva: som de chuva sobe (%.2f)" % a.volume_atual("chuva"))
	check(a.ambiente_alvo.grilos == 0.0 and not a.tocados.any(func(t: Dictionary) -> bool: return String(t.nome).begins_with("passaro")), "chuva: sem grilos nem passaros")
	var sol = _sim_em(grama, 600.0, "sol")
	for i in range(120):
		a.atualizar(0.1, sol, false)
	check(a.volume_atual("chuva") < 0.01, "sol: a chuva se apaga em fade (%.3f)" % a.volume_atual("chuva"))
	check(a.ambiente_alvo.vento > 0.1 and a.ambiente_alvo.grilos == 0.0, "dia de sol: vento sim, grilos nao")
	var noite = _sim_em(grama, 23 * 60.0, "sol")
	for i in range(150):
		a.atualizar(0.1, noite, false)
	check(a.ambiente_alvo.grilos > 0.2 and a.volume_atual("grilos") > 0.2, "noite: grilos")
	var invernal = _sim_em(grama, 23 * 60.0, "sol")
	invernal.day = Defs.DIAS_ESTACAO * 3 + 2
	a.atualizar(0.1, invernal, false)
	check(a.ambiente_alvo.grilos == 0.0, "inverno: sem grilos")
	var casa = _sim_em(Vector2i(10, 8), 600.0, "chuva")
	casa.loc = "casa"
	a.atualizar(0.1, casa, false)
	check(a.ambiente_alvo.vento == 0.0 and a.ambiente_alvo.lagoa == 0.0 and a.ambiente_alvo.chuva > 0.0 and a.ambiente_alvo.chuva < 0.5, "dentro de casa: chuva abafada, sem vento nem lagoa")
	# lagoa: perto vs longe
	var longe: Vector2i = _nao_agua_longe(s0)
	var perto := Vector2i.ZERO
	for y in range(s0.lay.h):
		for x in range(s0.lay.w):
			if s0.lay.terreno(Vector2i(x, y)) == "w" and perto == Vector2i.ZERO and not s0.lay.bloqueada(Vector2i(x - 1, y)):
				perto = Vector2i(x - 1, y)
	var sperto = _sim_em(perto, 600.0, "sol")
	a.atualizar(0.1, sperto, false)
	var alvo_perto: float = a.ambiente_alvo.lagoa
	var slonge = _sim_em(longe, 600.0, "sol")
	a.atualizar(0.1, slonge, false)
	check(alvo_perto > 0.4 and a.ambiente_alvo.lagoa < 0.05, "lagoa: audivel na margem (%.2f) e ausente longe (%.2f)" % [alvo_perto, a.ambiente_alvo.lagoa])
	# ---- musica
	var meio = _sim_em(grama, 12 * 60.0, "sol")
	for i in range(120):
		a.atualizar(0.1, meio, false)
	check(a.musica_alvo == "musica_dia" and a.volume_atual("musica_dia") > 0.3 and a.volume_atual("musica_noite") < 0.01, "meio-dia: musica diurna")
	var tarde = _sim_em(grama, 22 * 60.0, "sol")
	for i in range(120):
		a.atualizar(0.1, tarde, false)
	check(a.musica_alvo == "musica_noite" and a.volume_atual("musica_noite") > 0.3 and a.volume_atual("musica_dia") < 0.01, "22h: crossfade para a musica noturna")
	var amanhecer = _sim_em(grama, 12 * 60.0, "sol")
	for i in range(3):
		a.atualizar(0.1, amanhecer, false)
	check(a.volume_atual("musica_noite") > 0.2 and a.volume_atual("musica_dia") < 0.15, "a troca de musica e gradual: apos 0,3 s a noturna ainda soa e a diurna mal comecou")
	# ---- passaros e galinhas aparecem ao longo do dia
	a.tocados.clear()
	var dia = _sim_em(grama, 10 * 60.0, "sol")
	dia.galinhas = 4
	dia.pos = Vector2(19 * 16, 8 * 16)
	for i in range(1800):
		a.atualizar(0.1, dia, false)
	var vistos: Array = a.tocados.map(func(t: Dictionary) -> String: return String(t.nome))
	check(vistos.any(func(n: String) -> bool: return n.begins_with("passaro")), "passaros cantam de dia")
	check(vistos.any(func(n: String) -> bool: return n.begins_with("galinha")), "galinhas cacarejam perto do galinheiro")
	# ---- volumes
	a.definir_volume("efeitos", 0.0)
	check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Efeitos")), "volume 0 muta o barramento")
	a.definir_volume("efeitos", 0.5)
	check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Efeitos")) and absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Efeitos")) + 6.02) < 0.2, "volume 0,5 = -6 dB")
	a.definir_volume("musica", 7.0)
	check(float(a.cfg.vol_musica) == 1.0, "volume e limitado a 1")
	a.definir_volume("musica", -3.0)
	check(float(a.cfg.vol_musica) == 0.0, "volume e limitado a 0")
	a.queue_free()
	await process_frame
	await process_frame
	print("AUDIO_CHECKS=%d" % checks)
	if falhas > 0:
		print("AUDIO_FALHAS=%d" % falhas)
		quit(1)
	else:
		print("AUDIO_TESTES_OK")
		quit(0)
