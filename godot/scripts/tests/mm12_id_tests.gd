extends SceneTree
## MM12-ID | GATE DE IDENTIDADE do povoado: casas, quintais, interiores e circulacao. Nao basta "ficar bonito": cada lote tem de ter identidade medivel, diferenca real,
## coerencia espacial, quintal com funcao e ligacao com o morador. godot --headless --path godot -s res://scripts/tests/mm12_id_tests.gd
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
var checks: int = 0
var falhas: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

## Construcoes e arte: tipo -> arquivo
const ARTE := {"casa": "casa_d", "galinheiro": "galinheiro_casa_poedeiras", "mercearia": "fachada_mercearia_p21", "casa_teo": "fachada_casa_teo_p21_chao", "oficina": "fachada_oficina_p21", "ruina": "ruina_f2"}
const LOTES_POVO := ["mercearia", "casa_teo", "oficina", "ruina"]

func _img(t: String) -> Image:
	return (load("res://art/sprites/%s.png" % ARTE[t]) as Texture2D).get_image()

# 16/12/2026 (lote 21): as fachadas novas tem empena creme/bege acima do beiral (mercearia escalonada); com limiar 0,12 o creme puxava o matiz medio
# do telhado verde para amarelo. Telhado = pixel claramente colorido (saturacao > 0,35), nao parede clara.
const LIMIAR_SAT_TELHADO := 0.35
## Matiz medio (graus) do TERCO SUPERIOR opaco = telhado.
func _matiz_telhado(im: Image) -> float:
	var h: int = im.get_height() / 3
	var n: int = 0
	var sx: float = 0.0
	var sy: float = 0.0
	for y in range(h):
		for x in range(im.get_width()):
			var c: Color = im.get_pixel(x, y)
			if c.a > 0.8 and c.s > LIMIAR_SAT_TELHADO:
				sx += cos(deg_to_rad(c.h * 360.0))
				sy += sin(deg_to_rad(c.h * 360.0))
				n += 1
	if n == 0:
		return -1.0
	return fposmod(rad_to_deg(atan2(sy, sx)), 360.0)

## Assinatura de silhueta: altura opaca relativa em 12 colunas + proporcao (largura/altura).
func _silhueta(im: Image) -> Array:
	var w: int = im.get_width()
	var hh: int = im.get_height()
	var out: Array = []
	for k in range(12):
		var x: int = int((k + 0.5) * w / 12.0)
		var topo: int = hh
		for y in range(hh):
			if im.get_pixel(x, y).a > 0.5:
				topo = y
				break
		out.append(float(hh - topo) / float(hh))
	out.append(float(w) / float(hh) / 2.0)
	return out

func _dist_sil(a: Array, b: Array) -> float:
	var d: float = 0.0
	for i in range(a.size()):
		d += absf(float(a[i]) - float(b[i]))
	return d / float(a.size())

func _dist_matiz(a: float, b: float) -> float:
	var d: float = absf(a - b)
	return minf(d, 360.0 - d)

func _obj(L: Object, id: String) -> Dictionary:
	for o in L.objects:
		if String(o.id) == id:
			return o
	return {}

func _pegada(o: Dictionary) -> Rect2i:
	var x0: int = 999
	var y0: int = 999
	var x1: int = -1
	var y1: int = -1
	for b in o.bloqueia:
		x0 = mini(x0, int(o.x) + int(b[0])); x1 = maxi(x1, int(o.x) + int(b[0]))
		y0 = mini(y0, int(o.y) + int(b[1])); y1 = maxi(y1, int(o.y) + int(b[1]))
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

func _alcanca(s: Object, de: Vector2i, para: Vector2i) -> bool:
	var vis: Dictionary = {de: true}
	var fila: Array = [de]
	while not fila.is_empty():
		var c: Vector2i = fila.pop_front()
		if c == para:
			return true
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if n.x < 0 or n.y < 0 or n.x >= s.lay.w or n.y >= s.lay.h or vis.has(n) or s.bloqueada(n):
				continue
			vis[n] = true
			fila.append(n)
	return false

func _init() -> void:
	var s = FarmSim.new()
	var L = s.lay
	# ---- 1. ARQUITETURA: cada construcao tem arquivo, silhueta e (quando e do povoado) matiz de telhado proprios
	var hashes: Dictionary = {}
	var sil: Dictionary = {}
	var mat: Dictionary = {}
	for t in ARTE.keys():
		var im: Image = _img(t)
		hashes[t] = hash(im.get_data())
		sil[t] = _silhueta(im)
		mat[t] = _matiz_telhado(im)
		check(_obj(L, t if t != "casa_teo" else "casa_teo").size() > 0 or t == "casa" or t == "galinheiro", "construcao %s existe no layout" % t)
	var vals: Dictionary = {}
	for a in hashes.keys():
		vals[hashes[a]] = true
	check(vals.size() == ARTE.size(), "nenhuma construcao repete o mesmo arquivo de arte (%d)" % vals.size())
	var minimo_sil: float = 9.0
	var min_par: String = ""
	for a in LOTES_POVO:
		for b in ARTE.keys():
			if a == b:
				continue
			var ds: float = _dist_sil(sil[a], sil[b])
			var dm: float = _dist_matiz(float(mat[a]), float(mat[b]))
			# regra: nao basta trocar a cor; precisa diferir na SILHUETA, ou em silhueta+matiz moderado
			# 16/12/2026: tambem vale o criterio do gate de contorno (check_contorno.py, diretriz de Yan 15/12): perfil de telhado >= 0,06 e proporcao largura/altura
			# diferindo >= 0,10 (aqui o 13o elemento da assinatura e largura/altura/2, entao 0,05).
			var ok: bool = ds >= 0.085 or (ds >= 0.05 and dm >= 60.0) or (ds >= 0.06 and absf(float(sil[a][12]) - float(sil[b][12])) >= 0.05)
			if not ok:
				print("   [!] %s x %s: silhueta %.3f, matiz %.0f" % [a, b, ds, dm])
			if ds < minimo_sil:
				minimo_sil = ds
				min_par = "%s x %s" % [a, b]
			check(ok, "%s difere de %s por silhueta (%.3f) e nao so por cor (matiz %.0f)" % [a, b, ds, dm])
	print("   menor distancia de silhueta: %.3f (%s)" % [minimo_sil, min_par])
	var fam: Array = []
	for t in ARTE.keys():
		var h: float = float(mat[t])
		var achou: bool = false
		for f in fam:
			if _dist_matiz(h, float(f)) < 35.0:
				achou = true
		if not achou:
			fam.append(h)
	check(fam.size() >= 3, "pelo menos 3 familias de cor de telhado (marrom/vermelho, verde-musgo, ardosia): %d" % fam.size())
	check(_dist_matiz(float(mat["mercearia"]), float(mat["casa"])) >= 45.0, "mercearia nao tem mais o telhado marrom da casa (matiz %.0f x %.0f)" % [mat["mercearia"], mat["casa"]])
	# ---- 2. LOTES: funcao (entrada ou leitura), quintal com pecas proprias, ligacao com morador
	const PECAS := ["caixote", "banco", "varal", "mesa_feira", "poco", "rack_peixe", "barco", "lenha", "cerca_quebrada", "arbusto", "pedra", "barril"]
	var conj: Dictionary = {}
	var dono: Dictionary = {}          # peca -> construcao MAIS PROXIMA (posse do quintal), com ate 7 celulas de distancia
	var predios: Dictionary = {}
	for t2 in ARTE.keys():
		predios[t2] = _pegada(_obj(L, t2))
	for p in L.objects:
		if not (String(p.tipo) in PECAS):
			continue
		var pr: Rect2i = _pegada(p) if not p.bloqueia.is_empty() else Rect2i(int(p.x), int(p.y), 1, 1)
		var melhor: String = ""
		var dmin: int = 99
		for t2 in predios.keys():
			var r2: Rect2i = predios[t2]
			var dx: int = maxi(0, maxi(r2.position.x - pr.end.x + 1, pr.position.x - r2.end.x + 1))
			var dy: int = maxi(0, maxi(r2.position.y - pr.end.y + 1, pr.position.y - r2.end.y + 1))
			var dd: int = maxi(dx, dy)
			if dd < dmin:
				dmin = dd
				melhor = t2
		if dmin <= 7:
			dono[String(p.id)] = melhor
	for id in LOTES_POVO:
		var o: Dictionary = _obj(L, id)
		var tipos: Dictionary = {}
		var n: int = 0
		for p in L.objects:
			if dono.get(String(p.id), "") == id and not String(p.get("cond", "")).begins_with("andamento"):    # H1: pilhas de canteiro sao transitorias, nao identidade do quintal
				tipos[String(p.tipo)] = true
				n += 1
		var ident: Array = []
		for k in tipos.keys():
			if not (k in ["arbusto", "pedra", "barril"]):        # vegetacao/rocha genericas nao contam como identidade do quintal
				ident.append(k)
		print("   quintal %s: %s" % [id, str(ident)])
		conj[id] = ident
		check(n >= 2, "lote %s tem quintal com >=2 pecas proprias (%d: %s)" % [id, n, str(tipos.keys())])
		var func_ok: bool = false
		for g in o.gatilhos:
			if String(g.tipo).begins_with("sala:") or String(g.tipo) in ["ler", "obra"]:    # H1: a ruina oferece reforma (obra) em vez de so observar
				func_ok = true
		check(func_ok, "lote %s tem funcao jogavel (entrar ou observar)" % id)
	for i in range(LOTES_POVO.size()):
		for j in range(i + 1, LOTES_POVO.size()):
			var A: Array = conj[LOTES_POVO[i]]
			var B: Array = conj[LOTES_POVO[j]]
			var inter: int = 0
			for x in A:
				if B.has(x):
					inter += 1
			var uni: int = A.size() + B.size() - inter
			var jac: float = float(inter) / float(maxi(1, uni))
			check(jac < 0.5, "quintais %s e %s nao sao o mesmo conjunto de pecas (Jaccard %.2f)" % [LOTES_POVO[i], LOTES_POVO[j], jac])
	# PRACA: o centro do povoado tem mobiliario com funcao (poco, barraca, quadro, banco) dentro da area de terra batida
	var mob: int = 0
	for id in ["vpoco", "vmesa", "vquadro", "vbanco1"]:
		var po: Dictionary = _obj(L, id)
		if not po.is_empty() and (L.terreno(Vector2i(int(po.x), int(po.y) + 1)) == "p" or L.terreno(Vector2i(int(po.x), int(po.y) - 1)) == "p"):
			mob += 1
	check(mob == 4, "praca com poco, barraca, quadro de avisos e banco assentes na terra batida (%d/4)" % mob)
	# MM13-M: acesso de servico distinto do percurso publico, oficina afastada da borda.
	var ofi: Dictionary = _obj(L, "oficina")
	var maior_x: int = 0
	for b in ofi.bloqueia:
		maior_x = maxi(maior_x, int(ofi.x) + int(b[0]))
	check(L.w - 1 - maior_x >= 8, "oficina com pelo menos 8 celulas de folga leste")
	for pid in ["vlenha1", "vcaixote2", "vbarril3", "vlenha2"]:
		var peca: Dictionary = _obj(L, pid)
		check(int(peca.x) >= 72, "peca de oficio no patio lateral: " + pid)
	check(_obj(L, "vcaixote2").tipo == "lenha", "madeira da oficina nao usa sprite de frutas")
	check(_obj(L, "placa_mercearia").is_empty(), "placa repetida sem funcao removida")
	var origem := Vector2i(int(L.spawn.x), int(L.spawn.y))
	check(_alcanca(s, origem, Vector2i(75, 16)), "patio de servico alcancavel a pe")
	check(_alcanca(s, origem, Vector2i(3, 18)), "porteira oeste alcancavel pela nova trilha")
	# cada peca de cenario legivel tem micro-historia (texto curto)
	var com_texto: int = 0
	var longos: int = 0
	for o in L.objects:
		for g in o.gatilhos:
			if String(g.tipo) == "ler":
				com_texto += 1
				if String(g.texto).length() > 64:
					longos += 1
	check(com_texto >= 14, "micro-historias ambientais no mapa (>=14): %d" % com_texto)
	check(longos == 0, "textos de observacao cabem no aviso (<=64 caracteres): %d longos" % longos)
	# ---- 3. INTERIORES com planta propria
	var chaves: Dictionary = {}
	for id in ["mercearia", "teo", "oficina"]:
		var sd: Dictionary = L.salas.get(id, {})
		check(not sd.is_empty(), "sala %s existe" % id)
		var tex: Texture2D = load("res://art/" + String(sd.arte) + ".png")
		if sd.has("alas"):
			check(tex!=null and tex.get_size()=={"teo":Vector2(176,144),"oficina":Vector2(240,159),"mercearia":Vector2(256,192)}[id],"fonte original de "+id)
			var composta:=preload("res://scripts/world/fornada_view.gd").new().sala(id,sd)
			tex=ImageTexture.create_from_image(composta)
		check(tex != null and tex.get_width() >= int(sd.w) * 16 - 2 and tex.get_height() >= int(sd.h) * 16 - 16, "arte da sala %s cobre a grade (%dx%d)" % [id, int(sd.w), int(sd.h)])
		var k: String = "%d_%d_%s" % [int(sd.w), int(sd.h), str(sd.saida)]
		check(not chaves.has(k), "sala %s tem planta/porta diferentes das outras salas (%s)" % [id, k])
		chaves[k] = true
		check(sd.get("leituras", []).size() >= 3 or id == "mercearia", "sala %s tem objetos com funcao/leitura" % id)
		for q in sd.saida:
			check(not L.sala_bloqueada(Vector2i(int(q[0]), int(q[1])), id), "saida de %s livre" % id)
		# do spawn alcanca todas as leituras (adjacente livre) sem atravessar objetos
		var spawn := Vector2i(int(sd.spawn[0]), int(sd.spawn[1]))
		check(not L.sala_bloqueada(spawn, id), "spawn de %s livre" % id)
		for l in sd.get("leituras", []):
			var alcanca: bool = false
			for q in l.cells:
				var qc := Vector2i(int(q[0]), int(q[1]))
				check(L.sala_bloqueada(qc, id), "leitura de %s em celula de objeto" % id)
				for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if not L.sala_bloqueada(qc + d, id):
						alcanca = true
			check(alcanca, "leitura '%s' de %s tem celula livre adjacente" % [String(l.texto).left(20), id])
	# ---- 4. CIRCULACAO: do spawn da fazenda ate cada porta, praca, margem da lagoa do povoado; sem teleporte
	var spawn_f := Vector2i(int(L.spawn[0]), int(L.spawn[1]))
	var portas: Dictionary = {"mercearia": Vector2i(49, 17), "teo": Vector2i(60, 11), "oficina": Vector2i(69, 18)}
	for id in portas.keys():
		check(_alcanca(s, spawn_f, portas[id]), "da fazenda a pe ate a porta de %s sem atravessar objeto" % id)
		var o: Dictionary = _obj(L, "casa_teo" if id == "teo" else id)
		var tem: bool = false
		for g in o.gatilhos:
			if String(g.tipo) == "sala:" + id and Vector2i(int(o.x) + int(g.dx), int(o.y) + int(g.dy)) == portas[id]:
				tem = true
		check(tem, "gatilho de entrada de %s na celula esperada %s" % [id, str(portas[id])])
	check(_alcanca(s, spawn_f, Vector2i(57, 21)), "praca alcancavel a pe")
	var agua: int = 0
	var margem := Vector2i(-1, -1)
	for y in range(L.h):
		for x in range(40, L.w):
			if L.terreno(Vector2i(x, y)) == "w":
				agua += 1
	check(agua >= 20, "lagoa do povoado existe (%d celulas de agua)" % agua)
	for c in [Vector2i(65, 9), Vector2i(65, 10)]:
		if L.terreno(c) != "w" and not s.bloqueada(c) and L.terreno(c + Vector2i(0, -1)) == "w":
			margem = c
	check(margem.x > 0 and _alcanca(s, spawn_f, margem), "margem da lagoa do povoado (celula livre ao lado da agua) alcancavel a pe: %s" % str(margem))
	# ruina: sem entrada (fachada so observavel) e sobreposicao zero entre pegadas de construcoes
	var pegs: Array = []
	for t in ["casa", "galinheiro", "mercearia", "casa_teo", "oficina", "ruina"]:
		var o: Dictionary = _obj(L, t)
		if not o.is_empty():
			pegs.append([t, _pegada(o)])
	for i in range(pegs.size()):
		for j in range(i + 1, pegs.size()):
			check(not (pegs[i][1] as Rect2i).intersects(pegs[j][1]), "pegadas de %s e %s nao se sobrepoem" % [pegs[i][0], pegs[j][0]])
	var ru: Dictionary = _obj(L, "ruina")
	var ruina_entra: bool = false
	for g in ru.gatilhos:
		if String(g.tipo).begins_with("sala:"):
			ruina_entra = true
	check(not ruina_entra, "cabana abandonada nao tem entrada (gancho de restauracao futura, nao um interior vazio)")
	# nenhuma construcao assenta sobre caminho ou agua
	for t in ["mercearia", "casa_teo", "oficina", "ruina"]:
		var r2: Rect2i = _pegada(_obj(L, t))
		var ruim: int = 0
		for y in range(r2.position.y, r2.end.y):
			for x in range(r2.position.x, r2.end.x):
				if L.terreno(Vector2i(x, y)) != "g":
					ruim += 1
		check(ruim == 0, "%s assenta so sobre grama (%d celulas de caminho/agua)" % [t, ruim])
	# ---- 5. SIMULACAO: entrar, observar (micro-historia), conversar, horario, save
	var a = FarmSim.new()
	a.loc = "fazenda"
	a.minute = 600.0
	a.pos = FarmSim._centro(Vector2i(60, 12))
	a.facing = "cima"
	var tent: int = 0
	while a.loc == "fazenda" and tent < 20:
		a.mover(Vector2(0, -1), 0.05)
		tent += 1
	check(a.loc == "teo" and a.celula() == Vector2i(4, 7), "pisar na porta do Teo entra na sala 'teo' (%s %s)" % [a.loc, str(a.celula())])
	a.pos = FarmSim._centro(Vector2i(4, 7))
	a.facing = "cima"
	a.pos = FarmSim._centro(Vector2i(4, 7))
	var ctx: Dictionary = a.contexto()      # alvo = (4,6) = mesa de limpar peixe
	check(String(ctx.tipo) == "ler" and String(ctx.texto).length() > 8, "diante da mesa do Teo: 'Observar' com micro-historia (%s)" % str(ctx.get("tipo", "")))
	var lg: int = a.log.size()
	var r: Dictionary = a.usar()
	var emitiu: bool = false
	for e in a.log.slice(lg):
		if String(e).begins_with("aviso:") and String(e).length() > 10:
			emitiu = true
	check(bool(r.get("ok", false)) and emitiu, "observar emite o texto ambiental sem custo de energia")
	var en0: float = float(a.energy)
	a.usar()
	check(float(a.energy) == en0, "observar nao gasta energia")
	var out_ok: bool = true
	a.pos = FarmSim._centro(Vector2i(3, 7))
	a.facing = "baixo"
	var t2: int = 0
	while a.loc == "teo" and t2 < 30:
		a.mover(Vector2(0, 1), 0.05)
		t2 += 1
	check(a.loc == "fazenda" and a.celula() == Vector2i(60, 12), "sair da casa do Teo volta a fazenda na celula diante da porta (%s %s)" % [a.loc, str(a.celula())])
	# oficina: fechada de madrugada, aberta de dia, Bento atras da bancada, conversar na frente
	check(not L.sala_aberta("oficina", 400.0) and L.sala_aberta("oficina", 420.0) and not L.sala_aberta("oficina", 1080.0), "oficina abre 7h e fecha 18h")
	var b = FarmSim.new()
	b.loc = "oficina"
	b.minute = 600.0
	b.pos = FarmSim._centro(Vector2i(8, 7))
	b.facing = "cima"
	var cb: Dictionary = b.contexto()
	check(String(cb.tipo) == "conversar" and String(cb.get("morador", "")) == "bento", "diante da bancada: Conversar com Bento (%s)" % str(cb.get("tipo", "")))
	check(Moradores.DADOS.has("bento") and Moradores.DADOS["bento"].has("falas") and Moradores.DADOS["bento"].falas.size() >= 4, "Bento tem falas por amizade")
	var st: Dictionary = b.vizinhos.estado.get("bento", {})
	check(not bool(st.get("presente", false)), "Bento fixo na oficina nao vaga pela fazenda")
	b.minute = 1100.0
	var cb2: Dictionary = b.contexto()
	check(String(cb2.tipo) != "conversar", "depois das 18h Bento nao atende")
	# save v9 inalterado dentro das novas salas
	check(Defs.SAVE_VERSION == 9, "versao do save continua 9")
	for id in ["teo", "oficina"]:
		var c2 = FarmSim.new()
		c2.loc = id
		c2.pos = FarmSim._centro(Vector2i(int(L.salas[id].spawn[0]), int(L.salas[id].spawn[1])))
		var d: Dictionary = c2.para_dict()
		check(FarmSim.validar(d) == "", "save dentro de %s valida" % id)
		var c3 = FarmSim.new()
		check(c3.de_dict(d) == "" and c3.loc == id, "save/carga preserva a sala %s" % id)
		c2.dormir(true)
		check(c2.loc == "casa", "meia-noite dentro de %s: acorda em casa" % id)
	# ---- 6. Teo: rotina ligada ao oficio (lagoa do povoado de manha, praca ao meio-dia), sempre andando
	var rot: Array = Moradores.DADOS["teo"].rotina.util
	var cells: Array = []
	for e in rot:
		cells.append(e.cell)
	check(cells.has([65, 9]) and cells.has([58, 21]), "rotina de Teo: pesca na margem da lagoa do povoado e almoca na praca")
	check(Moradores.DADOS["teo"].entrada == [60, 11], "Teo mora na porta da casa nova (60,11)")
	for e in rot:
		if e.cell != null:
			var cc := Vector2i(int(e.cell[0]), int(e.cell[1]))
			check(not s.bloqueada(cc), "destino da rotina do Teo livre: %s" % str(cc))
	var fp: Array = Defs.FEIRAS[0].evento.praca
	check(Vector2i(int(fp[0]), int(fp[1])) == Vector2i(57, 21) and not s.bloqueada(Vector2i(57, 21)), "feira acontece na praca nova (57,21), nao no portao da fazenda")
	# fazenda: caixa de remessa tem arte reconhecivel e continua no mesmo lugar (acesso pelo sul)
	var cx: Dictionary = _obj(L, "caixa")
	check(not cx.is_empty() and int(cx.x) == 4 and int(cx.y) == 9, "caixa de remessa na posicao definida (4,9) com acesso pelo sul")
	check(load("res://art/sprites/remessa_f1.png") != null, "arte da caixa de remessa com bandeira existe")
	print("MM12-ID checks=%d falhas=%d" % [checks, falhas])
	print("MM12_ID_OK" if falhas == 0 else "MM12_ID_FALHOU")
	quit(0 if falhas == 0 else 1)
