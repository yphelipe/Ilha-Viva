extends SceneTree
## O mesmo slot para todos os APKs. Sem editar JSON, dia ou posição.
const F=preload("res://scripts/sim/farm_sim.gd")
const T=preload("res://scripts/sim/trajeto_toque.gd")
func _init():
	var s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar="feminino"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.guia.definir(s,"mirante")
	var t=T.new()
	for i in 5000:
		if s.celula()==Vector2i(110,56) and t.pontos.is_empty(): break
		if t.pontos.is_empty():
			var c:Vector2i=s.celula()
			for d in s.guia.RUMOS:
				if s.guia.distancias.get(c+d,-1)==s.guia.distancias[c]-1:
					t.planejar(s,c+d)
					break
		t.avancar(s,Vector2.ZERO,0.1)
		s.avancar_minutos(0.1*s.minutos_por_segundo())
		s.tick_mundo(0.1)
	assert(s.celula()==Vector2i(110,56) and s.day==1)
	assert(s.salvar(OS.get_environment("MIRANTE_SLOT")))
	print("MIRANTE_OK ",s.pos," ",s.hora_texto())
	quit()
