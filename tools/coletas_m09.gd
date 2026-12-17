extends SceneTree
## Valida a visibilidade do cenário contra a simulação, inclusive ao reentrar.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const C = preload("res://scripts/sim/circuitos.gd")
const W = preload("res://scripts/world/world_view.gd")
var casos := 0

func _init() -> void:
	call_deferred("rodar")

func conferir(w, s) -> void:
	w._atualiza_condicionais()
	for e in w._coletas_nodes + w._cond_nodes:
		assert(e[1].visible == s.lay.ativo(e[0]), str(e[0]))
		casos += 1
	for al in w._aloes:
		assert(al.sp.texture == (al.f1 if s.lay.ativo(al.id) else al.f2))
		casos += 1

func rodar() -> void:
	for perfil in ["vida_livre", "historia"]:
		var s = F.nova_carreira_configurada(P.criar(perfil, "classico"))
		var w = W.new()
		root.add_child(w)
		w.iniciar(s)
		conferir(w, s)
		for id in C.ROTAS[0]:
			s.prog.stats[C.CHAVE + id] = s.day
		conferir(w, s)
		for e in w._coletas_nodes:
			s.recursos_colhidos[e[0]] = s.day
		for a in w._aloes:
			s.recursos_colhidos[a.id] = s.day
		conferir(w, s)
		w.mostrar_local("casa")
		w.mostrar_local("fazenda")
		conferir(w, s)
		s.day += 5
		conferir(w, s)
		# Mesmo conjunto de chaves, datas diferentes.
		for k in s.recursos_colhidos:
			s.recursos_colhidos[k] = s.day
		conferir(w, s)
		s.recursos_colhidos.clear()
		conferir(w, s)
		w.free()
	assert(casos > 0)
	print("COLETAS_OK ", casos)
	quit()
