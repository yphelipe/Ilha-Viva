extends SceneTree
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Art = preload("res://scripts/art.gd")
const Casca = preload("res://scripts/world/sala_modular.gd")

func _init():
	var s = Farm.new()
	var falhas := 0
	var destinos := {"teo":Vector2i(14,6),"mercearia":Vector2i(20,7),"oficina":Vector2i(5,12)}
	for id in destinos:
		s.loc = id
		var sd: Dictionary = s.lay.salas[id]
		var im := Casca.compor(sd, Art.tex)
		if im == null or im.get_size() != Vector2i(sd.w,sd.h)*16:
			falhas += 1
		for m in sd.moveis:
			if not Art.existe(m.sprite):
				falhas += 1
		var inicio := Vector2i(sd.spawn[0],sd.spawn[1])
		for par in [[inicio,destinos[id]],[destinos[id],inicio]]:
			var fila := [par[0]]
			var vistos := {par[0]:true}
			while fila.size()>0:
				var c: Vector2i = fila.pop_front()
				for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
					var p: Vector2i = c+d
					if vistos.has(p) or s.lay.sala_bloqueada(p,id) or s.lay.sala_saida(p,id):
						continue
					s.pos = Farm._centro(c)
					for passo in 16:
						if not s._mover_eixo(Vector2(d)):
							break
					if s.pos == Farm._centro(p):
						vistos[p] = true
						fila.append(p)
			if not vistos.has(par[1]):
				push_error("Rota interrompida em "+id)
				falhas += 1
			print(id," ",par," acesso=",vistos.has(par[1]))
	print("ALAS_VILA falhas=",falhas)
	quit(1 if falhas else 0)
