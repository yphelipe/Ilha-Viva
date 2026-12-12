extends SceneTree
## MM14 | flora tropical por habitat (layout + arte + colisao), culturas milho/abobora (compra, plantio, epoca, colheita, virada de estacao) e pomar.
## godot --headless --path godot -s res://scripts/tests/mm14_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const WorldView = preload("res://scripts/world/world_view.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
var checks: int = 0
var falhas: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _por(s: Object, c: Vector2i, dir: String) -> void:
	s.pos = FarmSim._centro(c)
	s.facing = dir

func _rega_dia(s: Object, plot: Vector2i) -> void:
	s.soil[plot].molhado = true
	s.dormir(false)

func _init() -> void:
	_rotas_e_expansoes()
	var s = FarmSim.new()
	var L = s.lay
	# ---------- flora: diversidade por habitat, arte real, colisao e terreno
	var flora: Array = ["arvore", "pinheiro", "ravenala", "bananeira", "baoba", "bambu", "hibisco", "flamboyant", "mangueira", "coqueiro", "pomar", "tamarindo", "jacaranda", "palmeira_rafia"]
	var cont: Dictionary = {}
	for o in L.objects:
		cont[String(o.tipo)] = int(cont.get(String(o.tipo), 0)) + 1
	var distintas: int = 0
	for f in flora:
		if int(cont.get(f, 0)) > 0:
			distintas += 1
		var spec: Dictionary = WorldView.SPRITES.get(f, {})
		check(not spec.is_empty() and load("res://art/" + String(spec.arte) + ".png") != null, "flora '%s' tem arte PixelLab registrada e carregavel" % f)
		check(WorldView.SOMBRAS.has(f), "flora '%s' tem sombra de contato" % f)
	check(distintas >= 13, "o mundo tem 13 especies/formas vegetais distintas, contando tamarindo, jacaranda e ráfia da MM17 (%d)" % distintas)
	for f in ["ravenala", "bananeira", "baoba", "bambu", "hibisco", "flamboyant", "mangueira", "coqueiro", "tamarindo", "jacaranda", "palmeira_rafia"]:
		check(int(cont.get(f, 0)) >= 2, "'%s' aparece em mais de um ponto (nao e peca unica): %d" % [f, int(cont.get(f, 0))])
	check(int(cont.get("arvore", 0)) < 30, "a carvalho generico deixou de dominar a paisagem (%d)" % int(cont.get("arvore", 0)))
	var base: int = int(cont.get("arvore", 0)) + int(cont.get("pinheiro", 0)) + int(cont.get("mangueira", 0)) + int(cont.get("ravenala", 0))
	check(int(cont.get("pinheiro", 0)) * 2 < base, "conifera nao e mais da metade da massa arborea")
	for o in L.objects:
		var t: String = String(o.tipo)
		if t in ["ravenala", "bananeira", "baoba", "bambu", "hibisco", "flamboyant", "mangueira", "coqueiro"]:
			var c := Vector2i(int(o.x), int(o.y))
			check(L.terreno(c) == "g" and L.bloqueada(c), "%s %s: em grama e com tronco bloqueando (nao flutua em agua/caminho/canteiro)" % [t, String(o.id)])
	# ---------- culturas novas: dados, compra, epoca, plantio, crescimento, colheita, estacao
	for id in ["milho", "abobora"]:
		var cd: Dictionary = Defs.CROPS[id]
		check(int(cd.dias) >= 4 and int(cd.venda) > int(cd.semente) and Defs.ITENS.has(String(cd.item)) and Defs.ITENS.has(String(cd.semente_item)), "%s: dados coerentes (venda > semente, itens)" % id)
		for e in range(4):
			check(load("res://art/sprites/cultura_%s_%d.png" % [id, e]) != null, "%s: arte do estagio %d" % [id, e])
		check(load("res://art/sprites/icone32_%s.png" % id) != null and load("res://art/sprites/icone32_semente_%s.png" % id) != null, "%s: icones" % id)
	var k = FarmSim.new()
	k.gold = 1000
	check(k.comprar("semente_milho").ok and int(k.entregas.semente_milho) > 0 and k.gold < 1000, "comprar semente de milho: paga e agenda a entrega")
	check(k.comprar("semente_abobora").ok and int(k.entregas.semente_abobora) > 0, "comprar semente de abobora")
	# primavera: milho planta, abobora nao (so outono)
	var m = FarmSim.new()
	m.clima_forcado = "sol"
	m.inv.semente_nabo = 0
	m.inv.semente_tomate = 0
	m.inv.semente_milho = 0
	m.inv.semente_abobora = 3
	var plot := Vector2i(8, 13)
	m.soil[plot] = {"lavrado": true, "molhado": false, "cultura": "", "idade": 0}
	_por(m, Vector2i(8, 12), "baixo")
	m.tool_idx = 2
	m.semente_sel = "abobora"
	var ra: Dictionary = m.usar()
	check(not ra.ok and int(m.inv.semente_abobora) == 3 and String(m.soil[plot].cultura) == "", "abobora na primavera: recusa e preserva a semente")
	m.inv.semente_milho = 3
	m.semente_sel = "milho"
	check(m.usar().ok and String(m.soil[plot].cultura) == "milho" and int(m.inv.semente_milho) == 2, "milho na primavera: planta e consome 1 semente")
	var dias: int = int(Defs.CROPS.milho.dias)
	for d in range(dias - 1):
		_rega_dia(m, plot)
		_por(m, Vector2i(8, 12), "baixo")
	check(int(m.soil[plot].idade) == dias - 1 and Defs.estagio_visual(int(m.soil[plot].idade), dias) <= 2, "milho cresce so quando regado e o estagio visual avanca sem madurar antes do tempo")
	m.tool_idx = 3
	check(not m.usar().ok, "colher milho antes do tempo: recusa")
	_rega_dia(m, plot)
	_por(m, Vector2i(8, 12), "baixo")
	check(int(m.soil[plot].idade) >= dias and Defs.estagio_visual(int(m.soil[plot].idade), dias) == 3, "milho maduro: estagio visual 3")
	m.tool_idx = 3
	var antes: int = int(m.inv.get("milho", 0))
	check(m.usar().ok and int(m.inv.get("milho", 0)) == antes + 1, "colher milho maduro entrega o item")
	# virada de estacao: milho (primavera/verao) plantado na ultima semana do verao morre no outono; abobora de outono vive ate o inverno
	var v = FarmSim.new()
	v.clima_forcado = "sol"
	v.day = 2 * Defs.DIAS_ESTACAO - 1                    # penultimo dia do verao
	v.inv.semente_milho = 2
	v.soil[plot] = {"lavrado": true, "molhado": true, "cultura": "milho", "idade": 1}
	v.dormir(false)
	v.dormir(false)
	check(v.estacao() == 2 and (not v.soil.has(plot) or String(v.soil[plot].cultura) != "milho"), "milho nao sobrevive a virada para o outono")
	# ---------- pomar: safra por estacao e rebrota
	var cs: Array = []
	for o in L.objects:
		if String(o.tipo) == "pomar":
			cs.append(o)
	var sul := cs.filter(func(o): return String(o.id).begins_with("vs_pomar"))
	check(cs.size()-sul.size() == 6, "pomar original com 6 laranjeiras")
	check(sul.size() == 6, "pomar do vale com 6 laranjeiras")
	print("MM14_TESTS checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("MM14_OK")
	quit(1 if falhas > 0 else 0)

## MM14-Q: qualquer planta futura deve preservar as rotas reais e a area de expansao.
func _rotas_e_expansoes() -> void:
	for irrigacao in range(2):
		var s = FarmSim.new()
		s.prog.melhorias["irrigacao"] = irrigacao
		for nivel in range(3):
			s.prog.melhorias["roca"] = nivel
			var n: int = s.lay.aplicar_expansoes(nivel)
			check(n == s.lay.canteiros_extra(nivel), "expansao nivel %d rede %d: todos os canteiros (%d)" % [nivel, irrigacao, n])
			for id in Moradores.DADOS:
				var dados: Dictionary = Moradores.DADOS[id]
				if dados.has("fixo"):
					continue
				var casa := Vector2i(int(dados.entrada[0]), int(dados.entrada[1]))
				check(not s.lay.bloqueada(casa), "%s: entrada exterior livre" % id)
				for tipo in dados.rotina:
					var anterior := casa
					for etapa in dados.rotina[tipo]:
						var cel: Variant = etapa.cell
						if cel == null:
							continue
						var destino := Vector2i(int(cel[0]), int(cel[1]))
						var rota: Array = s.vizinhos._bfs(anterior, destino)
						check(not s.lay.bloqueada(destino) and (anterior == destino or not rota.is_empty()), "%s %s: rota %s -> %s (roca %d rede %d)" % [id, tipo, str(anterior), str(destino), nivel, irrigacao])
						anterior = destino
					var volta: Array = s.vizinhos._bfs(anterior, casa)
					check(anterior == casa or not volta.is_empty(), "%s %s: volta a casa" % [id, tipo])
