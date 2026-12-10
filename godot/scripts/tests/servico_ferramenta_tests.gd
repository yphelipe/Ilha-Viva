extends SceneTree
## H1: servico fisico de melhoria de ferramenta no balcao do Bento: prazo, emprestimo (sem softlock), retirada, persistencia, save adulterado.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
const Catalogo = preload("res://scripts/ui/catalogo.gd")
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

func no_balcao(s: Object) -> void:
	s.loc = "oficina"
	s.pos = FarmSim._centro(Vector2i(12, 5))
	s.facing = "cima"
	s.minute = 600.0

func rodar() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	await process_frame
	var s = FarmSim.new()
	no_balcao(s)
	s.gold = 5000
	# ---- pedido: preco 15% menor, prazo, ferramenta emprestada
	var cat: Dictionary = {}
	for e in s.catalogo_oficina():
		cat[String(e.id)] = e
	check(cat.has("mel_regador") and int(cat.mel_regador.preco) == 298 and String(cat.mel_regador.get("servico", "")) == "pedido", "balcao: regador de cobre 350 -> 298 (15% menos), marcado como servico")
	check(int(cat.mel_enxada.preco) == 340, "balcao: enxada reforcada 400 -> 340")
	check(String(cat.mel_regador.rotulo).find("1 dia") >= 0, "o rotulo informa o prazo")
	var estrada: bool = false
	for e in s.catalogo():
		if String(e.id) == "mel_regador":
			estrada = int(e.preco) == 350
	check(estrada, "encomenda pela estrada segue 350 e sem prazo de oficina (fluxo antigo intacto)")
	s.water = s.capacidade_agua()
	var ouro0: int = s.gold
	var r: Dictionary = s.comprar_servico("mel_regador", "oficina")
	check(r.ok and int(r.prazo) == 1 and s.gold == ouro0 - 298, "pedido aceito: cobra 298, prazo 1 dia")
	check(s.prog.nivel_mel("regador") == 0 and s.prog.servicos.has("regador"), "o nivel real so muda na retirada")
	check(s.capacidade_agua() == 16, "enquanto no servico o regador emprestado vale o nivel base (nunca indisponivel)")
	check(not s.comprar_servico("mel_regador", "oficina").ok and s.gold == ouro0 - 298, "segundo pedido da mesma ferramenta recusado sem cobrar")
	ids_check(s)
	# ---- retirada antes do prazo falha, depois do prazo funciona
	var antes: Dictionary = s.para_dict()
	var re: Dictionary = s.comprar_servico("retirar_regador", "oficina")
	check(not re.ok and String(re.motivo) == "servico_nao_pronto" and s.para_dict() == antes, "retirar antes do prazo: recusa atomica")
	# ---- persistencia no meio do servico
	var d: Dictionary = s.para_dict()
	var j: Dictionary = JSON.parse_string(JSON.stringify(d))
	check(Progresso.validar(j.progresso) == "", "save com servico em curso valida")
	var s2 = FarmSim.new()
	check(s2.de_dict(j) == "", "save com servico em curso carrega")
	check(s2.prog.servicos.has("regador") and int(s2.prog.servicos.regador.pronto) == int(s.prog.servicos.regador.pronto) and s2.capacidade_agua() == 16, "servico, prazo e emprestimo sobrevivem ao save")
	# ---- passa o prazo: aviso e retirada
	var log0: int = s.log.size()
	s.dormir(false)
	var avisou: bool = false
	for i in range(log0, s.log.size()):
		if String(s.log[i]).begins_with("aviso:") and String(s.log[i]).find("pronta") >= 0:
			avisou = true
	check(avisou, "ao amanhecer do prazo o jogo avisa que esta pronta")
	check(s.servico_pronto("regador") and s.capacidade_agua() == 16, "pronta mas ainda nao retirada: segue emprestada")
	no_balcao(s)
	var cat2: Array = s.catalogo_oficina()
	var achou: bool = false
	for e in cat2:
		if String(e.id) == "retirar_regador":
			achou = int(e.preco) == 0
	check(achou, "balcao oferece a retirada gratuita")
	var ouro1: int = s.gold
	var rr: Dictionary = s.comprar_servico("retirar_regador", "oficina")
	check(rr.ok and s.gold == ouro1 and s.prog.nivel_mel("regador") == 1 and not s.prog.servicos.has("regador"), "retirada entrega o nivel 1 sem cobrar de novo")
	check(s.capacidade_agua() == 24, "apos a retirada vale a capacidade do regador de cobre")
	check(not s.comprar_servico("retirar_regador", "oficina").ok, "nao retira duas vezes")
	# ---- fora de horario/lugar nao opera
	s.loc = "fazenda"
	check(not s.comprar_servico("mel_enxada", "oficina").ok, "longe do balcao nada acontece")
	no_balcao(s)
	s.minute = 60.0
	check(String(s.comprar_servico("mel_enxada", "oficina").motivo) == "loja_fechada", "oficina fechada nao aceita pedido")
	no_balcao(s)
	# ---- sem moedas e atomicidade
	s.gold = 10
	var b: Dictionary = s.para_dict()
	check(String(s.comprar_servico("mel_enxada", "oficina").motivo) == "sem_moedas" and s.para_dict() == b, "sem moedas: recusa atomica")
	# ---- emprestimo com nivel real > 0: o uso cai ao nivel base ate a retirada (e nunca fica sem ferramenta)
	var s3 = FarmSim.new()
	no_balcao(s3)
	s3.gold = 9999
	s3.xp["agricultura"] = 100000
	s3.prog.melhorias["regador"] = 1
	s3.water = 24
	check(s3.capacidade_agua() == 24, "pre: regador de cobre comporta 24")
	var pedido3: Dictionary = s3.comprar_servico("mel_regador", "oficina")
	check(pedido3.ok and int(pedido3.prazo) == 2, "regador degrau 2: prazo 2 dias (%s)" % str(pedido3))
	check(s3.prog.nivel_mel("regador") == 1 and s3.capacidade_agua() == 16, "emprestimo: a ferramenta de uso volta ao nivel base (16) enquanto o de cobre esta na oficina")
	check(s3.water == 16, "agua clampada na capacidade emprestada ao iniciar o servico")
	s3.tool_idx = Defs.TOOLS.find("regador")
	check(s3.contexto().tipo != "indisponivel", "a ferramenta segue utilizavel durante o servico")
	s3.dormir(false)
	check(not s3.servico_pronto("regador") and s3.capacidade_agua() == 16, "1 dia depois (prazo 2) ainda nao esta pronta")
	s3.dormir(false)
	check(s3.servico_pronto("regador"), "2 dias depois esta pronta")
	no_balcao(s3)
	check(s3.comprar_servico("retirar_regador", "oficina").ok and s3.prog.nivel_mel("regador") == 2 and s3.capacidade_agua() == 36, "retirada: regador de aco (36)")
	var s4 = FarmSim.new()
	no_balcao(s4)
	s4.gold = 99999
	s4.xp["agricultura"] = 100000
	s4.prog.melhorias["enxada"] = 1
	check(s4.prog.reducao_enxada() == 1, "pre: enxada reforcada reduz 1")
	var p4: Dictionary = s4.comprar_servico("mel_enxada", "oficina")
	check(p4.ok and int(p4.prazo) == 2 and s4.prog.reducao_enxada() == 0, "enxada degrau 2: prazo 2 dias, emprestada sem reducao")
	# sem perícia nao se pede
	var s5 = FarmSim.new()
	no_balcao(s5)
	s5.gold = 99999
	s5.prog.melhorias["regador"] = 1
	var p5: Dictionary = s5.comprar_servico("mel_regador", "oficina")
	check(not p5.ok and String(p5.motivo) == "nivel_insuficiente" and not s5.prog.servicos.has("regador") and s5.gold == 99999, "sem pericia: recusa sem cobrar")
	# ---- UI
	await _ui()
	# ---- save adulterado / antigo
	var base: Dictionary = FarmSim.new().para_dict()
	var velho: Dictionary = JSON.parse_string(JSON.stringify(base))
	check(not velho.progresso.has("servicos") and Progresso.validar(velho.progresso) == "", "save antigo (sem servicos) segue valido")
	var ruim: Array = [
		{"vara": {"nivel": 1, "pronto": 3}},
		{"enxada": {"nivel": 3, "pronto": 3}},
		{"enxada": {"nivel": 1, "pronto": -1}},
		{"enxada": {"nivel": 1.5, "pronto": 3}},
		{"enxada": {"nivel": 1}},
		{"enxada": "x"},
	]
	for t in ruim:
		var pg: Dictionary = JSON.parse_string(JSON.stringify(base.progresso))
		pg["servicos"] = t
		check(Progresso.validar(pg) != "", "save adulterado recusado: %s" % JSON.stringify(t))
	var pg2: Dictionary = JSON.parse_string(JSON.stringify(base.progresso))
	pg2["servicos"] = {"enxada": {"nivel": 1, "pronto": 4}}
	check(Progresso.validar(pg2) == "", "servico coerente (nivel real 0 -> alvo 1) valida")
	print("SERVICO_FERRAMENTA checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("SERVICO_FERRAMENTA_OK")
	quit(1 if falhas > 0 else 0)

func avisou_ok(v: bool) -> bool:
	return v

func ids_check(s: Object) -> void:
	var ids: Array = []
	for e in s.catalogo_oficina():
		ids.append(String(e.id))
	check(not ids.has("mel_regador") and ids.has("aguarda_regador"), "durante o servico o balcao mostra o aviso de prazo no lugar do pedido")
	var gen: Array = []
	for e in s.catalogo():
		gen.append(String(e.id))
	check(not gen.has("mel_regador"), "a encomenda generica nao duplica a ferramenta que esta no servico")

func _ui() -> void:
	var s = FarmSim.new()
	no_balcao(s)
	s.gold = 5000
	s.comprar_servico("mel_enxada", "oficina")
	var cat = Catalogo.new()
	root.add_child(cat)
	cat.abrir(s, ThemeDB.fallback_font, "oficina")
	await process_frame
	cat._pag(1)                  # a enxada e a 6a obra do Bento: pagina 2
	await process_frame
	var btn: Button = cat.find_child("item_aguarda_enxada", true, false)
	check(btn != null and btn.disabled, "UI: item de prazo aparece desabilitado (informativo)")
	cat.queue_free()
