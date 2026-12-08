extends SceneTree
## Regressões de manejo: geometria do terreiro, contagem na cena,
## entrega de animais, chuva contínua, maturidade e saves antigos.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Bando = preload("res://scripts/sim/chicken_flock.gd")
const WorldView = preload("res://scripts/world/world_view.gd")
var checks: int = 0
var falhas: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	call_deferred("rodar")

func conta_visiveis(world: Node2D) -> int:
	var n: int = 0
	for g in world._galinhas:
		if g.no.visible:
			n += 1
	return n

func rodar() -> void:
	var s = FarmSim.new()
	var bando = Bando.new(s.lay)
	check(bando.cells.size() >= Defs.VAGAS_GALINHEIRO_MAX, "terreiro comporta oito aves")
	check(bando.sync(8) and bando.birds.size() == 8, "oito aves com posições distintas")
	var iniciais: Array[Vector2] = []
	for ave in bando.birds:
		iniciais.append(ave.pos)
	var sem_colisao: bool = true
	var separados: bool = true
	var deslocamento: float = 0.0
	for i in range(1600):
		var anteriores: Array[Vector2] = []
		for ave in bando.birds:
			anteriores.append(ave.pos)
		# Inclui frame muito longo e clima de chuva.
		bando.tick(2.0 if i % 113 == 0 else 0.07, 600.0, "chuva" if i > 800 else "sol")
		for j in range(bando.birds.size()):
			var p: Vector2 = bando.birds[j].pos
			sem_colisao = sem_colisao and bando.pe_livre(p)
			separados = separados and bando.separado(p, j)
			deslocamento += p.distance_to(anteriores[j])
	check(sem_colisao, "1600 passos sem água, caminho ou sólido sob as aves")
	check(separados, "1600 passos sem sobreposição dos pés")
	check(deslocamento > 100.0, "deslocamento real do bando")
	var algum_descansando: bool = false
	for i in range(1000):
		bando.tick(0.1, 1200.0, "sol")
		for ave in bando.birds:
			sem_colisao = sem_colisao and bando.pe_livre(ave.pos)
			separados = separados and bando.separado(ave.pos, int(ave.id))
			if ave.estado == "descansando":
				algum_descansando = true
	check(algum_descansando and sem_colisao and separados, "rotina noturna sem atravessar sólidos")
	check(bando.sync(2) and bando.birds.size() == 2, "redução do bando")
	check(not bando.sync(9) and bando.birds.size() == 2, "limite de capacidade recusado")
	# Integração com a cena: compra e entrega reais, não apenas variável visual.
	var world = WorldView.new()
	root.add_child(world)
	world.iniciar(s)
	check(conta_visiveis(world) == 2, "duas galinhas iniciais renderizadas")
	s.gold = 600
	check(s.comprar("galinha").ok and s.comprar("galinha").ok, "compra duas galinhas")
	world._atualiza_galinhas(0.0)
	check(conta_visiveis(world) == 2, "entrega pendente não aparece antecipadamente")
	s.dormir(false)
	world._atualiza_galinhas(0.0)
	check(s.galinhas == 4 and conta_visiveis(world) == 4, "entrega renderiza quatro galinhas")
	world.sim = FarmSim.new()
	world._atualiza_galinhas(0.0)
	check(conta_visiveis(world) == 2, "nova partida não herda aves visíveis")
	world.queue_free()
	await process_frame
	# Solo recém-lavrado sob chuva e cultura madura.
	var c = FarmSim.new()
	c.pos = FarmSim._centro(Vector2i(8,12))
	c.facing = "baixo"
	c.clima = "chuva"
	c.clima_forcado = "chuva"
	var plot := Vector2i(8,13)
	check(c.usar().ok and c.soil[plot].molhado, "chuva molha também o solo recém-lavrado")
	c.tool_idx = 2
	check(c.usar().ok, "plantio no solo úmido")
	c.dormir(false)
	check(c.soil[plot].idade == 1, "cresce sem rega manual sob chuva")
	c.soil[plot].idade = Defs.CROPS.nabo.dias
	c.soil[plot].molhado = true
	c.dormir(false)
	check(c.soil[plot].idade == Defs.CROPS.nabo.dias, "idade não cresce depois de madura")
	var d: Dictionary = c.para_dict()
	d.solo[0][5] = 104.0
	var l = FarmSim.new()
	check(l.de_dict(d) == "" and l.soil[plot].idade == Defs.CROPS.nabo.dias, "save antigo acima de 99 recuperado sem perder colheita")
	var original: Dictionary = l.para_dict()
	d.solo[0][5] = -1
	check(l.de_dict(d) != "" and l.para_dict() == original, "idade negativa recusada sem mutação")
	d.solo[0][5] = 2.5
	check(l.de_dict(d) != "" and l.para_dict() == original, "idade fracionária recusada sem mutação")
	print("MANEJO_TESTES checks=", checks, " falhas=", falhas, " distancia=", deslocamento)
	if falhas == 0:
		print("MANEJO_TESTES_OK")
	quit(0 if falhas == 0 else 1)
