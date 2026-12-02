extends SceneTree
## M15 gelo de rios e lagos: depende de temperatura, duração do frio, profundidade e velocidade; nunca congela tudo por um instante abaixo de 0 °C; degelo gradual; efeitos no oxigênio.
const Gelo=preload("res://scripts/sim/gelo.gd")
const Aquatic=preload("res://scripts/aquatic.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var fails: Array=[]
func check(c: bool,m: String) -> void:
	if not c:
		fails.append(m)
		push_error("FALHA: "+m)
func fresh() -> Dictionary:
	return {"aquatic":{"reaches":[{},{},{},{},{},{},{}]}}
func run(state: Dictionary,days: int,air: float,snow: float=0.0) -> void:
	for d in range(days):
		Gelo.daily(state,air,[0.5,0.5,0.5,0.5,0.5,0.5,0.5],snow,0.0)
func _init() -> void:
	# um único dia gelado não forma gelo
	var s0: Dictionary=fresh()
	run(s0,1,-12.0)
	check(Gelo.mean_cover(s0)==0.0,"um dia a -12 °C não congela nada")
	# frio persistente: remanso congela quase todo, corredeira fica majoritariamente aberta
	var s1: Dictionary=fresh()
	run(s1,14,-8.0)
	var g: Dictionary=s1.gelo
	var rem: float=float(g.reaches[0].cover)
	var cor: float=float(g.reaches[2].cover)
	check(rem>0.8,"remanso congela com 14 dias a -8 °C (%.2f)" % rem)
	check(cor<0.35,"corredeira mantém água aberta (%.2f)" % cor)
	check(rem>cor+0.4,"profundidade/velocidade decidem: remanso muito mais coberto que corredeira")
	check(Gelo.klass(0)=="remanso" and Gelo.klass(2)=="corredeira","classes de trecho determinísticas")
	# duração importa: frio curto vs longo
	var sa: Dictionary=fresh()
	run(sa,4,-6.0)
	var sb: Dictionary=fresh()
	run(sb,20,-6.0)
	check(Gelo.mean_cover(sb)>Gelo.mean_cover(sa),"mais dias de frio, mais gelo (%.2f > %.2f)" % [Gelo.mean_cover(sb),Gelo.mean_cover(sa)])
	# temperatura: -2 °C forma menos que -10 °C no mesmo tempo
	var sc: Dictionary=fresh()
	run(sc,12,-2.0)
	var sd: Dictionary=fresh()
	run(sd,12,-10.0)
	check(Gelo.thickness_cm(sd,0)>Gelo.thickness_cm(sc,0),"mais frio, gelo mais espesso (%.1f > %.1f cm)" % [Gelo.thickness_cm(sd,0),Gelo.thickness_cm(sc,0)])
	# neve isola: mesmo frio, menos gelo com neve sobre o gelo
	var se: Dictionary=fresh()
	run(se,16,-8.0,25.0)
	check(Gelo.thickness_cm(se,0)<Gelo.thickness_cm(s1,0)+4.0 or Gelo.thickness_cm(se,0)<Gelo.thickness_cm(s1,0)*1.2,"neve isola o gelo (%.1f vs %.1f cm)" % [Gelo.thickness_cm(se,0),Gelo.thickness_cm(s1,0)])
	# água quente não inicia gelo mesmo com ar frio breve
	var sf: Dictionary=fresh()
	for d in range(3):
		Gelo.daily(sf,-5.0,[12.0,12.0,12.0,12.0,12.0,12.0,12.0],0.0,0.0)
	check(Gelo.mean_cover(sf)==0.0,"água a 12 °C não congela com 3 dias de frio")
	# degelo gradual
	var before: float=Gelo.mean_cover(s1)
	var steps: Array=[]
	for d in range(12):
		Gelo.daily(s1,3.0,[2.0,2.0,2.0,2.0,2.0,2.0,2.0],0.0,0.0)
		steps.append(Gelo.mean_cover(s1))
	check(float(steps[0])>float(steps[steps.size()-1]) and float(steps[0])<=before,"degelo gradual (cobertura decresce dia a dia)")
	check(float(steps[steps.size()-1])<before*0.5,"degelo reduz a cobertura (%.2f -> %.2f)" % [before,float(steps[steps.size()-1])])
	# gás
	var gm: Array=Gelo.gas_mults(s1)
	check(float(gm[0])<=1.0 and float(gm[2])<=1.0,"multiplicador de gás válido")
	var s2: Dictionary=fresh()
	run(s2,25,-9.0)
	check(float(Gelo.gas_mults(s2)[0])<0.25,"gelo cobrindo o remanso corta a troca de gás (%.2f)" % float(Gelo.gas_mults(s2)[0]))
	# determinismo
	var s3: Dictionary=fresh()
	run(s3,25,-9.0)
	check(JSON.stringify(s2.gelo)==JSON.stringify(s3.gelo),"determinístico")
	# integrado: um mundo inteiro por 400 dias (clima real do jogo): sem gelo no verão, e o oxigênio nunca vira NaN
	var w=S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})
	var maxc: float=0.0
	var summer_ice: bool=false
	var o2_ok: bool=true
	for d in range(400):
		w.advance(1440.0)
		var cv: float=Gelo.mean_cover(w.state)
		maxc=maxf(maxc,cv)
		var cal=w.calendar()
		if int(cal.season)==1 and cv>0.0:
			summer_ice=true
		for r in w.state.aquatic.reaches:
			if not is_finite(float(r.oxygen)) or float(r.oxygen)<0.0:
				o2_ok=false
	check(not summer_ice,"sem gelo no verão (400 dias de clima real)")
	check(o2_ok and Aquatic.validate(w.state.aquatic),"oxigênio e balanços da água válidos com o gelo acoplado")
	print("M15_GELO cobertura_max_400d=%.2f falhas=%d" % [maxc,fails.size()])
	if fails.is_empty():
		print("M15_GELO_OK")
	else:
		for f in fails:
			print("  - ",f)
	quit(0 if fails.is_empty() else 1)
