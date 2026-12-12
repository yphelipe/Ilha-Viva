extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const D = preload("res://scripts/sim/pesca_duelo.gd")
const W = preload("res://scripts/world/world_view.gd")
var erros := 0
var contatos := []

func exigir(ok: bool, msg: String) -> void:
	if not ok:
		erros += 1
		push_error(msg)

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
	s.pintos = [0,1]
	s.pintos_alimentados = 1
	s.inv.bolinho_bagre = 1
	for id in ["lucia","bento"]:
		var r: Dictionary = s.conversar_com(id)
		var volta: Dictionary = s.conversar_com(id)
		exigir(r.pontos == 20 and volta.pontos == 0,"amizade sem farm")
		exigir(("1 porç" if id=="lucia" else "soleira") in volta.texto, "reação "+id)
	exigir(s.inv.bolinho_bagre == 1,"conversa não oferece item")
	for peixe in D.ESPECIES:
		var d := D.new()
		d.iniciar(peixe,0,0,29)
		var antes := d.peixe
		for i in 11:
			d.passo(0.05,false)
		if peixe == "bagre":
			exigir(d.alvo <= 68,"limite do fundo")
		elif peixe == "truta":
			exigir(d.peixe == antes and d.repouso > 0,"pausa")
			d.passo(0.22,false)
			exigir(d.peixe != antes,"arranque")
	var mundo := W.new()
	root.add_child(mundo)
	mundo.iniciar(s)
	mundo.contato.connect(func(a): contatos.append(a))
	for avatar in ["feminino","masculino"]:
		s.avatar = avatar
		for lado in ["cima","baixo","esq","dir"]:
			s.facing = lado
			for anim in W.CONTATO:
				for dt in [1.0/120,1.0/30,0.91]:
					contatos.clear()
					mundo.tocar_acao(anim)
					var t := 0.0
					for i in 135:
						mundo.atualizar(dt)
						t += dt
						if t < float(W.CONTATO[anim])/14.0 - 0.0001:
							exigir(contatos.is_empty(),"antecipou "+anim)
						if not mundo.acao_ativa():
							break
					exigir(contatos == [anim],"contato único "+anim)
	mundo.queue_free()
	print("MM29 erros=",erros)
	quit(1 if erros else 0)
