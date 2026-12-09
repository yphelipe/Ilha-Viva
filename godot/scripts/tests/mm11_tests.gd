extends SceneTree
## MM11 | presenca fisica dos sistemas: composteira (layout, colisao, gatilho, estados, uso, save). godot --headless --path godot -s res://scripts/tests/mm11_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Compostagem = preload("res://scripts/sim/compostagem.gd")
const Irrigacao = preload("res://scripts/sim/irrigacao.gd")
var checks: int = 0
var falhas: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func diante(s: Object, x: int, y: int) -> void:
	s.loc = "fazenda"
	s.pos = FarmSim._centro(Vector2i(x, y))
	s.facing = "cima"
	s.tool_idx = 3

func _init() -> void:
	var s = FarmSim.new()
	var L = s.lay
	var comp: Dictionary = {}
	for o in L.objects:
		if String(o.tipo) == "composteira":
			comp = o
	check(not comp.is_empty(), "composteira existe no layout")
	# colisao: tampo e corpo bloqueiam; a fileira de baixo (gatilhos) e livre
	for dx in [0, 1]:
		check(s.bloqueada(Vector2i(int(comp.x) + dx, int(comp.y))), "corpo da composteira bloqueia (%d,0)" % dx)
		check(s.bloqueada(Vector2i(int(comp.x) + dx, int(comp.y) - 1)), "tampo da composteira bloqueia (%d,-1)" % dx)
		check(not s.bloqueada(Vector2i(int(comp.x) + dx, int(comp.y) + 1)), "fileira de uso livre (%d,+1)" % dx)
		check(L.gatilho(Vector2i(int(comp.x) + dx, int(comp.y) + 1)).get("tipo", "") == "composteira", "gatilho 'composteira' em (%d,+1)" % dx)
	var cx: int = int(comp.x)
	var cy: int = int(comp.y)
	# nao sobrepoe galinheiro, casa, caixa nem canteiro
	for o in L.objects:
		if String(o.tipo) in ["casa", "galinheiro", "caixa"]:
			for b in o.bloqueia:
				var q: Vector2i = Vector2i(int(o.x) + int(b[0]), int(o.y) + int(b[1]))
				check(not (q.x in [cx, cx + 1] and q.y in [cy - 1, cy]), "composteira nao sobrepoe %s" % String(o.tipo))
	for y in range(cy - 1, cy + 2):
		for x in range(cx, cx + 2):
			check(L.terreno(Vector2i(x, y)) in ["g", "p"], "terreno sob a composteira e grama/caminho (%d,%d)" % [x, y])
	# estados visuais derivados do estado persistente
	check(s.estado_composteira() == "vazia", "estado inicial: vazia")
	s.composto = {"cama": 3, "residuos": 3, "noites": 0, "pronto": 0}
	diante(s, cx, cy + 2)
	var ctx: Dictionary = s.contexto()
	check(ctx.tipo == "iniciar_composto" and ctx.ok, "com 3+3 o contexto oferece iniciar (%s)" % str(ctx))
	var en: int = s.energy
	var r: Dictionary = s.usar()
	check(r.ok and s.estado_composteira() == "ativa", "usar inicia: estado visual 'ativa'")
	check(int(s.composto.cama) == 0 and int(s.composto.residuos) == 0 and int(s.composto.noites) == Compostagem.NOITES, "custo 3+3 e 3 noites preservados")
	check(s.energy == en, "iniciar nao gasta energia (economia preservada)")
	ctx = s.contexto()
	check(ctx.tipo == "composteira_info" and not ctx.ok and "faltam 3 noites" in String(ctx.rotulo), "ativa: informa noites restantes sem acao")
	check(not s.usar().ok, "nao da para reiniciar um lote ativo")
	# passa as noites -> pronta
	for i in range(Compostagem.NOITES):
		Compostagem.noite(s.composto, 0)
	check(s.estado_composteira() == "pronta", "apos 3 noites: estado visual 'pronta'")
	ctx = s.contexto()
	check(ctx.tipo == "recolher_adubo" and ctx.ok, "pronta: contexto oferece recolher")
	var adubo: int = int(s.inv.get("adubo", 0))
	r = s.usar()
	check(r.ok and int(s.inv.adubo) == adubo + Compostagem.RENDIMENTO and s.estado_composteira() == "vazia", "recolher entrega 2 adubos e volta a 'vazia'")
	# insumos insuficientes: informa o que falta
	s.composto = {"cama": 1, "residuos": 2, "noites": 0, "pronto": 0}
	ctx = s.contexto()
	check(ctx.tipo == "composteira_info" and not ctx.ok and "cama 1/3" in String(ctx.rotulo), "sem insumos: mostra o que falta")
	# de longe nao funciona (mesma regra do menu): a celula do tampo nao e gatilho
	diante(s, cx, cy + 3)
	check(s.contexto().tipo != "iniciar_composto" and s.contexto().tipo != "recolher_adubo", "de longe nao ha acao da composteira")
	check(not s.iniciar_composto().ok and not s.recolher_composto().ok, "API do menu continua recusando de longe")
	s.composto = {"cama": 3, "residuos": 3, "noites": 0, "pronto": 0}
	diante(s, cx + 1, cy + 2)
	check(s.contexto().tipo == "iniciar_composto", "segunda celula de uso tambem funciona")
	# o menu (perto do galinheiro) continua funcionando
	diante(s, 18, 8)
	check(s.perto_composto() and s.status_composto().pode_iniciar, "menu perto do galinheiro preservado")
	# save v9 round-trip preserva o estado e a derivacao visual
	s.composto = {"cama": 0, "residuos": 0, "noites": 2, "pronto": 0}
	var caminho: String = "user://mm11_comp.json"
	check(s.salvar(caminho), "salva")
	var t = FarmSim.new()
	check(t.carregar(caminho) == "", "carrega")
	check(t.estado_composteira() == "ativa" and int(t.composto.noites) == 2, "save/reload: composteira 'ativa' com 2 noites")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	# ---- reservatorio fisico condicional (MM11-B)
	var u = FarmSim.new()
	var res: Dictionary = {}
	for o in u.lay.objects:
		if String(o.tipo) == "reservatorio":
			res = o
	check(not res.is_empty() and String(res.get("cond", "")) == "irrigacao", "reservatorio existe no layout como objeto condicional")
	var rx: int = int(res.x)
	var ry: int = int(res.y)
	check(not u.bloqueada(Vector2i(rx, ry)) and u.lay.gatilho(Vector2i(rx, ry + 1)).is_empty(), "sem a rede de gotejo: sem colisao nem gatilho (nao existe)")
	check(u.estado_reservatorio() == "vazio", "sem agua: aparencia 'vazio'")
	u.prog.melhorias.irrigacao = 1
	for dx in [0, 1]:
		check(u.bloqueada(Vector2i(rx + dx, ry)), "com a rede: reservatorio bloqueia (%d)" % dx)
		check(not u.bloqueada(Vector2i(rx + dx, ry + 1)) and u.lay.gatilho(Vector2i(rx + dx, ry + 1)).get("tipo", "") == "reservatorio", "com a rede: gatilho livre abaixo (%d)" % dx)
	for y in range(ry, ry + 2):
		for x in range(rx, rx + 2):
			check(u.lay.terreno(Vector2i(x, y)) == "g", "reservatorio fora de canteiro/caminho (%d,%d)" % [x, y])
	diante(u, rx, ry + 2)
	var cr: Dictionary = u.contexto()
	check(cr.tipo == "reservatorio_info" and not cr.ok and "0/24" in String(cr.rotulo), "interagir informa o nivel da agua (%s)" % String(cr.rotulo))
	u.irrigacao.agua = 24
	check(u.estado_reservatorio() == "cheio" and "24/24" in String(u.contexto().rotulo), "cheio derivado de irrigacao.agua; informa 24/24")
	check(not u.usar().ok, "reservatorio nao gera agua nem recurso ao interagir")
	# nenhum canteiro e coberto/bloqueado pelo reservatorio; a cobertura segue so em celulas 'f' livres
	var vazio: bool = true
	for c in Irrigacao.cobertura(u.lay, Vector2i(10, 14), 1):
		if u.lay.terreno(c) != "f" or c.x in [rx, rx + 1] and c.y == ry:
			vazio = false
	check(vazio, "cobertura nunca inclui o reservatorio")
	# save: sem campo novo; estado visual volta do save
	check(u.salvar("user://mm11_res.json"), "salva com rede")
	var w = FarmSim.new()
	check(w.carregar("user://mm11_res.json") == "" and w.estado_reservatorio() == "cheio" and w.bloqueada(Vector2i(rx, ry)), "save/reload: reservatorio ativo e cheio, colisao restaurada")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://mm11_res.json"))
	# MM11-C lagoa: taboas so na margem (grama tocando a agua), sem colisao, com arte e em quantidade natural (>=4, espacadas)
	var tabs: Array = []
	for o in u.lay.objects:
		if String(o.tipo) in ["taboa", "junco"]:
			tabs.append(o)
	check(tabs.size() >= 4 and tabs.size() <= 12, "taboas da lagoa em quantidade natural (%d)" % tabs.size())
	var margem_ok: bool = true
	var livre_ok: bool = true
	var espaco_ok: bool = true
	for i in range(tabs.size()):
		var c := Vector2i(int(tabs[i].x), int(tabs[i].y))
		var toca: bool = false
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if u.lay.terreno(c + d) == "w":
				toca = true
		if u.lay.terreno(c) != "g" or not toca:
			margem_ok = false
		if u.bloqueada(c) or not (tabs[i].bloqueia as Array).is_empty():
			livre_ok = false
		for j in range(i):
			if absi(int(tabs[j].x) - c.x) + absi(int(tabs[j].y) - c.y) < 3:
				espaco_ok = false
	check(margem_ok, "taboas ficam so em grama encostada na agua")
	check(livre_ok, "taboas nao bloqueiam passagem (decoracao como a flor)")
	check(espaco_ok, "taboas espacadas (sem manchas repetidas coladas)")
	check(load("res://art/sprites/taboa_a.png") != null and load("res://art/sprites/ninfeia_a.png") != null and load("res://art/sprites/junco_b.png") != null and load("res://art/sprites/ninfeia_b.png") != null, "arte PixelLab da taboa e da ninfeia presente")
	print("MM11 checks=%d falhas=%d" % [checks, falhas])
	print("MM11_OK" if falhas == 0 else "MM11_FALHA")
	quit(1 if falhas > 0 else 0)
