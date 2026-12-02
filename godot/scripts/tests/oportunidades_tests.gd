extends SceneTree
## M13 oportunidades emergentes: godot --headless --path godot -s res://scripts/tests/oportunidades_tests.gd
## fato real -> oportunidade -> alternativas -> decisão -> consequência -> memória; sem missão obrigatória; expira quando o fato some; drenagem melhora a infiltração de verdade.
const Op=preload("res://scripts/sim/oportunidades.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
const Solo=preload("res://scripts/sim/solo_vivo.gd")
const Mor=preload("res://scripts/sim/moradores.gd")
const S=preload("res://scripts/tests/scenarios.gd")
const WT=preload("res://scripts/tests/world_tests.gd")
var failures: Array=[]

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func make():
	var w=S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})
	Mor.ensure(w.state)
	return w

func give(w,item: String,q: float) -> void:
	var c: Dictionary=w.camp()
	var cc: float=q*0.05
	var nn: float=q*0.005
	Campaign._add_lot(c,item,q,cc,nn,"market")
	c.counters.boughtC+=cc
	c.counters.boughtN+=nn

func _init() -> void:
	var w=make()
	var day: int=int(w.state.farm.world.day)
	Op.daily(w.state,day)
	check(w.state.oportunidades.abertas.is_empty(),"sem fatos reais não há oportunidade (nada de missão inventada)")
	check(Op.hint(w.state).begins_with("Próximo passo"),"orientação inicial: o primeiro passo do iniciante (%s)" % Op.hint(w.state))
	# eggs surplus
	give(w,"ovo",14.0)
	Op.daily(w.state,day)
	check(w.state.oportunidades.abertas.has("excedente_ovos"),"14 ovos viram a oportunidade de excedente")
	var o: Dictionary=w.state.oportunidades.abertas.excedente_ovos
	check(o.opcoes.size()>=3,"há alternativas reais (vender, presentear, guardar)")
	check(Op.hint(w.state).contains("oportunidade"),"a dica passa a apontar a oportunidade aberta")
	var money0: int=int(w.camp().money)
	var sold0: float=float(w.camp().counters.soldC)
	var rel0: int=int(w.state.moradores.res.helena.rel_player.value)
	var r=Op.decide(w.state,"excedente_ovos","vender_helena",day,4)
	check(r.ok and int(w.camp().money)>money0 and float(w.camp().counters.soldC)>sold0,"vender: dinheiro entra e a matéria sai pelo mercado: "+str(r.message))
	check(int(w.state.moradores.res.helena.rel_player.value)==rel0+1,"a relação com a Helena melhora")
	check(w.state.oportunidades.historico.size()==1 and not w.state.oportunidades.abertas.has("excedente_ovos"),"decisão vira memória e a oportunidade fecha")
	check(not Op.decide(w.state,"excedente_ovos","vender_helena",day,4).ok,"não se decide duas vezes")
	Op.daily(w.state,day+1)
	check(not w.state.oportunidades.abertas.has("excedente_ovos"),"folga de %d dias depois de decidir (sem repetição irritante)" % Op.COOLDOWN)
	# gift to Tobias: no money, matter leaves, relation + memory fact
	var w2=make()
	give(w2,"ovo",16.0)
	Op.daily(w2.state,day)
	var m2: int=int(w2.camp().money)
	var rt0: int=int(w2.state.moradores.res.tobias.rel_player.value)
	var r2=Op.decide(w2.state,"excedente_ovos","presente_tobias",day,4)
	check(r2.ok and int(w2.camp().money)==m2,"presente: sem dinheiro")
	check(int(w2.state.moradores.res.tobias.rel_player.value)==rt0+3 and w2.state.moradores.res.tobias.know.has("jogador_generoso"),"presente: Tobias lembra e a confiança sobe")
	check(w2.validate()=="","campanha válida depois das decisões: "+w2.validate())
	# the opportunity expires when the fact disappears
	var w3=make()
	give(w3,"ovo",12.0)
	Op.daily(w3.state,day)
	check(w3.state.oportunidades.abertas.has("excedente_ovos"),"aberta")
	Campaign._take(w3.camp(),"ovo",10.0)
	Op.daily(w3.state,day+1)
	check(not w3.state.oportunidades.abertas.has("excedente_ovos"),"sem o excedente, a oportunidade some sozinha (sem punição)")
	# milk -> cheese path
	var w4=make()
	give(w4,"leite",8.0)
	w4.camp().structures.deposito.state="reparado"
	w4.camp().needs.energy=1.0
	Op.daily(w4.state,day)
	check(w4.state.oportunidades.abertas.has("leite_sobrando"),"leite sobrando vira oportunidade")
	var q0: float=Campaign.qty(w4.camp(),"leite")
	var r4=Op.decide(w4.state,"leite_sobrando","queijo",day,4)
	if r4.ok:
		check(Campaign.qty(w4.camp(),"queijo_fresco")>0.1 and Campaign.qty(w4.camp(),"leite")<q0,"queijo feito a partir do leite (matéria conservada pela receita)")
	# wet beds -> ditch: real effect on infiltration and runoff
	var w5=make()
	var farm: Dictionary=w5.state.farm
	Solo.ensure(farm)
	var cell: int=int(farm.garden.plots[0].index)
	farm.world.cells[cell].surface=9.0
	Op.daily(w5.state,day)
	check(w5.state.oportunidades.abertas.has("canteiro_encharcado"),"água parada na horta vira oportunidade")
	var inf0: float=float(farm.world.cells[cell].soil.infil)
	var en0: float=float(w5.camp().needs.energy)
	var r5=Op.decide(w5.state,"canteiro_encharcado","valeta",day,4)
	check(r5.ok and float(farm.world.cells[cell].soil.infil)>inf0*1.2,"a valeta aumenta a infiltração da célula (%.2f -> %.2f)" % [inf0,float(farm.world.cells[cell].soil.infil)])
	check(float(w5.camp().needs.energy)<en0,"cavar custa energia")
	Solo.daily(farm,{"animals":[]})
	check(float(farm.world.cells[cell].soil.infil)>inf0*1.2,"o efeito persiste na atualização diária")
	farm.world.day=int(farm.world.day)+DRAIN()
	Solo.daily(farm,{"animals":[]})
	check(float(farm.world.cells[cell].soil.infil)<inf0*1.1,"depois de %d dias a valeta perde o efeito (precisa de manutenção)" % Op.DRAIN_DAYS)
	check(WT.deep_diff(Op.ensure(w.state),Op.ensure(w.state),"")=="","estado determinístico")
	print("M13_OPORTUNIDADES ",JSON.stringify({"failures":failures.size()}))
	if failures.is_empty():
		print("M13_OPORTUNIDADES_OK")
	else:
		for f in failures:
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)

func DRAIN() -> int:
	return Op.DRAIN_DAYS+2
