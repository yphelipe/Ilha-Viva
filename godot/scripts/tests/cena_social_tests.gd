extends SceneTree
## H1: acontecimento social da Lucia na praca: regras de disparo (so quando faz sentido), cena em dados sem teleporte ("atual"), amizade UMA vez, retrato so de quem tem arte (jogadora nao => nada de placeholder).
## godot --headless --path godot -s res://scripts/tests/cena_social_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const CenaDirigida = preload("res://scripts/sim/cena_dirigida.gd")
const CenaView = preload("res://scripts/ui/cena_view.gd")
const Retratos = preload("res://scripts/ui/retratos.gd")
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)
	else:
		print("OK: " + msg)

## Lucia parada na praca (58,19) e jogadora a `dist` celulas dela.
func _cenario(s: Object, dist: int) -> void:
	s.loc = "fazenda"
	var e: Dictionary = s.vizinhos.estado["lucia"]
	e.presente = true
	e.caminho = []
	e.pos = FarmSim._centro(Vector2i(58, 19))
	s.pos = FarmSim._centro(Vector2i(58, 19 + dist))

func rodar() -> void:
	await process_frame
	# ---------- dados da cena: valida depois de resolver "atual", roda inteira e nao teleporta ninguem
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cenas/lucia_praca.json"))
	check(d.get("atores", {}).get("jogador", "") == "atual" and d.atores.get("lucia", "") == "atual", "cena declara os atores na posicao ATUAL (sem teleporte)")
	var s = FarmSim.new()
	_cenario(s, 3)
	var v = CenaView.new()
	v.sim = s
	v._resolver_atuais(d)
	check(d.atores.jogador == [58.0, 22.0] and d.atores.lucia == [58.0, 19.0], "'atual' resolve para as celulas reais: %s / %s" % [str(d.atores.jogador), str(d.atores.lucia)])
	# posicao fora do centro da celula (jogadora andando): o inverso tem de ser EXATO, sem arredondar para o centro
	s.pos = Vector2(58 * 16 + 3.0, 22 * 16 + 11.0)
	var d2: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cenas/lucia_praca.json"))
	v._resolver_atuais(d2)
	check(CenaView.posicao_de_celula(Vector2(d2.atores.jogador[0], d2.atores.jogador[1])) == s.pos, "posicao fora do centro da celula volta EXATA (%s)" % str(CenaView.posicao_de_celula(Vector2(d2.atores.jogador[0], d2.atores.jogador[1]))))
	v.free()      # CenaView e um no solto: sem liberar, o engine acusa recursos em uso na saida (derrubou a CI)
	_cenario(s, 3)
	var validos: Array = ["jogador"] + (s.vizinhos.estado.keys() as Array)
	check(CenaDirigida.validar(d, validos) == "", "cena valida pelo motor de cutscenes")
	var c = CenaDirigida.new()
	c.iniciar(d)
	var falas: int = 0
	var tempo: float = 0.0
	var vistos: Array = []
	while not c.fim and tempo < 60.0:
		for e in c.avancar(1.0 / 60.0):
			if e.tipo == "fala":
				falas += 1
				vistos.append(String(e.ator))
		tempo += 1.0 / 60.0
		if c.aguarda_fala and tempo > 0.3:
			c.confirmar()
			tempo += 0.3
	c.avancar(0.0)
	check(c.fim and falas == 4, "a cena termina com 4 falas (%d)" % falas)
	check(c.atores.jogador == Vector2(58, 22), "a jogadora fica onde estava (nao andou nem teleportou)")
	check(vistos.has("jogador") and vistos.has("lucia"), "as duas falam")
	# Cada morador usa o próprio retrato. O avatar continua sem substituto.
	check(ResourceLoader.exists("res://art/sprites/retrato_teo_b.png"), "Teo tem retrato PixelLab")
	check(ResourceLoader.exists("res://art/sprites/retrato_lucia_b.png"), "Lucia tem retrato PixelLab (H1_retrato_lucia_b, candidato nao aprovado)")
	var rt: Texture2D = Retratos.textura("teo")
	var rl: Texture2D = Retratos.textura("lucia")
	check(rt != null and rl != null and rt != rl, "catalogo de retratos distingue os moradores")
	check(Retratos.textura("lucia", "feliz") == rl, "expressao ainda sem arte usa o neutro da propria Lucia")
	var rb: Texture2D = Retratos.textura("bento")
	check(rb != null and rb != rt and rb != rl and rb == load("res://art/sprites/retrato_bento_mm28.png"), "Bento tem retrato exclusivo")
	check(Retratos.textura("bento","triste") == rb and Retratos.textura("jogador") == null, "nenhum substituto ou retrato de outro ator")
	check(rb != null and rb != rt and rb != rl and rb.get_size() == Vector2(52,61), "Bento tem retrato próprio em escala nativa")
	check(Retratos.textura("bento","feliz")==rb and Retratos.textura("bento","preocupado")==rb, "Bento usa o próprio neutro quando faltam expressões")
	check(Retratos.textura("jogador")==null and Retratos.textura("desconhecido")==null, "nenhum retrato inventado ou de outro ator")
	# ---------- regras de disparo
	s = FarmSim.new()
	_cenario(s, 3)
	check(s.cena_social_pronta() == "", "antes da chegada do Teo a cena social nao toca (a intro nao e atropelada)")
	s.cena_marcar("chegada_teo")
	check(s.cena_social_pronta() == "lucia_praca", "com a chegada vista e a Lucia parada perto: toca")
	_cenario(s, 12)
	check(s.cena_social_pronta() == "", "jogadora longe (12 celulas): nao toca")
	_cenario(s, 3)
	s.vizinhos.estado["lucia"].caminho = [Vector2(1, 1)]
	check(s.cena_social_pronta() == "", "Lucia no meio do trajeto: nao toca")
	_cenario(s, 3)
	s.vizinhos.estado["lucia"].presente = false
	check(s.cena_social_pronta() == "", "Lucia ausente (no balcao): nao toca")
	_cenario(s, 3)
	s.loc = "mercearia"
	check(s.cena_social_pronta() == "", "dentro de uma sala: nao toca")
	# ---------- consequencia: amizade +15 UMA vez e persistencia
	_cenario(s, 3)
	var antes: int = int(s.vizinhos.amizades["lucia"].pontos)
	s.cena_marcar("lucia_praca")
	var depois: int = int(s.vizinhos.amizades["lucia"].pontos)
	check(depois - antes == 15, "a cena rende +15 de amizade (%d -> %d)" % [antes, depois])
	s.cena_marcar("lucia_praca")
	check(int(s.vizinhos.amizades["lucia"].pontos) == depois, "marcar de novo nao rende de novo")
	check(s.cena_social_pronta() == "", "depois de vista, nunca mais dispara")
	var salvo: Dictionary = s.para_dict()
	var s2 = FarmSim.new()
	var r: String = s2.de_dict(salvo)
	check(r == "", "save carrega sem erro (%s)" % r)
	check(s2.cena_vista("lucia_praca") and int(s2.vizinhos.amizades["lucia"].pontos) == depois, "save/load preserva a cena vista e a amizade")
	check(s2.cena_social_pronta() == "", "e continua sem disparar de novo")
	print("%d checks, %d falhas" % [checks, falhas])
	if falhas == 0:
		print("CENA_SOCIAL_OK")
	quit(0 if falhas == 0 else 1)
