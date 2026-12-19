extends SceneTree
## Provas geométricas, separadas da compra pelos controles em recolher_m10.
const F = preload("res://scripts/sim/farm_sim.gd")
const FORA := Vector2(-9999,-9999)
const T := F.Defs.TILE
const PASSO := 0.05

func preparar(lote: String, qtd: int) -> Object:
	var s := F.new()
	s.obras.celeiro = {"estado":"pronta", "lote":lote, "pedido":1, "pronta":1}
	s.gold = 4000
	for i in qtd:
		var recibo := s.comprar("zebu")
		assert(recibo.ok)
	s.dormir(false)
	assert(s.gado.size() == qtd)
	return s.rebanho

func dia(lote: String, qtd: int) -> void:
	var r := preparar(lote,qtd)
	var minuto := float(F.Defs.DAY_START_MIN)
	var anterior := {}
	while minuto < F.Defs.DAY_END_MIN:
		r.tick(PASSO,minuto,FORA)
		for a in r.donos:
			if not a.ativo: continue
			assert(r._mov_livre(a,a.pos))
			var ultimo: Vector2 = anterior.get(a.id,a.pos)
			assert(ultimo.distance_to(a.pos) <= PASSO*14.0 + 0.001)
			anterior[a.id] = a.pos
		minuto += PASSO * F.Defs.MIN_PER_SECOND
	var usadas := []
	for a in r.donos:
		if not a.ativo: continue
		var cel := Vector2i(a.pos)/T
		assert(cel in r.pontos_abrigo and cel not in usadas)
		assert(r.local_do_animal(cel) == "Celeiro" and r.estado_rotina(a) == "Descanso")
		usadas.append(cel)
	assert(usadas.size() == qtd)
	print("M10_ABRIGO ",lote," vagas=",qtd," ",usadas)

func quinas() -> void:
	# O centro da célula está ocupado em todos os casos. Os cascos na
	# posição fracionária têm saída livre, inclusive entre duas zebus.
	var r := preparar("sul_a",1)
	var a: Dictionary = r.donos[0]
	for caso in [
		[Vector2(1096.505,358.3355), Vector2(1128,360), Vector2(1080.29,364.4338), [Vector2i(6,33)]],
		[Vector2(1224.311,349.9589), Vector2(1160,360), Vector2(1208.206,343.9328), []],
		[Vector2(1091.9,376), FORA, FORA, []],
		[Vector2(1132.1,376), FORA, FORA, []],
		[Vector2(1091.9,360), FORA, FORA, [Vector2i(69,22)]],
	]:
		for j in 2:
			r.animais[j].pos = caso[j+1] if caso[j+1] != FORA else Vector2(1208+j*32,376)
		r._ocupadas = caso[3]
		a.pos = caso[0]
		a.fase = "pasto"
		assert(r._mov_livre(a,a.pos))
		assert(not r._mov_livre(a,Vector2(Vector2i(a.pos)/T*T)+Vector2(8,8)))
		for i in 500:
			var antes: Vector2 = a.pos
			r.tick(0.25,1300.0,FORA,caso[3])
			assert(antes.distance_to(a.pos) <= 3.501)
			for k in 5:
				assert(r._mov_livre(a,antes.lerp(a.pos,k/4.0)))
			if Vector2i(a.pos)/T in r.pontos_abrigo: break
		assert(Vector2i(a.pos)/T in r.pontos_abrigo)

func _init() -> void:
	quinas()
	for lote in ["sul_a","sul_b","sul_c"]:
		for qtd in [1,2]:
			dia(lote,qtd)
	print("CORREDOR_M10_OK")
	quit()
