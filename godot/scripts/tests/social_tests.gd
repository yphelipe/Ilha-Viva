extends SceneTree
## M10 catálogo de moradores + vida social: godot --headless --path godot -s res://scripts/tests/social_tests.gd
const Cat=preload("res://scripts/sim/catalogo.gd")
const Mor=preload("res://scripts/sim/moradores.gd")
const Social=preload("res://scripts/sim/social.gd")
var failures: Array=[]
var notes: Dictionary={}

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func run(days: int) -> Dictionary:
	var state: Dictionary={}
	Mor.ensure(state)
	for d in range(100,100+days):
		Mor.daily(state,d)
	return state

func _init() -> void:
	# ---- catalog integrity and derived age (never stored)
	var errs: Array=Cat.validate(Mor.ids())
	check(errs.is_empty(),"catálogo válido: "+str(errs))
	check(Cat.age("helena",100)==46 and Cat.age("tobias",100)==58 and Cat.age("clara",100)==29,"idades iniciais propostas: %d/%d/%d" % [Cat.age("helena",100),Cat.age("tobias",100),Cat.age("clara",100)])
	check(Cat.date_of(100)=={"ano":1,"mes":4,"dia":11},"dia 100 é 11 de abril do ano 1: "+str(Cat.date_of(100)))
	var hb: int=-1
	for d in range(100,600):
		if Cat.birthdays(d).has("helena"):
			hb=d
			break
	check(hb==189 and Cat.age("helena",hb)==47 and Cat.age("helena",hb-1)==46,"idade muda exatamente no aniversário (dia %d)" % hb)
	check(Cat.age("helena",hb+365)==48,"aniversário na virada de ano: 48")
	check(Cat.age("helena",364)==Cat.age("helena",365),"a virada de ano (1 jan) não muda a idade")
	check(not Cat.data().moradores.helena.nascimento.has("idade"),"idade não é guardada no catálogo")
	for p in Cat.data().propostas.parentescos:
		check(str(p.status)=="aguardando_decisao","proposta %s não implementada" % p.id)
	check(Cat.data().vinculos_familiares.is_empty() and Cat.data().parentes_fora_do_mapa.is_empty(),"nenhum parentesco decidido sem aprovação")
	# negative control: a broken catalog must be rejected (the validator is not vacuous)
	var saved=Cat._cat.duplicate(true)
	Cat._cat.moradores.helena.residencia.domicilio="dom_inexistente"
	Cat._cat.vinculos_familiares=[{"tipo":"pai_mae","a":"helena","b":"tobias"},{"tipo":"pai_mae","a":"tobias","b":"helena"}]
	var bad: Array=Cat.validate()
	check(bad.size()>=2,"validador rejeita domicílio inexistente e ciclo de ancestralidade: "+str(bad))
	Cat._cat=saved
	# ---- complete proposals are consistent but never applied; policies default off and are gated
	check(Cat.data().propostas_pessoas.size()==8,"oito propostas de pessoas (parentes e novos moradores)")
	for pid in Cat.data().propostas_pessoas:
		check(not Mor.defs().moradores.has(pid),"proposta %s não entrou no modelo de moradores" % pid)
	check(Cat.policy("romance")=="desligado" and Cat.policy("casamento")=="desligado" and Cat.policy("filhos")=="desligado","políticas de romance, casamento e filhos desligadas por padrão")
	var st0: Dictionary={}
	Mor.ensure(st0)
	check(not Social.bump_romance(st0.moradores,"helena","tobias",0.1),"romance recusado com a política desligada")
	var sv2=Cat._cat.duplicate(true)
	Cat._cat.politicas_ativas.casamento="ligado"
	check(Cat.validate().size()>=1,"política ligada sem aprovação é rejeitada pelo validador")
	Cat._cat=sv2.duplicate(true)
	Cat._cat.propostas_pessoas.prop_lia.nascimento.ano=-45
	check(Cat.validate().size()>=1,"diferença de idade pai/filha implausível é rejeitada")
	Cat._cat=sv2
	Cat._cat.politicas_ativas.envelhecimento="congelado"
	check(Cat.age("helena",189)==46 and Cat.age("helena",189+365)==46,"envelhecimento congelado mantém a idade inicial")
	Cat._cat.politicas_ativas.envelhecimento="calendario"
	# ---- multidimensional social life over a year
	var a=run(400)
	var b=run(400)
	check(JSON.stringify(a.moradores if a.has("moradores") else a)==JSON.stringify(b.moradores if b.has("moradores") else b),"mesma semente, mesma vida social")
	var st: Dictionary=a.moradores
	check(Social.validate(st)=="","dimensões sociais válidas")
	var anivs: int=0
	var brigas: int=0
	var pazes: int=0
	for e in st.log:
		pass
	# the log is capped: count through counters/facts instead
	check(int(st.get("n_social",0))>=3,"houve acontecimentos sociais em 400 dias (%d)" % int(st.get("n_social",0)))
	var know_aniv: int=0
	for id in st.res:
		for f in st.res[id].know:
			if str(f).begins_with("aniversario_"):
				know_aniv+=1
	check(know_aniv>=3,"aniversários viraram fatos conhecidos (%d)" % know_aniv)
	var p_ht: Dictionary=Social.get_pair(st,"helena","tobias")
	var p_th: Dictionary=Social.get_pair(st,"tobias","helena")
	check(float(p_ht.conf)>0.55 and float(p_th.conf)>0.55,"obras e feiras em conjunto aumentaram a confiança (%.2f/%.2f)" % [float(p_ht.conf),float(p_th.conf)])
	check(int(st.soc.coop.get("helena_tobias",0))>=10,"cooperações registradas (%d)" % int(st.soc.coop.get("helena_tobias",0)))
	# dimensions are independent: some pair has conflict and trust at the same time, or affinity differs from trust
	var indep: bool=false
	for k in st.soc.pairs:
		var q: Dictionary=st.soc.pairs[k]
		if absf(float(q.afin)-float(q.conf))>0.05:
			indep=true
	check(indep,"afinidade e confiança evoluem separadas")
	var asym: bool=false
	for x in Cat.ids():
		for y in Cat.ids():
			if x<y and absf(float(Social.get_pair(st,x,y).afin)-float(Social.get_pair(st,y,x).afin))>0.005:
				asym=true
	check(asym,"a visão de um morador sobre o outro é própria (assimétrica)")
	# friction needs low trust: with trust maxed no misunderstanding occurs, with low trust it does (controlled comparison)
	var hi: Dictionary={}
	Mor.ensure(hi)
	for k in Social.ensure(hi.moradores).pairs:
		hi.moradores.soc.pairs[k].conf=1.0
	var lo: Dictionary={}
	Mor.ensure(lo)
	for k in Social.ensure(lo.moradores).pairs:
		lo.moradores.soc.pairs[k].conf=0.05
	var n_hi: int=0
	var n_lo: int=0
	for d in range(100,1000):
		for e in Social.daily(hi.moradores,d):
			if e.tipo=="desentendimento":
				n_hi+=1
		for e in Social.daily(lo.moradores,d):
			if e.tipo=="desentendimento":
				n_lo+=1
		for k in hi.moradores.soc.pairs:
			hi.moradores.soc.pairs[k].conf=1.0
	notes["desentendimentos_confianca_alta"]=n_hi
	notes["desentendimentos_confianca_baixa"]=n_lo
	check(n_lo>n_hi,"menos confiança, mais desentendimentos (%d contra %d)" % [n_lo,n_hi])
	# conflicts do not last forever: reconciliation facts exist when conflicts happened
	var any_conflict: bool=false
	for id in lo.moradores.res:
		for f in lo.moradores.res[id].know:
			if str(f).begins_with("desentendimento_"):
				any_conflict=true
	if any_conflict:
		var any_peace: bool=false
		for id in lo.moradores.res:
			for f in lo.moradores.res[id].know:
				if str(f).begins_with("reconciliacao_"):
					any_peace=true
		check(any_peace,"desentendimentos terminam em reconciliação")
	print("M10_SOCIAL ",JSON.stringify({"failures":failures.size(),"notes":notes}))
	if failures.is_empty():
		print("M10_SOCIAL_OK")
	else:
		for f in failures.slice(0,20):
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
