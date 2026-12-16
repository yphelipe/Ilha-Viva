extends SceneTree
## Um ano de amanheceres sem forçar clima. Margens são ensaios locais
## separados para não depender do caminho ou do relógio da outra prova.
const F=preload("res://scripts/sim/farm_sim.gd")
const Brisa=preload("res://scripts/world/brisa.gd")
const Guia=preload("res://scripts/sim/guia_mundo.gd")
const ALVO=Vector2i(30,17)
const TALHAO=Vector2i(8,13)

func ano():
	var s:=F.new()
	s.pos=F._centro(TALHAO+Vector2i.UP)
	s.facing="baixo"
	s.tool_idx=F.Defs.TOOLS.find("enxada")
	assert(s.usar().ok)
	var tempos:={}
	for i in 112:
		s.minute=1260
		var previsto:=s.previsao()
		var semana:=s.previsao_semana()
		assert(previsto==semana[0].clima)
		var antes:int=s.day
		s.dormir(false)
		assert(s.clima==previsto and s.day==antes+1 and s.estacao()==semana[0].estacao)
		tempos[s.clima]=tempos.get(s.clima,0)+1
		if previsto=="chuva":
			assert(s.soil[TALHAO].molhado)
			s.tool_idx=F.Defs.TOOLS.find("regador")
			var agua:int=s.water
			assert(not s.usar().ok and s.water==agua)
		if s.dia_da_estacao()==1:
			var outro:=F.new()
			assert(outro.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))=="")
			assert(outro.clima==previsto and outro.previsao()==s.previsao())
			s=outro
	assert(tempos.size()==4 and s.estacao()==0)
	print("AMANHECERES 112 viradas=4 ",tempos)

func gelo():
	var s:=F.new()
	s.day=85
	s.minute=675
	s.clima="sol"
	s.pos=F._centro(ALVO)
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(s.contexto().tipo=="gelo" and "Nascente" in s.contexto().rotulo)
	var salvo:=s.para_dict()
	assert(s.usar().motivo=="lago_congelado" and s.para_dict()==salvo)
	s.pescas_hoje=s.prog.limite_pesca()
	assert("cota" in s.contexto().rotulo)
	s.pescas_hoje=0
	s.lagoa_estoque={"carpa":0.0,"bagre":0.0,"truta":0.0}
	assert("Enseada" in s.contexto().rotulo)
	s.tool_idx=F.Defs.TOOLS.find("regador")
	assert("fonte" in s.contexto().rotulo)
	assert(s.de_dict(JSON.parse_string(JSON.stringify(salvo)))=="")
	for local in ["nascente","enseada"]:
		var guia:=Guia.new()
		guia.definir(s,local)
		assert(guia.distancias.has(s.celula()))
		var fim:Array=s.lay.mundo.destinos[local]
		s.pos=F._centro(Vector2i(fim[0],fim[1]))
		s.facing="cima" if local=="nascente" else "baixo"
		s.tool_idx=F.Defs.TOOLS.find("mao")
		print("MARGEM ",local," ",s.celula()," ",s.contexto())
		assert(s._pe_livre(s.pos) and s.contexto().tipo=="pescar" and s.usar().ok)
		s.pescar_resolver(false)
		s.tool_idx=F.Defs.TOOLS.find("regador")
		s.water=0
		assert(s.usar().ok and s.water>0)
	var nova:=F.nova_carreira_configurada(F.Perfis.criar("historia","classico",true))
	nova.tool_idx=F.Defs.TOOLS.find("mao")
	assert(not nova.pesca_liberada() and "Teo" in nova.dica_gelo(ALVO))

func vento():
	var tempos:={}
	for tempo in Brisa.RITMO:
		var vela:=Sprite2D.new()
		var brisa:=Brisa.new()
		brisa.montar(vela,false)
		var marcas:={}
		for i in 60:
			brisa.avancar(1.0/30.0,tempo)
			var pano:Sprite2D=brisa.partes.back()
			marcas[pano.position.x]=true
			assert(pano.position==pano.position.round() and vela.position==Vector2.ZERO)
		assert(marcas.size()>1)
		tempos[tempo]=brisa.fase
		vela.free()
	assert(tempos.chuva>tempos.nublado and tempos.nublado>tempos.sol and tempos.sol>tempos.neve)
	print("BRISA ",tempos)

func _init():
	ano()
	gelo()
	vento()
	print("CLIMA_M07_OK")
	quit()
