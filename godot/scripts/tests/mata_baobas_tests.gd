extends SceneTree
## MM21: Mata dos Baobas (regiao leste). Mapa 128x38, trilhas/clareira/lago/enseada/acampamento, coleta real, movimento de entrada e retorno,
## persistencia no save, agenda do Teo na regiao e ausencia de arvores em fileira. Sem arte nova (so ativos ja aprovados).
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Agenda = preload("res://scripts/sim/agenda_npc.gd")
const Colecoes = preload("res://scripts/sim/colecoes.gd")
## Trechos de agua transformados em terra pela MM56. Declarados por
## coordenada para confirmar a geometria nova sem afrouxar o baseline MM45-48.
## [linha, coluna inicial, coluna final inclusiva]
const PONTA_MM56_FAIXAS := [
	[52,104,113], [53,102,115], [54,100,117], [55,99,118],
	[56,98,118], [57,97,119], [58,97,120], [59,95,120],
	[60,94,121], [61,96,121], [62,98,121], [63,97,120],
	[64,98,119], [65,100,117], [66,102,115], [67,105,114],
]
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

func frente_de(s: Object, o: Dictionary, dx: int = 0, dy: int = 1, face: String = "cima") -> void:
	s.loc = "fazenda"
	s.pos = FarmSim._centro(Vector2i(int(o.x) + dx, int(o.y) + dy))
	s.facing = face
	s.energy = 100

func da_mata(s: Object, tipo: String, com_recurso: String = "") -> Array:
	var out: Array = []
	for o in s.lay.objects:
		if String(o.id).begins_with("mb_") and String(o.tipo) == tipo and (com_recurso == "" or String(o.get("recurso", {}).get("item", "")) == com_recurso):
			out.append(o)
	return out

## BFS 4-vizinhos pelas celulas andaveis do mapa (agua e pegadas bloqueiam).
func caminho(s: Object, de: Vector2i, para: Vector2i) -> Array:
	var prev: Dictionary = {de: de}
	var fila: Array = [de]
	var i: int = 0
	while i < fila.size():
		var c: Vector2i = fila[i]
		i += 1
		if c == para:
			break
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + d
			if prev.has(n) or not s.lay.dentro(n) or s.lay.terreno(n) == "w" or s.lay.bloqueada(n):
				continue
			# A soleira muda de sala. Travessias externas, como as do guia,
			# devem contorná-la mesmo que o piso dessa célula seja livre.
			var gatilho:=String(s.lay.gatilho(n).get("tipo",""))
			if gatilho=="entrar_casa" or gatilho.begins_with("sala:"): continue
			prev[n] = c
			fila.append(n)
	if not prev.has(para):
		return []
	var rota: Array = [para]
	while rota[0] != de:
		rota.push_front(prev[rota[0]])
	return rota

## Anda de verdade (mover/colisao do jogo) pelas celulas da rota; devolve false se travar.
func andar(s: Object, rota: Array) -> bool:
	var maior: float = 0.0
	for k in range(1, rota.size()):
		var alvo: Vector2 = FarmSim._centro(rota[k])
		var tent: int = 0
		while s.pos.distance_to(alvo) > 1.5 and tent < 400:
			var antes: Vector2 = s.pos
			s.mover((alvo - s.pos).normalized(), minf(0.05, maxf(0.002, s.pos.distance_to(alvo) / 70.0)))   # nunca passa do alvo
			maior = maxf(maior, s.pos.distance_to(antes))
			tent += 1
			if s.lay.bloqueada(s.celula()):
				print("DEBUG bloqueada em ", s.celula(), " rota k=", k)
				return false
		if s.pos.distance_to(alvo) > 1.5:
			print("DEBUG travou k=%d/%d pos=%s alvo=%s cel=%s prox=%s" % [k, rota.size(), str(s.pos), str(alvo), str(rota[k - 1]), str(rota[k])])
			return false
	return maior <= 4.0

func rodar() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	await process_frame
	var s = FarmSim.new()
	var L: Object = s.lay
	# ---- estrutura: mapa estendido, regiao declarada, identidade e densidade
	check(L.w == 128 and L.rows.slice(0,56).size() == 56 and L.dentro(Vector2i(127,55)) and String(L.rows[0]).length() == 128, "mapa 128x56 (Mata dos Baobás preservada e Vale do Sul)")
	check(L.h == 72 and L.rows.size() == 72 and L.rows.slice(56).all(func(r): return String(r).length() == 128), "costa sul de 128x16")
	var novos: Array = []
	for o in L.objects:
		if String(o.id).begins_with("mb_"):
			novos.append(o)
	check(novos.size() >= 250, "regiao com densidade ambiental (%d objetos)" % novos.size())
	var tipos: Dictionary = {}
	for o in novos:
		tipos[String(o.tipo)] = true
	for t in ["baoba", "tamarindo", "pandano", "ravenala", "palmeira_rafia", "coqueiro", "aloe", "taboa", "junco", "samambaia", "acacia", "pedra", "placa", "lenha", "barril", "varal"]:
		check(tipos.has(t), "familia presente na mata: " + t)
	check(tipos.size() >= 22, "variedade de especies na regiao (%d tipos)" % tipos.size())
	var vazio: bool = false
	for o in novos:
		if not Defs.ITENS.has(String(o.get("recurso", {}).get("item", "racao"))):
			vazio = true
		if int(o.x) < 80 or int(o.x) >= 128 or int(o.y) < 0 or int(o.y) >= 38 or L.terreno(Vector2i(int(o.x), int(o.y))) == "w":
			vazio = true
	check(not vazio, "todo objeto da mata esta no bloco novo, em terra e com item valido")
	# ---- pegadas: nenhuma arvore sobre trilha; nenhum objeto sobre agua
	var sobre_trilha: int = 0
	for o in novos:
		if String(o.tipo) in ["baoba", "tamarindo", "pandano", "ravenala", "coqueiro", "mangueira"] and L.terreno(Vector2i(int(o.x), int(o.y))) == "p":
			sobre_trilha += 1
	check(sobre_trilha == 0, "nenhuma arvore plantada em cima da trilha")
	# ---- sem arvores em fileira (4 em linha com passo regular)
	var arv: Dictionary = {}
	for o in novos:
		if String(o.tipo) in ["baoba", "tamarindo", "pandano", "ravenala", "bambu", "palmeira_rafia", "mangueira", "bananeira", "coqueiro", "acacia", "jacaranda", "hibisco"]:
			arv[Vector2i(int(o.x), int(o.y))] = true
	var fileiras: int = 0
	for c in arv.keys():
		for d in [Vector2i(1, 0), Vector2i(0, 1)]:
			for passo in [1, 2, 3]:
				if arv.has(c + d * passo) and arv.has(c + d * passo * 2) and arv.has(c + d * passo * 3):
					fileiras += 1
	check(fileiras == 0, "nenhuma fileira de 4 arvores com passo regular (%d)" % fileiras)
	# ---- terreno: lago interno, riacho que nasce na borda e termina nele, enseada ligada ao mar, 3+ trilhas
	var agua_lago: int = 0
	var trilha: int = 0
	for y in range(0, 20):
		for x in range(80, 128):
			var t: String = L.terreno(Vector2i(x, y))
			agua_lago += 1 if t == "w" else 0
	for y in range(0, 34):
		for x in range(80, 128):
			trilha += 1 if L.terreno(Vector2i(x, y)) == "p" else 0
	check(agua_lago >= 70 and trilha >= 150, "lago/riacho (%d celulas) e trilhas de terra (%d) existem" % [agua_lago, trilha])
	# ---- alcance: toda a regiao a partir da estrada da vila, por caminhada real
	var estrada := Vector2i(77, 19)
	var alvos: Dictionary = {"acampamento": Vector2i(116, 23), "clareira": Vector2i(99, 11), "enseada": Vector2i(93, 27), "margem do lago": Vector2i(108, 10), "pedral": Vector2i(121, 15)}
	s.loc = "fazenda"
	s.pos = FarmSim._centro(estrada)
	var inicio: Vector2 = s.pos
	for nome in alvos.keys():
		s.loc = "fazenda"
		s.pos = FarmSim._centro(estrada)
		var rota: Array = caminho(s, estrada, alvos[nome])
		check(rota.size() > 0, "rota existe da estrada da vila ate " + String(nome) + " (%d celulas)" % rota.size())
		if rota.size() > 0:
			check(andar(s, rota) and s.celula() == alvos[nome] and s.loc == "fazenda", "caminhada real ate " + String(nome) + ", sem salto nem celula bloqueada")
			var volta: Array = caminho(s, alvos[nome], estrada)
			check(andar(s, volta) and s.celula() == estrada, "retorno a estrada da vila a partir de " + String(nome))
	# ---- entrada pela vila: a trilha continua a estrada existente e o jogador cruza a antiga borda (x 79 -> 80)
	var rota_borda: Array = caminho(s, Vector2i(70, 19), Vector2i(90, 19))
	s.loc = "fazenda"
	s.pos = FarmSim._centro(Vector2i(70, 19))
	check(rota_borda.size() > 0 and andar(s, rota_borda) and s.celula() == Vector2i(90, 19), "cruza a antiga borda leste (x=79) caminhando")
	# ---- pontos de interesse: placas de descoberta
	var placas: Array = da_mata(s, "placa")
	check(placas.size() >= 5, "placas de descoberta ao longo das trilhas (%d)" % placas.size())
	var lidas: int = 0
	for p in placas:
		frente_de(s, p)
		var c: Dictionary = s.contexto()
		if String(c.get("tipo", "")) == "ler" and String(c.get("texto", "")).length() > 30:
			lidas += 1
	check(lidas == placas.size(), "toda placa abre um texto de descoberta (%d/%d)" % [lidas, placas.size()])
	# ---- coleta com a mao: folha de aloe (rebrota); ferramenta nao e exigida
	for item in ["aloe"]:
		var cand: Array = []
		for o in L.objects:
			if String(o.id).begins_with("mb_") and String(o.get("recurso", {}).get("item", "")) == item:
				cand.append(o)
		check(cand.size() >= 5, "recursos de %s na mata (%d)" % [item, cand.size()])
		if cand.is_empty():
			continue
		var o: Dictionary = cand[0]
		var rota_r: Array = []
		var base := Vector2i(int(o.x), int(o.y))
		var parado: Vector2i = Vector2i(-1, -1)
		var face: String = ""
		for d in [["cima", Vector2i(0, 1)], ["baixo", Vector2i(0, -1)], ["esq", Vector2i(1, 0)], ["dir", Vector2i(-1, 0)]]:
			var cp: Vector2i = base + d[1]
			if L.dentro(cp) and L.terreno(cp) != "w" and not L.bloqueada(cp):
				parado = cp
				face = String(d[0])
				rota_r = caminho(s, estrada, cp)
				if not rota_r.is_empty():
					break
		check(not rota_r.is_empty(), "ha celula de acesso para " + String(o.id))
		s.loc = "fazenda"
		s.pos = FarmSim._centro(estrada)
		check(andar(s, rota_r), "o jogador anda ate o recurso " + String(o.id))
		s.facing = face
		s.energy = 100
		s.tool_idx = Defs.TOOLS.find("mao")
		var ctx: Dictionary = s.contexto()
		check(ctx.tipo == "coletar_recurso" and ctx.ok and String(ctx.rotulo).begins_with("Juntar"), "mao oferece juntar %s (%s)" % [item, String(ctx.get("rotulo", ""))])
		var n0: int = int(s.inv.get(item, 0))
		var xp0: int = int(s.xp.get("coleta", 0))
		var e0: int = s.energy
		check(s.usar().ok and int(s.inv.get(item, 0)) >= n0 + 1 and int(s.xp.get("coleta", 0)) > xp0 and s.energy < e0, "juntar %s: item, XP e energia" % item)
		check(not s.recurso_disponivel(String(o.id)) and int(s.prog.stats.get("coletou_" + item, 0)) >= 1, "recurso colhido some e a estatistica da colecao sobe (%s)" % item)
		var reb: int = int(o.recurso.rebrota)
		s.day += reb - 1
		check(not s.recurso_disponivel(String(o.id)), "antes de %d dias ainda nao rebrotou" % reb)
		s.day += 1
		check(s.recurso_disponivel(String(o.id)), "apos %d dias rebrotou (%s)" % [reb, item])
		s.day += 0
		var d2: Dictionary = s.para_dict()
		var s2 = FarmSim.new()
		check(s2.de_dict(JSON.parse_string(JSON.stringify(d2))) == "" and s2.recurso_disponivel(String(o.id)) and int(s2.inv.get(item, 0)) == int(s.inv.get(item, 0)), "save/load preserva estoque e estado do recurso (%s)" % item)
	# ---- colecao: itens novos aparecem em "Natureza" e ficam vistos depois da primeira coleta
	var ent: Array = Colecoes.entradas(1, s.prog.stats)
	var vistos: int = 0
	var ids: Array = []
	for e in ent:
		ids.append(String(e.id))
		if String(e.id) == "aloe" and bool(e.visto):
			vistos += 1
	check(ids.has("aloe") and vistos == 1, "colecao Natureza lista o aloe da mata e marca como visto depois da coleta")
	check(Defs.ITENS.has("aloe") and int(Defs.ITENS.aloe.venda) > 0, "novo recurso tem ID comercial no catálogo, independente da quantidade de páginas")
	# ---- raçao do capim da mata (foice) e madeira das galhadas: mesma regra das terras da fazenda
	var capim: Array = da_mata(s, "capim_alto")
	var gal: Array = da_mata(s, "galhada")
	check(capim.size() >= 8 and gal.size() >= 5, "capim de foice (%d) e galhadas de madeira (%d) na mata" % [capim.size(), gal.size()])
	# ---- agenda do Teo: variantes verao/outono (enseada) e primavera/inverno (lago) levam o morador de fato ate la, andando
	var regras: Dictionary = s.vizinhos.agendas
	var dia_enseada: int = 0
	var dia_lago: int = 0
	for d in range(1, 113):
		var v: String = Agenda.selecionar(regras, "teo", d, "sol")
		if v == "teo_enseada_mata" and dia_enseada == 0:
			dia_enseada = d
		if v == "teo_lago_mata" and dia_lago == 0:
			dia_lago = d
	check(dia_enseada > 0 and dia_lago > 0, "agenda do Teo seleciona as visitas a mata (dias %d e %d)" % [dia_enseada, dia_lago])
	for par in [[dia_enseada, Vector2i(93, 27), 421.0], [dia_lago, Vector2i(108, 10), 451.0], [9, Vector2i(45,45),421.0], [23, Vector2i(21,52),841.0], [3, Vector2i(65,9),451.0], [10, Vector2i(30,17),421.0], [10, Vector2i(50,18),871.0], [31, Vector2i(19,41),421.0], [31, Vector2i(93,27),871.0], [59, Vector2i(54,17),421.0], [59, Vector2i(16,21),871.0], [87, Vector2i(65,9),421.0], [87, Vector2i(93,27),871.0]]:
		var s3 = FarmSim.new()
		s3.day = int(par[0])
		s3.clima = "sol"
		s3.vizinhos.novo_dia(int(par[0]))
		s3.loc = "fazenda"
		s3.pos = FarmSim._centro(Vector2i(2, 2))
		s3.minute = float(par[2])
		var anterior: Vector2 = Vector2.ZERO
		var salto: float = 0.0
		var chegou: bool = false
		var t: float = 0.0
		while t < 260.0 and not chegou:
			s3.tick_mundo(0.1)
			t += 0.1
			if s3.vizinhos.presente("teo"):
				var p: Vector2 = s3.vizinhos.estado.teo.pos
				if anterior != Vector2.ZERO:
					salto = maxf(salto, p.distance_to(anterior))
				anterior = p
				chegou = s3.vizinhos.celula("teo") == Vector2i(par[1])
		check(chegou, "Teo caminha ate o destino no dia %d: celula %s em %.0f s (sem teleporte, salto max %.1f px)" % [int(par[0]), str(par[1]), t, salto])
		check(salto <= 3.6, "Teo nao teleporta no percurso longo (salto max %.2f px)" % salto)
	# ---- MM21-F: aloe colhido nao some - mostra sprite f2 (sem espiga) com mesma base; objeto segue condicionado ao recurso
	var f1: Texture2D = load("res://art/sprites/aloe_f1.png")
	var f2: Texture2D = load("res://art/sprites/aloe_f2.png")
	check(f1 != null and f2 != null and absi(f1.get_width() - f2.get_width()) <= 6 and absi(f1.get_height() - f2.get_height()) <= 8, "aloe_f2 (colhido) existe e tem escala compativel com aloe_f1 (%s x %s)" % [str(f2.get_size()) if f2 else "-", str(f1.get_size()) if f1 else "-"])
	var wv_src: String = FileAccess.get_file_as_string("res://scripts/world/world_view.gd")
	check(wv_src.contains("_aloes") and wv_src.contains("sprites/aloe_f2"), "world_view troca a textura do aloe pelo estado de recurso (sem sumir)")
	# ---- rebanho e pasto da fazenda intactos (regiao nova nao os afeta)
	var gs = FarmSim.new()
	check(gs.rebanho.cells.size() > 0 and Vector2i(gs.rebanho.cells.keys()[0]).x < 80, "pasto do rebanho permanece na fazenda (celulas %d)" % gs.rebanho.cells.size())
	mundo()
	pesqueiros()
	print("MATA_BAOBAS checks=%d falhas=%d" % [checks, falhas])
	print("MATA_BAOBAS_OK" if falhas == 0 else "MATA_BAOBAS_FALHA")
	quit(1 if falhas > 0 else 0)

func pesqueiros() -> void:
	var s = FarmSim.new()
	s.tool_idx = 3
	var estrada := Vector2i(77,19)
	s.pos = FarmSim._centro(estrada)
	var antes: Dictionary = s.para_dict()
	check(s.previsao_pesca("mata").comum == "truta" and s.previsao_pesca("enseada").comum == "bagre" and s.previsao_pesca("lagoa").comum == "carpa","perfis de primavera")
	check(s.previsao_pesca("mata").valor != s.previsao_pesca("enseada").valor and s.para_dict() == antes,"previsão econômica pura")
	for par in [["mata",Vector2i(108,10),"dir"],["enseada",Vector2i(93,27),"baixo"]]:
		var local: String = par[0]
		var rota := caminho(s,s.celula(),par[1])
		check(not rota.is_empty() and andar(s,rota),"anda até "+local)
		s.facing = par[2]
		check(s.contexto().get("habitat") == local and s.usar().ok,"lança em "+local)
		var peixe: String = s.peixe_da_linha()
		var n: int = s.previsao_pesca(local).hoje
		s.facing = "cima"
		check(s.pescar_resolver(true).get("peixe") == peixe and s.previsao_pesca(local).hoje == n-1 and s.lagoa_pescavel() == 54,"estoque da origem "+local)
		check(s.contexto().tipo != "pescar","terra seca "+local)
	check(s.pescas_hoje == 2 and s.habitats.size() == 2,"mesma cota em dois locais")
	s._receber("abobora",1,true)
	var d: Dictionary = s.para_dict()
	var t = FarmSim.new()
	check(d.versao == 22 and t.de_dict(JSON.parse_string(JSON.stringify(d))) == "" and t.para_dict() == d,"reabre ecologia e graus")
	for invalido in [null,{},{"mar":{}},{"mata":{"bagre":0}},{"enseada":{"truta":15,"bagre":0,"carpa":0}}]:
		var ruim := d.duplicate(true)
		ruim.habitats = invalido
		check(t.de_dict(ruim) != "" and t.para_dict() == d,"habitat inválido")
	s.facing = "baixo"
	s.habitats.enseada = {"carpa":0.0,"truta":0.0,"bagre":0.0}
	check(not s.contexto().ok and s.usar().motivo == "lagoa_vazia" and s.pescas_hoje == 2,"enseada vazia")
	for i in 3:
		var prev: int = s.previsao_pesca("enseada").amanha
		s.dormir(false)
		check(s.previsao_pesca("enseada").hoje == prev,"recuperação prevista")
	check(s.previsao_pesca("enseada").hoje > 0 and s.previsao_pesca("mata").hoje >= 53,"recuperação independente")

## Máscara independente do gerador. A restauração acontece só na cópia
## de teste, depois de verificar o piso e o estoque atuais célula a célula.
func agua_antes_das_trilhas(s: Object) -> Array:
	var linhas: Array = s.lay.mundo.agua.duplicate()
	var alteradas := {}
	var totais := {"L":0, "N":0, "R":0, "S":0}
	var obras := {
		"L":[[13,36,38],[13,41,41],[14,41,41],[15,41,41],[16,41,41],
			[17,41,42],[18,42,42],[19,42,43],[22,42,43],[23,42,43],[24,42,42]],
		"N":[[2,67,69]], "R":[[5,111,113]],
		"S":[[58,123,126],[59,122,126],[60,122,126],[61,122,126],
			[62,122,125],[63,121,125],[64,122,124],[65,122,124],[66,122,124]],
	}
	for chave in obras:
		for faixa in obras[chave]:
			var y: int = faixa[0]
			for x in range(faixa[1],faixa[2]+1):
				var c := Vector2i(x,y)
				assert(not alteradas.has(c))
				alteradas[c] = true
				totais[chave] += 1
				var piso: String = s.lay.terreno(c)
				if chave == "L":
					check(piso == "w" and s.lay.bloqueada(c) and linhas[y][x] == "L"
						and s.lay.corpo_agua(c).get("id")=="lagoa_fazenda", "Córrego da vila " + str(c))
				else:
					var seco: bool = piso in ["g","p"] if chave == "S" else piso == "p" and not s.lay.bloqueada(c)
					check(seco and linhas[y][x] == "." and s.lay.corpo_agua(c).is_empty(), "Travessias e farol " + str(c))
				linhas[y][x] = "." if chave == "L" else chave
	check(totais == {"L":17, "N":3, "R":3, "S":37}, "Escopo das obras de água")
	# SHA-256 das 128×72 células anteriores, sem quebras entre linhas.
	check("".join(linhas).sha256_text()=="162fb589956b4fd78b299a3f8698ecb292672ca1684b79b5dce729958600c3cf",
		"Fora das 60 células, hidrografia intacta")
	return linhas

func mundo() -> void:
	var s = FarmSim.new()
	var contagem := {}
	var anterior := {}
	var pontes := 0
	var secos_feira := 0
	var secos_redes := 0
	var primeiro_mar_mm47 := [39,77,77,80,82,83,84,83,80,78,78,79,79,71,70,0]
	var primeiro_mar_mm46 := [39,41,44,49,50,52,53,54,53,51,50,42,44,44,38,0]
	# As contagens originais continuam sendo verificados sobre a agua anterior
	# a MM56. A expansao converte 62 celulas acima de y=56 e 260 no mar sul.
	var retiradas_antigas := 0
	var retiradas_sul := 0
	var terra_valida := true
	var enseada := 0
	# Recorte independente do gerador, 83 células do mar da #28.
	for faixa in [[35,99,106],[36,99,106],[37,99,106],[38,98,106],[39,98,107],
			[40,98,108],[41,98,107],[42,99,107],[43,100,106],[44,102,104]]:
		for x in range(faixa[1],faixa[2]+1):
			var ponto := Vector2i(x,faixa[0])
			check(s.lay.terreno(ponto) in ["g","p"] and s.lay.corpo_agua(ponto).is_empty(),"Enseada seca "+str(ponto))
			enseada += 1
	check(enseada==83,"Enseada dos Panos")
	var fibras:=0
	var limites:=[[74,89],[72,89],[71,89],[70,91],[69,91],[69,97],[68,98],[68,91],[68,91],[68,90],[69,88],[70,88],[70,89],[71,89],[72,87],[74,84],[79,83]]
	for linha in limites.size():
		for x in range(limites[linha][0],limites[linha][1]+1):
			var c:=Vector2i(x,linha+36)
			check(s.lay.terreno(c) in ["g","p"] and s.lay.corpo_agua(c).is_empty(),"Enseada das Fibras "+str(c))
			fibras+=1
	check(fibras==339,"Fibras sem consumir chão legado")
	# Só as 53 conversões da Foz entram na reconstrução da máscara histórica.
	var mangue:=0
	var mangue_norte:=0
	for faixa in [[55,17,18],[56,7,10],[56,13,18],[57,6,18],[58,7,9],[58,13,14],[59,7,8],[60,7,8],[61,4,8],[62,3,9],[63,4,8],[64,6,7]]:
		for x in range(faixa[1],faixa[2]+1):
			var c:=Vector2i(x,faixa[0])
			var tabuas:=c.x>=16 or c==Vector2i(11,57) or c.y in [59,60]
			check(s.lay.terreno(c)==("p" if tabuas else "g") and s.lay.corpo_agua(c).is_empty() and not s.lay.bloqueada(c),"Mangue "+str(c))
			mangue+=1
			if c.y<56: mangue_norte+=1
	check(mangue==53 and mangue_norte==2,"Foz · 2 ao norte e 51 no mar sul")
	for faixa in PONTA_MM56_FAIXAS:
		var fy: int = int(faixa[0])
		for fx in range(int(faixa[1]), int(faixa[2]) + 1):
			var cel := Vector2i(fx,fy)
			terra_valida = terra_valida and s.lay.terreno(cel) in ["g","p"] and s.lay.corpo_agua(cel).is_empty()
			if fy < 56:
				retiradas_antigas += 1
			else:
				retiradas_sul += 1
	check(terra_valida and retiradas_antigas == 62 and retiradas_sul == 260,
		"MM56: 322 celulas novas fora da mascara de agua (62 norte, 260 sul)")
	var antes_trilhas := agua_antes_das_trilhas(s)
	for y in s.lay.h:
		for x in s.lay.w:
			var c := Vector2i(x,y)
			var corpo: Dictionary = s.lay.mundo.corpos.get(antes_trilhas[y][x],{})
			if y >= 56 and x >= primeiro_mar_mm46[y-56] and corpo.is_empty():
				secos_feira += 1
			if y >= 56 and x >= primeiro_mar_mm47[y-56] and corpo.is_empty():
				secos_redes += 1
			if y < 56:
				if (x == 37 and y >= 52) or (x == 24 and y >= 54):
					check(corpo.is_empty() and s.lay.terreno(c) == "p" and not s.lay.bloqueada(c), "passagem a pé em " + str(c))
					pontes += 1
					for lado in [Vector2i.LEFT, Vector2i.RIGHT]:
						var lateral: Vector2i = c + lado
						check(s.lay.terreno(lateral) == "w" and s.lay.bloqueada(lateral) and not s._pe_livre(FarmSim._centro(lateral)), "água impede saída lateral em " + str(lateral))
				elif not corpo.is_empty():
					anterior[corpo.id] = anterior.get(corpo.id,0)+1
			if not corpo.is_empty():
				contagem[corpo.id] = contagem.get(corpo.id,0)+1
	# A Casa das Mudas avança sobre 31 células do estuário, oito
	# delas na parte anterior à costa. Medição independente do gerador.
	var ilha:=0
	var norte_ilha:=0
	for faixa in [Rect2i(26,55,8,3),Rect2i(28,58,5,1),Rect2i(29,59,2,1)]:
		for y in range(faixa.position.y,faixa.end.y):
			for x in range(faixa.position.x,faixa.end.x):
				var c:=Vector2i(x,y)
				check(s.lay.terreno(c) in ["g","p"] and s.lay.corpo_agua(c).is_empty(),"Casa das Mudas "+str(c))
				ilha+=1
				if y<56: norte_ilha+=1
	check(ilha==31 and norte_ilha==8,"Pegada da ilha sem fechar o canal")
	for x in range(25,37):
		var c:=Vector2i(x,54)
		check(s.lay.corpo_agua(c).get("id")=="mar_sul" and s.lay.bloqueada(c),"Canal "+str(c))
	# Reconstituir os numeros de MM45-48 descontando apenas a conversao
	# conhecida de agua em terra. Pontes e habitats antigos sao mantidos.
	# Cabo das Flores converte mais 183 casas ao norte e 6 ao sul.
	anterior.mar_sul += norte_ilha + mangue_norte + pontes + retiradas_antigas + 183 + enseada + fibras
	check(pontes == 6 and anterior == {"lagoa_fazenda":43,"olho_agua":37,"riacho_mata":85,"mar_sul":2159},
		"hidrografia original com as seis aguas anteriores as pontes")
	var costa := contagem.duplicate()
	costa.mar_sul += ilha + mangue + secos_feira + retiradas_antigas + 183 + enseada + fibras
	check(costa == {"lagoa_fazenda":43,"olho_agua":37,"riacho_mata":85,"mar_sul":3843},
		"mascaras da hidrografia do viveiro, descontada a Ponta")
	var feira := contagem.duplicate()
	feira.mar_sul += ilha + mangue + secos_redes + retiradas_antigas + 183 + enseada + fibras
	check(feira == {"lagoa_fazenda":43,"olho_agua":37,"riacho_mata":85,"mar_sul":3612},
		"mascaras da hidrografia da feira, descontada a Ponta")
	var agua_anterior := contagem.duplicate()
	agua_anterior.mar_sul += ilha + mangue + retiradas_antigas + retiradas_sul + 189 + enseada + fibras
	check(secos_redes == 117 + retiradas_sul + 6 and secos_feira == 348 + retiradas_sul + 6
		and agua_anterior == {"lagoa_fazenda":43,"olho_agua":37,"riacho_mata":85,"mar_sul":3495},
		"ramal da Casa das Redes e mar original preservados; MM56 converte 322 celulas")
	for trecho in [Rect2i(53,62,4,1),Rect2i(50,66,6,1)]:
		for x in range(trecho.position.x,trecho.end.x):
			var apoio := Vector2i(x,trecho.position.y)
			check(s.lay.terreno(apoio)=="p" and not s.lay.bloqueada(apoio) and s._pe_livre(FarmSim._centro(apoio)), "passagem da feira em "+str(apoio))
	for x in range(58,61):
		var agua := Vector2i(x,61)
		check(s.lay.habitat(agua)=="enseada" and s.lay.bloqueada(agua), "margem do baixio em "+str(agua))
	check(s.lay.habitat(Vector2i(56,30)) == "enseada" and s.lay.habitat(Vector2i(68,1)) == "lagoa","costa oeste e nascente")
	check(s.lay.habitat(s.lay.spawn) == "" and s.lay.regiao(Vector2i(-1,0)).is_empty(),"fora da água e do mundo")
	for clima in ["chuva","neve"]:
		s.day = 85 if clima == "neve" else 2
		s.clima = clima
		s.pos = FarmSim._centro(Vector2i(77,19))
		for nome in ["clareira","lago","pedral","barril","enseada","estrada"]:
			var xy: Array = s.lay.mundo.destinos[nome]
			var fim := Vector2i(xy[0],xy[1])
			var rota := caminho(s,s.celula(),fim)
			check(not rota.is_empty() and andar(s,rota) and s.celula() == fim,"percurso "+nome+" em "+clima)
		s.pos = FarmSim._centro(Vector2i(24,29))
		for nome in ["pomar","fonte","curva","foz","rancho","travessia","viveiro","entregas","baixio","mesa_mares","banca_mares","pasto","cozinha","praca"]:
			var xy: Array = s.lay.mundo.destinos[nome]
			var fim := Vector2i(xy[0],xy[1])
			var rota := caminho(s,s.celula(),fim)
			check(not rota.is_empty() and andar(s,rota) and s.celula() == fim,"percurso "+nome+" em "+clima)
