extends SceneTree
## Casos negativos sintéticos isolados. Não gravam partidas.
const F=preload("res://scripts/sim/farm_sim.gd")
const R=F.Restinga
const T=F.Tramas

func _init():
	limites_oficio()
	limites_tinta()
	var s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	var d:Dictionary=s.para_dict()
	assert(F.validar(d)=="")
	for stats in [{T.CESTO:1},{T.FIBRA:1},{T.MOLHADA:1},{T.PETALAS:2},
		{T.PETALAS:1,T.TINTA:1,T.FIBRA:1,T.MOLHADA:1,T.VARAL:1,T.CESTO:1},
		{T.PETALAS:1,T.TINTA:1,T.FIBRA:1,T.CESTO:1,T.CAIS:1,T.HORTA:1},
		{R.PODA:1},{R.BROTO:1,R.COBERTURA:1,R.PLANTIO:1,R.PODA:1}]:
		var invalido:=d.duplicate(true)
		invalido.progresso.stats.merge(stats)
		assert(F.validar(invalido)!="",str(stats))
	s.loc="fazenda"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.facing="cima"
	s.pos=F._centro(T.VILA+Vector2i.DOWN)
	s.prog.stats[T.PETALAS]=1
	s.inv.semente_milho=s.EstoqueTx.MAX_PILHA
	assert(not s.usar().ok and T.fase(s)=="tingir")
	s.pos=F._centro(R.LEITO+Vector2i.DOWN)
	s.day=2
	s.prog.stats.merge({R.BROTO:1,R.COBERTURA:1,R.PLANTIO:1})
	s.composto.residuos=s.Compostagem.CAP
	assert(s.contexto().acao=="cheio")
	s.usar()
	assert(not s.prog.stats.has(R.PODA) and s.composto.residuos==s.Compostagem.CAP)
	print("LIMITES_TRAMAS_OK")
	quit()

func limites_oficio():
	const O=F.Oficio
	var s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.day=5
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.facing="cima"
	s.prog.stats.merge({T.PETALAS:1,T.TINTA:1,T.FIBRA:1,T.CESTO:1,T.CAIS:1,F.Florada.COLHEITA:3})
	s.loc="mercearia"
	s.pos=F._centro(O.BALCAO+Vector2i.DOWN)
	s.minute=1200
	assert(s.contexto().tipo!="oficio_flores")
	s.minute=480
	assert(s.contexto().acao=="banho")
	assert(s.usar().motivo=="sem_flor" and not s.prog.stats.has(O.BANHO))
	s.loc="fazenda"
	s.pos=F._centro(Vector2i(12,9))
	s.prog.stats.merge({O.BANHO:3,O.FIO:4,O.TELA:4,O.USO:2,O.LOTE:4})
	assert(O.validar(s.prog.stats,5))
	for impossivel in [{O.USO:3},{O.LOTE:6},{O.RETIRADA:5},{O.FIO:3},{O.TELA:3}]:
		var copia:Dictionary=s.para_dict()
		copia.progresso.stats.merge(impossivel,true)
		assert(F.validar(copia)=="sequência da peneira inválida")
	var ctx:Dictionary=s.contexto()
	s.inv.racao=s.EstoqueTx.MAX_PILHA-1
	assert(s.usar().motivo=="limite_quantidade")
	assert(s.inv.racao==s.EstoqueTx.MAX_PILHA-1 and s.contexto()==ctx)
	s.inv.racao-=1
	assert(s.usar().ok and s.inv.racao==s.EstoqueTx.MAX_PILHA)
	assert(not O.usar(s,ctx).ok)
	s.day=8
	assert(s.contexto().acao=="repor" and s.usar().motivo=="sem_flor")
	assert(not s.prog.stats.has(O.LOTE))
	print("LIMITES_OFICIO_OK")

func limites_tinta():
	const D=F.Tinturaria
	var s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.loc="tinturaria"
	s.pos=F._centro(Vector2i(12,8))
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.prog.stats.merge({D.INICIO:1,D.PASSO:5})
	assert(not D.validar(s.prog.stats,1))
	s.day=2
	s.minute=720
	s.inv.semente_nabo=s.EstoqueTx.MAX_PILHA-1
	assert(not s.usar().ok and D.fase(s)==5 and s.inv.semente_nabo==s.EstoqueTx.MAX_PILHA-1)
	s.minute=1320
	assert(not s.usar().ok and D.fase(s)==5)
	assert(not D.validar({D.INICIO:2,D.PASSO:1,D.ENTREGA:2},2))
	# Um slot no varal nunca deve voltar com Kanto sobre os pés.
	s.minute=720
	s.inv.semente_nabo=12
	for x in range(14,18):
		s.pos=F._centro(Vector2i(x,6))
		var copia:=F.new()
		assert(copia.de_dict(s.para_dict())=="")
		assert(copia.pos==s.pos and copia.loc=="tinturaria" and D.fase(copia)==5)
		for i in 240:
			var antes:Vector2=copia.kanto.pos
			copia.tick_mundo(0.05)
			assert(copia._pe_livre(copia.pos) and not copia._pe_livre(copia.kanto.pos))
			assert(antes.distance_to(copia.kanto.pos)<=1.001)
		s.pos=F._centro(Vector2i(x,5))
		assert(s.contexto().tipo=="bilhete_kanto" and s.usar().ok and D.fase(s)==5)
	for c in [Vector2i(2,7),Vector2i(5,5),Vector2i(10,7),Vector2i(12,7),Vector2i(13,7),Vector2i(15,4)]:
		assert(not s._pe_livre(F._centro(c)))
	for x in range(1,18):
		assert(s._pe_livre(F._centro(Vector2i(x,8))))
	print("SECAGEM_OK 4 retomadas 960 passos")
