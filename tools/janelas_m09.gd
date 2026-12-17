extends SceneTree
## M09-B. Calendário e custos em FarmSim. As datas, posição, capital inicial
## e a obra pronta são cenários de teste. O ciclo usa os comandos do jogo.
const F = preload("res://scripts/sim/farm_sim.gd")
const D = F.Defs
const O = F.ObrasProp
const C := Vector2i(10,12)
var s: F
var caminho := "user://janelas_m09_%d.json" % OS.get_process_id()
var recargas := 0
var colhidas := 0
var perdidas := 0
var chuvas := 0
var regas := 0
var vasos := 0
var lotes := 0
var retornos := 0

func _init():
	call_deferred("rodar")

func iniciar(avatar: String, dia: int):
	var modo := "historia" if avatar == "feminino" else "vida_livre"
	s = F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.avatar = avatar
	s.day = dia
	s.clima = F.clima_do_dia(dia)
	s.gold = 500

func situar(lugar: String, pe: Vector2i):
	s.loc = lugar
	s.pos = F._centro(pe)
	s.facing = "cima"
	s.minute = 620.0

func recursos() -> Array:
	var dados := s.para_dict()
	return [s.day,s.gold,s.energy,s.water,dados.inv,dados.solo,dados.manejo_solo,
		s.estufa.duplicate(true),s.loc,s.celula(),s.avatar,s.carreira,s.clima]

func reabrir():
	var anterior := recursos()
	assert(s.salvar(caminho))
	s = F.new()
	var erro := s.carregar(caminho)
	assert(erro.is_empty(), erro)
	assert(recursos() == anterior, str([anterior, recursos()]))
	recargas += 1

func sem_efeito(ferramenta: String):
	s.tool_idx = D.TOOLS.find(ferramenta)
	var anterior := recursos()
	var r := s.usar()
	assert(not r.ok and anterior == recursos(),str([ferramenta,s.day,r]))

func comprar(id: String):
	situar("mercearia",Vector2i(6,8))
	var oposta := "milho" if id == "abobora" else "abobora"
	var anterior := recursos()
	assert(s.previsao_plantio(oposta).estado == "fora_epoca")
	assert(s.comprar_servico("semente_" + oposta,"mercearia").motivo == "fora_de_epoca")
	assert(anterior == recursos())
	var ouro := s.gold
	var qtd := int(s.inv.get("semente_" + id,0))
	assert(s.comprar_servico("semente_" + id,"mercearia").ok)
	assert(ouro - s.gold == (140 if id == "milho" else 275))
	assert(int(s.inv["semente_" + id]) - qtd == 5)

func campo(avatar: String, id: String, inicio: int, fim: int, estado: String):
	iniciar(avatar,inicio)
	comprar(id)
	situar("fazenda",C + Vector2i.DOWN)
	var noites := fim - inicio
	var anterior := recursos()
	var p := s.previsao_plantio(id)
	assert(p.estado == estado and p.noites == noites and p.colheita_dia == fim)
	assert(p.sementes == 5 and anterior == recursos())
	var energia := s.energy
	s.tool_idx = D.TOOLS.find("enxada")
	assert(s.usar().ok and s.energy == energia - 4 and s.soil[C].lavrado)
	sem_efeito("enxada")
	s.semente_sel = id
	s.tool_idx = D.TOOLS.find("sementes")
	assert(s.usar().ok and s.energy == energia - 5)
	assert(s.soil[C].cultura == id and s.inv["semente_" + id] == 4)
	sem_efeito("sementes")
	reabrir()
	var etapas := {}
	for i in noites:
		assert(s.day == inicio + i and s.soil[C].idade == i)
		etapas[D.estagio_visual(s.soil[C].idade,noites)] = true
		sem_efeito("mao")
		assert(s.soil[C].molhado == (s.clima == "chuva"))
		if s.clima == "chuva":
			chuvas += 1
		else:
			energia = s.energy
			var agua := s.water
			s.tool_idx = D.TOOLS.find("regador")
			assert(s.usar().ok and s.energy == energia - 2 and s.water == agua - 1)
			regas += 1
		assert(s.soil[C].molhado and s.resumo_lavoura().regar == 0)
		sem_efeito("regador")
		reabrir()
		s.dormir(false)
	assert(s.day == fim and s.inv["semente_" + id] == 4)
	if estado == "risco_estacao":
		assert(s.perdas_estacao == 1 and s.soil[C].cultura == "" and s.soil[C].idade == 0)
		reabrir()
		sem_efeito("mao")
		assert(not s.inv.get(id,0) and s.resumo_lavoura().plantadas == 0)
		perdidas += 1
	else:
		assert(s.perdas_estacao == 0 and s.soil[C].cultura == id and s.soil[C].idade == noites)
		etapas[D.estagio_visual(s.soil[C].idade,noites)] = true
		assert(etapas.size() == 4 and s.resumo_lavoura().maduras == 1)
		s.tool_idx = D.TOOLS.find("mao")
		assert(s.contexto().tipo == "colher")
		reabrir()
		assert(s.usar().ok and s.inv[id] == 1 and s.soil[C].cultura == "")
		reabrir()
		sem_efeito("mao")
		assert(s.inv[id] == 1)
		colhidas += 1
	print("CAMPO_M09 ",[avatar,id,inicio,fim,estado])

func estufa(avatar: String):
	iniciar(avatar,50)
	comprar("milho")
	# Duas compras nas respectivas estações. Guardar até o inverno.
	while s.day < 76: s.dormir(false)
	comprar("abobora")
	while s.day < 85: s.dormir(false)
	situar("fazenda",C + Vector2i.DOWN)
	assert(s.estacao() == 3 and s.previsao_plantio("abobora").estado == "fora_epoca")
	sem_efeito("enxada")
	assert(O.est_plantar(s,"abobora").motivo == "estufa_fechada")
	s.obras.estufa = {"estado":"pronta","lote":"sul_b","pedido":1,"pronta":6}
	situar("fazenda",Vector2i(16,33))
	reabrir()
	assert(O.est_plantar(s,"milho").motivo == "longe_da_estufa")
	for i in 180:
		s.mover(Vector2.UP,0.02)
		if s.loc == "estufa": break
	assert(s.loc == "estufa" and s.celula() == Vector2i(6,8))
	for i in 180:
		s.mover(Vector2.LEFT,0.02)
		if s.pos.x <= F._centro(Vector2i(3,8)).x: break
	s.mover(Vector2.UP,0.02)
	s.tool_idx = D.TOOLS.find("mao")
	assert(s.contexto().tipo == "estufa")
	var custos := [s.energy,s.water,s.gold]
	for id in ["milho","abobora"]:
		assert(O.est_plantar(s,id).ok and s.inv["semente_" + id] == 4)
		assert(custos == [s.energy,s.water,s.gold])
	assert(s.estufa == [{"c":"milho","pronto":91},{"c":"abobora","pronto":93}])
	reabrir()
	for i in 8:
		assert(O.est_colher(s).motivo == "nada_pronto")
		s.dormir(false)
		if s.day == 91 or s.day == 93:
			reabrir()
			var id := "milho" if s.day == 91 else "abobora"
			assert(s.contexto().tipo == "estufa_colher" and O.est_prontos(s) == 1)
			assert(s.usar().ok and s.inv[id] == 1)
			reabrir()
			assert(O.est_colher(s).motivo == "nada_pronto")
			vasos += 1
	assert(s.estufa.is_empty() and s.inv.milho == 1 and s.inv.abobora == 1 and s.gold == 85)
	for i in 180:
		s.mover(Vector2.RIGHT,0.02)
		if s.pos.x >= F._centro(Vector2i(6,8)).x: break
	for i in 180:
		s.mover(Vector2.DOWN,0.02)
		if s.loc == "fazenda": break
	assert(s.loc == "fazenda" and s.celula() == Vector2i(16,33), str([s.loc,s.celula(),s.pos]))
	retornos += 1

## Quatro extremos e dois contatos só pela diagonal, no lote inicial e nos
## dois tamanhos da roça do leste. Um canto seco não cresce por estar perto.
func cantos(avatar: String, nivel: int):
	iniciar(avatar,1)
	s.prog.melhorias.roca = nivel
	s.lay.aplicar_expansoes(nivel)
	var a := [Rect2i(6,12,10,6),Rect2i(22,15,5,2),Rect2i(22,13,5,4)][nivel] as Rect2i
	var origem := a.position
	var fim := a.end - Vector2i.ONE
	var v := origem + Vector2i(1, (a.size.y - 2) / 2)
	var alvos := [origem, Vector2i(fim.x,origem.y), Vector2i(origem.x,fim.y), fim,
		v, v + Vector2i(1,1), v + Vector2i(2,0)]
	var terreno: Array = s.lay.rows.duplicate()
	var agua := s.water
	var energia := s.energy
	var sementes := int(s.inv.semente_nabo)
	for c: Vector2i in alvos:
		var acima := c.y == fim.y
		situar("fazenda",c + (Vector2i.UP if acima else Vector2i.DOWN))
		s.facing = "baixo" if acima else "cima"
		var vizinhos := s.soil.duplicate(true)
		assert(a.has_point(c) and s.alvo() == c and s.lay.terreno(c) == "f")
		for nome in ["enxada","sementes","regador"]:
			if c == origem and nome == "regador": continue
			s.tool_idx = D.TOOLS.find(nome)
			assert(s.usar().ok, str([c,nome,s.contexto()]))
		var depois := s.soil.duplicate(true)
		assert(depois.erase(c) and depois == vizinhos and s.lay.rows == terreno)
		assert(s.soil[c].molhado == (c != origem) and s.soil[c].cultura == "nabo")
	assert(s.water == agua - 6 and s.energy == energia - 47 and s.inv.semente_nabo == sementes - 7)
	assert(s.resumo_lavoura().regar == 1 and s.soil.size() == 7)
	reabrir()
	assert(s.prog.nivel_mel("roca") == nivel and s.lay.rows == terreno)
	s.dormir(false)
	for c: Vector2i in alvos:
		assert(s.soil[c].idade == (0 if c == origem else 1))
	lotes += 1

func rodar():
	assert(not FileAccess.file_exists(caminho))
	for avatar in ["feminino","masculino"]:
		campo(avatar,"milho",26,32,"seguro")
		campo(avatar,"milho",50,56,"seguro")
		campo(avatar,"milho",51,57,"risco_estacao")
		campo(avatar,"abobora",76,84,"seguro")
		campo(avatar,"abobora",77,85,"risco_estacao")
		estufa(avatar)
		for nivel in 3: cantos(avatar,nivel)
	assert(colhidas == 6 and perdidas == 4 and vasos == 4 and retornos == 2)
	assert(recargas == 112 and lotes == 6)
	assert(chuvas > 0 and regas > 0 and chuvas + regas == 68)
	print("JANELAS_M09_OK colhidas=%d perdidas=%d estufa=%d chuvas=%d regas=%d recargas=%d lotes=%d" %
		[colhidas,perdidas,vasos,chuvas,regas,recargas,lotes])
	quit()
