extends SceneTree
## Caminhada sem refazer o pomar e o diário inteiro a cada quadro.
## godot --headless --path godot -s ../tools/safra_caminhada.gd
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Mundo = preload("res://scripts/world/world_view.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const Campo = preload("res://scripts/sim/campo_ria.gd")
var erros := 0
var casos := 0

func _init() -> void:
	call_deferred("rodar")

func conferir(ok: bool, rotulo: String) -> void:
	casos += 1
	if not ok:
		push_error(rotulo)
		erros += 1

func safra(s: Object, w: Mundo, rotulo: String) -> void:
	w.atualizar(0.05)
	for i in w._flores_ids.size():
		var id: String = w._flores_ids[i]
		conferir(w._flores[i].visible == s.flor_disponivel(id), rotulo + " flor " + id)
	for p in w._pomares:
		var esperado: Texture2D = p.f1 if s.fruta_disponivel(p.id) else p.f2
		conferir(esperado != null and p.sp.texture == esperado, rotulo + " pomar " + p.id)

func rodar() -> void:
	for modo in Perfis.MODOS:
		var s := Farm.nova_carreira_configurada(Perfis.criar(modo, "classico"))
		s.day = 32
		var w := Mundo.new()
		root.add_child(w)
		w.iniciar(s)
		conferir(not w._flores_ids.is_empty() and w._pomares.size() == 12, "Mundo com flores e pomar")
		safra(s, w, "inicial")
		safra(s, w, "mesmo dia")
		s.flores_colhidas[w._flores_ids.front()] = s.day
		s.flores_colhidas[w._pomares.front().id] = s.day
		safra(s, w, "colheita")
		s.flores_colhidas[w._pomares.front().id] = s.day - s.prazo_pomar() + 1
		safra(s, w, "véspera da rebrota")
		s.prog.stats[Campo.REFUGIO + "clareira"] = 1
		s.prog.stats[Campo.REFUGIO + "pomar"] = 1
		safra(s, w, "bônus da clareira no mesmo dia")
		s.day += 4
		safra(s, w, "rebrota")
		s.day = 90
		safra(s, w, "inverno")
		w.mostrar_local("casa")
		w.mostrar_local(s.loc)
		safra(s, w, "retorno de casa")
		w.free()
		for i in range(s.prog.MISSOES.size() + 1):
			for clima in ["sol", "chuva"]:
				s.clima = clima
				var diario: Array = s.prog.ativas(s)
				conferir(s.prog.ativas(s, true) == diario.slice(0, 1), "Primeira meta %s %s %d" % [modo, clima, i])
			if i < s.prog.MISSOES.size():
				s.prog.missoes_ok.append(s.prog.MISSOES[i].id)
	print("Safra e HUD ", casos, " verificações, ", erros, " erros")
	quit(1 if erros else 0)
