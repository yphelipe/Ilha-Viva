extends SceneTree
## Casos negativos sintéticos isolados. Não gravam partidas.
const F=preload("res://scripts/sim/farm_sim.gd")
const R=F.Restinga
const T=F.Tramas

func _init():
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
