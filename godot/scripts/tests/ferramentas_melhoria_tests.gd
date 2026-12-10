extends SceneTree
## H1: melhoria de machado, picareta e foice como servico fisico do Bento (prazo, emprestimo sem softlock, retirada, efeito real, save).
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Progresso = preload("res://scripts/sim/progresso.gd")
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

## XP minimo para o nivel de coleta pedido (o efeito de energia depende do nivel; testamos nele exato).
func coleta_nivel(s: Object, n: int) -> void:
	s.xp["coleta"] = int(Defs.XP_NIVEL[n])

func usar_ferr(s: Object, nome: String) -> void:
	s.tool_idx = Defs.TOOLS.find(nome)

func rodar() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	await process_frame
	# ---- catalogo: as tres entram no servico do Bento (e so nele); o degrau 1 respeita a pericia de coleta
	for t in ["machado", "picareta", "foice"]:
		check(t in Progresso.FERRAMENTAS_SERVICO and Defs.MELHORIAS.has(t), "servico cobre " + t)
		var niv: Array = Defs.MELHORIAS[t].niveis
		check(niv.size() == 3 and int(niv[1].preco) < int(niv[2].preco) and String(niv[1].pericia) == "coleta", "%s: 2 degraus pagos, preco crescente, pericia de coleta" % t)
	var s = FarmSim.new()
	no_balcao(s)
	s.gold = 20000
	var cat: Dictionary = {}
	for e in s.catalogo_oficina():
		cat[String(e.id)] = e
	check(cat.has("mel_machado") and cat.has("mel_picareta") and cat.has("mel_foice"), "balcao do Bento lista as tres melhorias")
	check(int(cat.mel_machado.preco) == 255 and int(cat.mel_picareta.preco) == 298 and int(cat.mel_foice.preco) == 213, "preco do balcao: 15%% menos (255, 298, 213; veio %d/%d/%d)" % [int(cat.mel_machado.preco), int(cat.mel_picareta.preco), int(cat.mel_foice.preco)])
	# ---- pericia insuficiente recusa sem cobrar
	var ouro0: int = s.gold
	var b0: Dictionary = s.para_dict()
	var rneg: Dictionary = s.comprar_servico("mel_machado", "oficina")
	check(not rneg.ok and String(rneg.motivo) == "nivel_insuficiente" and s.gold == ouro0 and s.para_dict() == b0, "coleta baixa: machado afiado recusado, atomico")
	# ---- efeito de energia: cada degrau poupa energia por golpe (compara no mesmo nivel de coleta)
	coleta_nivel(s, 2)
	usar_ferr(s, "machado")
	var c0: int = s.custo_energia("coletar_recurso")
	var r: Dictionary = s.comprar_servico("mel_machado", "oficina")
	check(r.ok and int(r.prazo) == 1 and s.gold == ouro0 - 255, "machado: pedido aceito, 255, prazo 1 dia")
	check(s.prog.nivel_mel("machado") == 0 and s.custo_energia("coletar_recurso") == c0, "em servico: vale o machado emprestado (mesmo custo), nunca indisponivel")
	check(s.prog.servicos.has("machado") and not s.comprar_servico("mel_machado", "oficina").ok, "um servico por ferramenta")
	# o servico da picareta corre em paralelo e a do machado nao a trava
	coleta_nivel(s, 2)
	check(s.comprar_servico("mel_picareta", "oficina").ok and s.prog.servicos.has("picareta"), "picareta pode ser pedida enquanto o machado esta na oficina")
	# ---- persistencia e save adulterado
	var j: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	check(Progresso.validar(j.progresso) == "", "save com servicos de machado e picareta valida")
	var s2 = FarmSim.new()
	check(s2.de_dict(j) == "" and s2.prog.servicos.has("machado") and s2.prog.servicos.has("picareta"), "servicos sobrevivem ao save")
	var ruim: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	ruim.progresso.servicos["machado"].nivel = 2
	check(Progresso.validar(ruim.progresso) != "", "save com degrau pulado no servico e recusado")
	var ruim2: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	ruim2.progresso.servicos["vara"] = {"nivel": 1, "pronto": 3, "avisado": false}
	check(Progresso.validar(ruim2.progresso) != "", "servico de ferramenta fora da lista segue recusado (vara e do Teo)")
	# ---- retirada: efeito real
	s.dormir(false)
	no_balcao(s)
	check(s.servico_pronto("machado"), "prazo vencido: machado pronto")
	var rr: Dictionary = s.comprar_servico("retirar_machado", "oficina")
	check(rr.ok and s.prog.nivel_mel("machado") == 1 and not s.prog.servicos.has("machado"), "retirada entrega o machado afiado")
	coleta_nivel(s, 2)
	usar_ferr(s, "machado")
	var c1: int = s.custo_energia("coletar_recurso")
	check(c1 == c0 - 1, "machado afiado poupa 1 de energia por golpe (%d -> %d)" % [c0, c1])
	# ---- rendimento: degrau 2 (aco) rende +1 por coleta; compara com um save sem o degrau
	s.prog.melhorias["machado"] = 2
	var base = FarmSim.new()
	for sim in [s, base]:
		sim.loc = "fazenda"
		sim.energy = 100
		sim.xp["coleta"] = int(Defs.XP_NIVEL[5])
		usar_ferr(sim, "machado")
	var toco: Dictionary = {}
	for o in s.lay.objects:
		if String(o.id).begins_with("toco_s") and o.has("recurso") and String(o.recurso.get("ferramenta", "")) == "machado":
			toco = o
			break
	check(not toco.is_empty(), "ha toco para medir o rendimento")
	var madeira: Array = []
	for sim in [s, base]:
		sim.pos = FarmSim._centro(Vector2i(int(toco.x), int(toco.y) + 1))
		sim.facing = "cima"
		var m0: int = int(sim.inv.get("madeira", 0))
		var u: Dictionary = sim.usar()
		check(u.ok, "toco arrancado")
		madeira.append(int(sim.inv.get("madeira", 0)) - m0)
	check(madeira[0] == madeira[1] + 1, "machado de aco rende +1 madeira por toco (%d vs %d)" % [madeira[0], madeira[1]])
	check(s.custo_energia("coletar_recurso") == 1, "machado de aco no nivel 5 de coleta chega ao piso de 1 de energia")
	# ---- foice: o degrau 2 mantem reducao 1 e soma rendimento; o piso de energia nunca vai a zero
	s.prog.melhorias["foice"] = 2
	usar_ferr(s, "foice")
	check(s.custo_energia("coletar_recurso") >= 1, "foice no maximo nunca custa menos de 1")
	# ---- degrau final: nada mais a comprar
	var cat2: Dictionary = {}
	for e in s.catalogo_oficina():
		cat2[String(e.id)] = e
	check(not cat2.has("mel_machado") and not cat2.has("mel_foice"), "no degrau maximo a melhoria some do balcao")
	# ---- a melhoria da picareta tambem e emprestimo com nivel real > 0
	var s3 = FarmSim.new()
	no_balcao(s3)
	s3.gold = 20000
	coleta_nivel(s3, 5)
	s3.prog.melhorias["picareta"] = 1
	usar_ferr(s3, "picareta")
	var cp1: int = s3.custo_energia("coletar_recurso")
	var p3: Dictionary = s3.comprar_servico("mel_picareta", "oficina")
	check(p3.ok and int(p3.prazo) == 2, "picareta degrau 2: prazo 2 dias")
	check(s3.custo_energia("coletar_recurso") == cp1 + 1, "emprestimo: a picareta de uso volta ao base enquanto a reforcada esta na oficina (%d -> %d)" % [cp1, s3.custo_energia("coletar_recurso")])
	s3.dormir(false); s3.dormir(false)
	no_balcao(s3)
	check(s3.comprar_servico("retirar_picareta", "oficina").ok and s3.prog.nivel_mel("picareta") == 2, "retirada apos o prazo entrega o degrau 2")
	print("FERRAMENTAS_MELHORIA checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("FERRAMENTAS_MELHORIA_OK")
	quit(1 if falhas > 0 else 0)
