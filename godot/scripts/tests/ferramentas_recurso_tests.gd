extends SceneTree
## H1: machado/picareta/foice como ferramentas de recurso (sem combate: toco de arvore caida, afloramento solto, capim que rebrota).
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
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

func ferramenta(s: Object, nome: String) -> void:
	s.tool_idx = Defs.TOOLS.find(nome)

func objeto(s: Object, prefixo: String) -> Dictionary:
	for o in s.lay.objects:
		if String(o.id).begins_with(prefixo) and o.has("recurso") and String(o.recurso.get("ferramenta", "")) != "":
			return o
	return {}

func rodar() -> void:
	root.content_scale_size = Vector2i(480, 270)
	root.size = Vector2i(480, 270)
	await process_frame
	check(Defs.TOOLS[3] == "mao" and Defs.TOOLS.size() == 7, "indices antigos preservados: a mao segue no 4o lugar; machado, picareta e foice depois")
	for t in ["machado", "picareta", "foice"]:
		check(Defs.TOOLS.has(t) and Defs.FERRAMENTAS_RECURSO.has(t) and Defs.ENERGY_COST.has(t), "ferramenta registrada: " + t)
	var s = FarmSim.new()
	# ---- consistencia do mapa: todo recurso com ferramenta e valido
	var n_ferr: Dictionary = {}
	for o in s.lay.objects:
		var r: Dictionary = o.get("recurso", {})
		if String(r.get("ferramenta", "")) != "":
			var f: String = String(r.ferramenta)
			n_ferr[f] = int(n_ferr.get(f, 0)) + 1
			check(Defs.FERRAMENTAS_RECURSO.has(f) and String(Defs.FERRAMENTAS_RECURSO[f]) == String(o.tipo) and Defs.ITENS.has(String(r.item)) and String(o.get("cond", "")) == "recurso:" + String(o.id), "recurso valido: " + String(o.id))
	check(int(n_ferr.get("machado", 0)) >= 3 and int(n_ferr.get("picareta", 0)) >= 2 and int(n_ferr.get("foice", 0)) >= 20, "o mapa tem tocos, afloramentos e capim suficientes (%s)" % str(n_ferr))
	# ---- machado no toco
	var toco: Dictionary = objeto(s, "toco_s")
	frente_de(s, toco)
	ferramenta(s, "machado")
	var ctx: Dictionary = s.contexto()
	check(ctx.tipo == "coletar_recurso" and ctx.ok and String(ctx.ferramenta) == "machado", "machado diante do toco oferece arrancar (%s)" % String(ctx.rotulo))
	check(s.bloqueada(Vector2i(int(toco.x), int(toco.y))), "o toco bloqueia antes de sair")
	var m0: int = int(s.inv.get("madeira", 0))
	var e0: int = s.energy
	var xp0: int = int(s.xp.get("coleta", 0))
	var r1: Dictionary = s.usar()
	check(r1.ok and int(s.inv.madeira) >= m0 + 3 and s.energy < e0 and int(s.xp.get("coleta", 0)) > xp0, "arrancar toco: madeira, energia e XP de coleta")
	check(not s.bloqueada(Vector2i(int(toco.x), int(toco.y))) and not s.recurso_disponivel(String(toco.id)), "toco some do mapa e da colisao")
	check(s.contexto().tipo != "coletar_recurso", "toco ja arrancado nao se repete")
	var d: Dictionary = s.para_dict()
	var s2 = FarmSim.new()
	check(s2.de_dict(JSON.parse_string(JSON.stringify(d))) == "" and not s2.recurso_disponivel(String(toco.id)), "toco arrancado persiste no save")
	# ---- a mao nao arranca; so informa
	var toco1: Dictionary = {}
	for o in s.lay.objects:
		if String(o.id).begins_with("toco_s") and s.recurso_disponivel(String(o.id)):
			toco1 = o
			break
	frente_de(s, toco1)
	ferramenta(s, "mao")
	var cm: Dictionary = s.contexto()
	var antes: Dictionary = s.para_dict()
	check(cm.tipo == "dica_ferramenta" and not cm.ok, "mao diante do toco: so informa a ferramenta certa")
	check(not s.usar().ok and s.para_dict() == antes, "mao nao arranca toco e nada muda")
	ferramenta(s, "enxada")
	check(s.contexto().tipo != "coletar_recurso", "enxada nao serve")
	ferramenta(s, "foice")
	check(s.contexto().tipo != "coletar_recurso", "foice nao serve para toco")
	# ---- picareta no afloramento (pegada de 4 celulas)
	var pg: Dictionary = objeto(s, "pedra_gr")
	frente_de(s, pg)
	ferramenta(s, "picareta")
	var cp: Dictionary = s.contexto()
	check(cp.tipo == "coletar_recurso" and String(cp.ferramenta) == "picareta", "picareta diante do afloramento oferece quebrar")
	var p0: int = int(s.inv.get("pedra", 0))
	check(s.usar().ok and int(s.inv.pedra) >= p0 + 4, "afloramento rende 4 pedras")
	var livre: bool = true
	for b in pg.bloqueia:
		if s.bloqueada(Vector2i(int(pg.x) + int(b[0]), int(pg.y) + int(b[1]))):
			livre = false
	check(livre, "toda a pegada do afloramento fica livre")
	# ---- picareta tambem alcanca as celulas laterais da pegada
	var pg2: Dictionary = {}
	for o in s.lay.objects:
		if String(o.id).begins_with("pedra_gr") and o.has("recurso") and s.recurso_disponivel(String(o.id)):
			pg2 = o
			break
	frente_de(s, pg2, 1, 0, "esq")                    # de pe ao lado, olhando a celula (x, y)... a origem
	ferramenta(s, "picareta")
	frente_de(s, pg2, 2, 0, "esq")                    # olhando a celula (x+1, y): extremidade da pegada
	check(s.contexto().tipo == "coletar_recurso", "picareta alcanca a extremidade da pegada")
	# ---- foice no capim: rebrota
	var capim: Dictionary = {}
	for o in s.lay.objects:
		if String(o.tipo) == "capim_alto" and o.has("recurso"):
			capim = o
			break
	frente_de(s, capim)
	ferramenta(s, "foice")
	var cc: Dictionary = s.contexto()
	check(cc.tipo == "coletar_recurso" and String(cc.ferramenta) == "foice", "foice diante do capim oferece ceifar")
	var rc0: int = int(s.inv.get("racao", 0))
	var e1: int = s.energy
	check(s.usar().ok and int(s.inv.racao) >= rc0 + 1 and e1 - s.energy >= 1, "capim rende racao e custa energia")
	check(not s.recurso_disponivel(String(capim.id)), "capim ceifado some")
	s.day += 5
	check(not s.recurso_disponivel(String(capim.id)), "5 dias depois ainda nao rebrotou")
	s.day += 1
	check(s.recurso_disponivel(String(capim.id)), "6 dias depois o capim rebrotou")
	# ---- sem energia: recusa atomica
	frente_de(s, capim)
	s.energy = 0
	var b2: Dictionary = s.para_dict()
	check(not s.usar().ok and s.para_dict() == b2, "sem energia: nada acontece")
	# ---- toco e afloramento do pomar nao viram recurso (sao parte do cenario e das historias)
	var tp: Dictionary = {}
	for o in s.lay.objects:
		if String(o.id) == "toco_pomar":
			tp = o
	check(not tp.has("recurso"), "toco do pomar segue como cenario/leitura")
	# ---- save antigo com ferramenta 'mao' (indice 3) segue sendo a mao
	var vd: Dictionary = JSON.parse_string(JSON.stringify(FarmSim.new().para_dict()))
	vd["ferramenta"] = 3
	var s3 = FarmSim.new()
	check(s3.de_dict(vd) == "" and s3.tool_name() == "mao", "save antigo com a mao segue valido")
	vd["ferramenta"] = 7
	check(FarmSim.new().de_dict(vd) != "", "indice de ferramenta fora da faixa recusado")
	print("FERRAMENTAS_RECURSO checks=%d falhas=%d" % [checks, falhas])
	if falhas == 0:
		print("FERRAMENTAS_RECURSO_OK")
	quit(1 if falhas > 0 else 0)
