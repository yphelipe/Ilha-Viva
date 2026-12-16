extends "rota_mm45j.gd"
## M06. A viagem reaproveita a marcha de MM45J, com relógio e atores ativos.
## O levantamento posterior de margens usa células sintéticas independentes.
const Mangue = preload("res://scripts/world/mangue_view.gd")
const Guia = preload("res://scripts/sim/guia_mundo.gd")
const World = preload("res://scripts/world/world_view.gd")
const FOZ := [Vector2i(20, 19), Vector2i(20, 33), Vector2i(20, 52), Vector2i(17, 54),
	Vector2i(17, 57), Vector2i(14, 56), Vector2i(11, 57), Vector2i(8, 57),
	Vector2i(8, 61), Vector2i(6, 61)]

func _init() -> void:
	for alta in [false, true]:
		for avatar in ["feminino", "masculino"]:
			if not circuito(avatar, alta):
				push_error("Falha na viagem " + avatar + " alta=" + str(alta))
				quit(1)
				return
		if not bordas(alta) or not apoios(alta):
			push_error("Falha nas margens ou apoios alta=" + str(alta))
			quit(1)
			return
	print("MARGENS_M06_OK avatares=2 mares=2 voltas=4 quadros=", passos)
	quit()

func circuito(avatar: String, alta: bool) -> bool:
	var s := F.new()
	s.avatar = avatar
	s.minute = 725 if alta else 365
	var inicio := passos
	for c in [Vector2i(18, 9), Vector2i(31, 9), Vector2i(31, 10)]:
		if not caminhar(s, c): return false
	if not lancar(s, "lagoa_fazenda"): return false
	if not caminhar(s, s.lay.spawn): return false
	for c in FOZ:
		if not caminhar(s, c): return false
	if not caminhar(s, Vector2i(6, 63)) or not caminhar(s, Vector2i(6, 64)): return false
	if not lancar(s, "mar_sul"): return false
	for i in range(FOZ.size() - 1, -1, -1):
		if not caminhar(s, FOZ[i]): return false
	if not caminhar(s, s.lay.spawn): return false
	print("CIRCUITO_M06 ", avatar, " alta=", alta, " hora=", s.hora_texto(),
		" volta=", s.celula(), " passos=", passos-inicio, " lancamentos=", s.pescas_hoje)
	return s.Mares.alta(s) == alta and s.pescas_hoje == 2 and s.celula() == s.lay.spawn

func lancar(s: Object, id: String) -> bool:
	var ctx: Dictionary = s.contexto()
	if s.lay.corpo_agua(s.alvo()).get("id") != id or ctx.tipo != "pescar" or not ctx.ok:
		push_error("Alvo %s a partir de %s, %s" % [s.alvo(), s.celula(), ctx])
		return false
	var estoque: Dictionary = s._populacao(ctx.habitat).duplicate()
	var energia: int = s.energy
	if not s.usar().ok or s.energy != energia - s.custo_pesca() or s.peixe_da_linha().is_empty(): return false
	# Desfecho sintético, sem premiar captura nem baixar estoque.
	return s.pescar_resolver(false).motivo == "escapou" and s._populacao(ctx.habitat) == estoque

func bordas(alta: bool) -> bool:
	# Cada par pé/água é um caso isolado, sem consumo cumulativo da cota.
	var s := F.new()
	s.minute = 725 if alta else 365
	s.tool_idx = F.Defs.TOOLS.find("mao")
	var guia := Guia.new()
	guia.marcar(s, s.lay.spawn)
	var juncos := {}
	for obj in s.lay.objects:
		if obj.tipo in ["junco", "taboa"]:
			juncos[Vector2i(obj.x, obj.y)] = true
	var por_corpo := {}
	var pe_livre := 0
	for pe: Vector2i in guia.distancias:
		if juncos.has(pe): continue
		for direcao in F.Defs.DIRS:
			var alvo: Vector2i = pe + F.Defs.DIRS[direcao]
			if s.lay.habitat(alvo).is_empty() or juncos.has(alvo): continue
			s.pos = F._centro(pe)
			s.facing = direcao
			if not s._pe_livre(s.pos) or s.contexto().tipo != "pescar": continue
			var id: String = s.lay.corpo_agua(alvo).id
			var energia := s.energy
			if not s.lay.bloqueada(alvo) or not s.usar().ok or s.pescas_hoje != 1: return false
			if s.energy != energia - s.custo_pesca() or s.pos != F._centro(pe): return false
			s.pescas_hoje = 0
			s.energy = energia
			pe_livre += 1
			por_corpo[id] = por_corpo.get(id, 0) + 1
	print("BORDAS_M06 alta=", alta, " lancamentos=", pe_livre, " ", por_corpo)
	# Protege os quatro habitats e a abertura extra do baixio na cheia.
	return por_corpo.size() == s.lay.mundo.corpos.size() and por_corpo.get("lagoa_fazenda", 0) >= 21 \
		and por_corpo.get("mar_sul", 0) >= 844 + int(alta) and por_corpo.get("olho_agua", 0) >= 14 \
		and por_corpo.get("riacho_mata", 0) >= 48

func apoios(alta: bool) -> bool:
	var s := F.new()
	s.minute = 725 if alta else 365
	var w := World.new()
	w.terreno = Node2D.new()
	w.mundo = Node2D.new()
	w.add_child(w.terreno)
	w.add_child(w.mundo)
	var mangue := Mangue.new()
	mangue.montar(w)
	mangue.atualizar(s, DT)
	# Cada travessia precisa de contato opaco nas duas pontas. As duas
	# faixas sobrepostas de um trecho vertical formam o mesmo tabuleiro.
	var ancoras := 0
	var pontas := {}
	for estaca in mangue.estacas:
		var sombra: Node2D = estaca.get_child(0)
		if estaca.region_rect.size.y != (19 if alta else 22): continue
		if sombra.position.y != estaca.region_rect.size.y - 1: continue
		var toca := false
		for sp in w.terreno.get_children():
			if not sp is Sprite2D or not sp.texture.resource_path.ends_with("mangue_passarela.png"): continue
			var lado := contato(estaca, sp)
			if lado == 0: continue
			var trecho: float = sp.position.x if is_zero_approx(sp.rotation) else sp.position.y
			pontas[trecho] = pontas.get(trecho, 0) | lado
			toca = true
		if toca: ancoras += 1
	var ok := ancoras == mangue.estacas.size() and ancoras == 9 and pontas.size() == 4
	for lado in pontas.values():
		if lado != 3: ok = false
	print("APOIOS_M06 alta=", alta, " ancoras=", ancoras, " pontas=", pontas)
	w.free()
	return ok

func contato(estaca: Sprite2D, tablado: Sprite2D) -> int:
	var a: Rect2 = estaca.transform * estaca.get_rect()
	var b: Rect2 = tablado.transform * tablado.get_rect()
	if not a.intersects(b): return 0
	var local := tablado.transform.affine_inverse() * estaca.transform
	var ponta := tablado.texture.get_width() * 0.25
	var apoio := estaca.texture.get_image()
	var madeira := tablado.texture.get_image()
	var lado := 0
	for y in int(estaca.region_rect.size.y):
		for x in int(estaca.region_rect.size.x):
			if apoio.get_pixel(x, y).a < 0.5: continue
			var p := Vector2i((local * Vector2(x + 0.5, y + 0.5) - tablado.offset).floor())
			if not Rect2i(Vector2i.ZERO, madeira.get_size()).has_point(p): continue
			if madeira.get_pixelv(p).a < 0.5: continue
			if p.x < ponta: lado |= 1
			if p.x >= 3 * ponta: lado |= 2
	return lado
