extends SceneTree
## Movimento real, pegadas, bordas sólidas e simulação de animais.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/pegada.gd")
const G = preload("res://scripts/sim/gado.gd")
var checks: int = 0
var falhas: int = 0

func check(v: bool, msg: String) -> void:
	checks += 1
	if not v:
		falhas += 1
		print("FALHA: ", msg)

func _init() -> void:
	call_deferred("rodar")

## Reproduz o encontro de (23,12) com a galinha em (24,12) durante a
## coleta. Verifica o recurso original, inclusive depois de a ave sair.
func pedra_no_terreiro() -> void:
	var s = F.new()
	var alvo := Vector2i(24,12)
	for ave in s.bando.birds:
		ave.abrigada = true
	var galinha: Dictionary = s.bando.birds[0]
	galinha.abrigada = false
	galinha.pos = Vector2(392,200)
	s.pos = Vector2(383,206)
	s.tool_idx = F.Defs.TOOLS.find("mao")
	var origem: Vector2 = s.pos
	var n: int = s.inv.get("pedra",0)
	check(s.bando.allowed.has(alvo) and not s.lay.bloqueada(alvo), "apoio em pastagem, sem obstáculo fixo")
	check(s._pe_livre(origem) and not s._pe_livre(F._centro(alvo)), "ave ocupa o pé de aproximação da pedra")
	s.mover(Vector2.RIGHT,0.15)
	check(s.pos == origem and s.recurso_disponivel("pedra0"), "contato interrompe a marcha e preserva a pedra")
	galinha.pos = F._centro(Vector2i(22,11))
	s.mover(Vector2.RIGHT,0.13)
	check(s.celula() == alvo and not s.bloqueada(alvo), "passagem livre depois da ave")
	s.facing = "cima"
	check(s.contexto().get("recurso") == "pedra0" and s.usar().ok, "recolhe a mesma pedra do terreiro")
	check(int(s.inv.get("pedra",0)) == n + 1 and not s.recurso_disponivel("pedra0"), "retira a pedra do chão uma vez")

func rodar() -> void:
	pedra_no_terreiro()
	var s = F.new()
	check(P.celulas(P.humano(Vector2(16,16))).size() == 2, "pé atravessa fronteira lateral de tile")
	check(not P.humano(Vector2(16,16)).intersects(P.humano(Vector2(26,16))), "contato na borda não sobrepõe")
	var casos: int = 0
	var falhas_fixas: int = 0
	for y in range(s.lay.h):
		for x in range(s.lay.w):
			var c := Vector2i(x,y)
			if not s.lay.bloqueada(c):
				continue
			for dr in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				var de: Vector2i = c - dr
				if s.lay.bloqueada(de) or not s.lay.gatilho(de).is_empty() or not s.lay.gatilho(c).is_empty():
					continue
				s.loc = "fazenda"
				s.pos = F._centro(de)
				if not s._pe_livre(s.pos):
					continue
				casos += 1
				s.mover(Vector2(dr), 0.25, 256.0)
				if s.loc != "fazenda" or s.celula() == c or not s._pe_livre(s.pos):
					falhas_fixas += 1
	check(casos > 200 and falhas_fixas == 0, "bordas sólidas reais: %d, falhas %d" % [casos,falhas_fixas])
	s.loc = "fazenda"
	var e: Dictionary = s.vizinhos.estado.teo
	e.presente = true
	e.pos = F._centro(Vector2i(25,25))
	e.caminho = []
	s.pos = F._centro(Vector2i(26,25))
	check(s._pe_livre(s.pos), "aproximação NPC livre")
	s.mover(Vector2.LEFT, 0.25, 256.0)
	check(not P.humano(s.pos).intersects(P.humano(Vector2(e.pos))) and s.pos.x >= float(e.pos.x) + 9.99, "jogador para no contato com NPC")
	check(s.bloqueada(Vector2i(25,25)), "planejador reconhece NPC")
	var outro: Dictionary = s.vizinhos.estado.bento
	outro.presente = true
	outro.pos = F._centro(Vector2i(24,25))
	check(not s.vizinhos._livre_exterior(Vector2(e.pos) + Vector2(-9,0), s.vizinhos._ocupadas_outros("teo", [])), "segundo NPC é obstáculo")
	e.presente = false
	outro.presente = false
	s.pos = F._centro(s.lay.spawn)
	s.obras["celeiro"] = {"estado": "pronta", "lote": "sul_a", "pedido": 1, "pronta": 1}
	s.gado = [G.novo(0, s.day), G.novo(1, s.day)]
	s._sincroniza_gado()
	var problemas: int = 0
	for i in range(360):
		s.rebanho.tick(0.1, 600.0, s.pos)
		s.bando.tick(0.1, 600.0, "sol", s._celulas_do_pe())
		var rr: Array = []
		for a in s.rebanho.animais + s.rebanho.donos:
			if not bool(a.get("ativo", true)):
				problemas += 1
				continue
			var corpo: Rect2 = P.zebu(Vector2(a.pos))
			if not s.rebanho.pe_livre(Vector2(a.pos), bool(a.get("dono", false))):   # MM18-P2: zebu comprado pode usar o corredor de manejo
				problemas += 1
			for b in rr:
				if corpo.intersects(b):
					problemas += 1
			rr.append(corpo)
		for a in s.bando.birds:
			var corpo: Rect2 = P.ave(Vector2(a.pos))
			if not s.bando.pe_livre(Vector2(a.pos)):
				problemas += 1
			for b in rr:
				if corpo.intersects(b):
					problemas += 1
			rr.append(corpo)
	check(problemas == 0, "360 ticks: zebus e aves sem sobreposição/terreno inválido (%d)" % problemas)
	# Para cada zebu, procurar um lado acessível, pressionar e não atravessar.
	var impedido: bool = false
	for a in s.rebanho.donos:
		var zp: Vector2 = a.pos
		for dx in [-34.0,34.0]:
			s.pos = zp + Vector2(dx,3.0)
			if not s._pe_livre(s.pos):
				continue
			s.mover(Vector2(-signf(dx),0),0.25,256.0)
			if not P.humano(s.pos).intersects(P.zebu(zp)) and absf(s.pos.x-zp.x) >= 16.99:
				impedido = true
				break
	check(impedido, "zebu é sólido no movimento real")
	print("COLISOES_ATORES checks=",checks," falhas=",falhas)
	if falhas == 0:
		print("COLISOES_ATORES_OK")
	quit(0 if falhas == 0 else 1)
