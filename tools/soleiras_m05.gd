extends SceneTree
## Contrato de movimento por toque, sem janela nem save. Cada cenário começa
## na rua, no retorno cadastrado. Só FarmSim.mover pode mudar sala e posição
## durante o trajeto. O teste de percurso cobre a ligação entre os prédios.
const F = preload("res://scripts/sim/farm_sim.gd")
const Caminho = preload("res://scripts/sim/trajeto_toque.gd")
const DT := 1.0 / 30.0
const LOTES := ["sul_a", "sul_b", "sul_c"]
var falhas := 0
var trocas := 0
var quadros := 0
var recusadas := 0
var caso := ""

func conferir(ok: bool, msg: String) -> bool:
	if not ok:
		falhas += 1
		push_error(caso + " " + msg)
	return ok

func andar(s: Object, caminho: Object, local: String, fim: Vector2i) -> bool:
	var passos := 0
	while not caminho.pontos.is_empty() and passos < 360:
		var antes: Vector2 = s.pos
		var origem: String = s.loc
		caminho.avancar(s, Vector2.ZERO, DT)
		passos += 1
		quadros += 1
		if s.loc != origem:
			trocas += 1
			if not conferir(s.loc == local and s.celula() == fim, "troca indevida para %s %s" % [s.loc, s.celula()]):
				return false
		elif not conferir(antes.distance_to(s.pos) <= 70.0 * DT + 0.001, "salto no mesmo mapa"):
			return false
		if not conferir(s._pe_livre(s.pos), "pé bloqueado em %s %s" % [s.loc, s.pos]):
			return false
	return conferir(caminho.pontos.is_empty() and s.loc == local and s.celula() == fim,
		"esperado %s %s, parou em %s %s, passos=%d" % [local, fim, s.loc, s.celula(), passos])

func cruzar(s: Object, porta: Vector2i, local: String, fim: Vector2i) -> bool:
	var caminho := Caminho.new()
	caminho.planejar(s, porta)
	if not conferir(caminho.pontos.is_empty(), "toque comum não deve cruzar " + str(porta)):
		return false
	var inicio := trocas
	caminho.soleira(s, porta)
	return andar(s, caminho, local, fim) and conferir(trocas == inicio+1, "transição não foi única")

func preparar(avatar: String, id: String, lote: String) -> Object:
	var s := F.new()
	s.avatar = avatar
	s.tool_idx = F.Defs.TOOLS.find("mao")
	s.minute = 720.0
	if id=="beneficiamento":
		s.day=6
		s.obras.reforma_cabana={"estado":"pronta","pedido":3,"pronta":6,"lote":""}
	if lote != "":
		s.obras[id] = {"estado":"pronta", "lote":lote, "pedido":1, "pronta":5}
		s.day = 5
	var portal: Dictionary = s.lay.portal_sala(id)
	if not portal.is_empty():
		s.pos = F._centro(portal.retorno)
	return s

func visitar(avatar: String, id: String, lote := "") -> void:
	caso = avatar + " " + id + " " + lote
	var s := preparar(avatar, id, lote)
	var p: Dictionary = s.lay.portal_sala(id)
	if not conferir(not p.is_empty() and s.lay.portal_continuo(id).is_empty(), "portal separado ausente"):
		return
	for i in maxi(p.portas.size(), p.saidas.size()):
		var porta: Vector2i = p.portas[i % p.portas.size()]
		var saida: Vector2i = p.saidas[i % p.saidas.size()]
		caso = "%s %s %s rua %s sala %s" % [avatar, id, lote, porta, saida]
		if not cruzar(s, porta, id, p.entrada):
			return
		if id == "teo":
			if not cruzar(s, Vector2i(1, 3), "remendos", Vector2i(7, 8)): return
			if not cruzar(s, Vector2i(7, 9), "teo", Vector2i(1, 4)): return
		if not cruzar(s, saida, "fazenda", p.retorno):
			return

## Um destino ocupado pode abrir depois. O pedido antigo deve ter
## terminado sem atravessá-lo, e só outro toque pode concluir a visita.
func recusar(s: Object, porta: Vector2i, aviso: String) -> void:
	var caminho := Caminho.new()
	var local: String = s.loc
	var eventos: int = s.log.size()
	caminho.soleira(s, porta)
	for i in 100:
		if caminho.pontos.is_empty(): break
		var pos: Vector2 = s.pos
		caminho.avancar(s, Vector2.ZERO, DT)
		quadros += 1
		if not conferir(s.loc == local and s._pe_livre(s.pos), "passagem bloqueada"):
			return
		if not conferir(pos.distance_to(s.pos) <= 70.0 * DT + 0.001, "salto na recusa"):
			return
	conferir(caminho.pontos.is_empty(), "caminho pendente após recusa")
	var mensagens := 0
	for evento in s.log.slice(eventos):
		if String(evento).contains(aviso): mensagens += 1
	if conferir(mensagens == 1, "esperado aviso único de " + aviso):
		recusadas += 1

func recusas(avatar: String) -> void:
	var s := preparar(avatar, "mercearia", "")
	var p: Dictionary = s.lay.portal_sala("mercearia")
	var caminho := Caminho.new()
	caso = avatar + " mercearia fechada"
	s.minute = 1260
	recusar(s, p.portas[0], "fechada")
	var rua: Vector2i = p.retorno + Vector2i.DOWN
	caminho.planejar(s, rua)
	andar(s, caminho, "fazenda", rua)
	caso = avatar + " Teo na entrada"
	s = preparar(avatar, "teo", "")
	p = s.lay.portal_sala("teo")
	s.vizinhos.estado.teo.casa = {"pos": F._centro(p.entrada)}
	recusar(s, p.portas[0], "morador")
	s.vizinhos.estado.teo.casa = {"pos": F._centro(Vector2i(8, 4))}
	if not cruzar(s, p.portas[0], "teo", p.entrada): return
	caso = avatar + " Bento na saída"
	var bento: Dictionary = s.vizinhos.estado.bento
	bento.presente = true
	bento.pos = F._centro(p.retorno)
	recusar(s, p.saidas[0], "na saída")
	bento.presente = false
	cruzar(s, p.saidas[0], "fazenda", p.retorno)

func _init() -> void:
	var salas: Array = F.new().lay.salas.keys()
	for id in ["casa", "aviario", "beneficiamento"]:
		if not salas.has(id): salas.append(id)
	conferir(salas.size() >= 17 and salas.has("teo") and salas.has("remendos"), "salas esperadas")
	for avatar in ["feminino", "masculino"]:
		for id in salas:
			if id == "remendos": continue # acesso interno pela casa do Teo
			if id in ["celeiro", "estufa"]:
				for lote in LOTES: visitar(avatar, id, lote)
			else:
				visitar(avatar, id)
		recusas(avatar)
	print("SOLEIRAS_M05 salas=", salas.size(), " avatares=2 trocas=", trocas,
		" quadros=", quadros, " recusas=", recusadas, " falhas=", falhas)
	if falhas == 0: print("SOLEIRAS_M05_OK")
	quit(int(falhas > 0))
