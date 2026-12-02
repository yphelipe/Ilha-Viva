extends SceneTree
## M12 mundo vivo atmosférico: godot --headless --path godot -s res://scripts/tests/ambiente_tests.gd
## Cada efeito tem causa: fumaça só com casa habitada acesa/fria; borboletas só quentes/secas/diurnas na primavera-verão; vagalumes no entardecer quente; folhas no outono; reduzir movimento desliga tudo.
const Amb=preload("res://scripts/ambiente_vivo.gd")
var failures: Array=[]

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func _init() -> void:
	# smoke: only with a real fire (stove lit by cooking or heating); never from the clock alone
	check(not Amb.conditions(7.0,0,12.0,0.0,false,false).fumaca,"manhã sem fogo aceso: sem fumaça, mesmo no horário de cozinhar")
	check(Amb.conditions(3.0,3,-2.0,0.0,true,false).fumaca,"fogo aceso: fumaça a qualquer hora")
	check(not Amb.conditions(15.0,3,2.0,0.0,false,false).fumaca,"frio sem fogo: sem fumaça")
	# butterflies and bees: warm, dry, daytime, spring/summer only
	check(Amb.conditions(11.0,0,20.0,0.0,false,false,1.0).borboletas>0,"dia quente de primavera com vegetação: borboletas")
	check(Amb.conditions(11.0,0,20.0,3.0,false,false).borboletas==0,"chuva: sem borboletas")
	check(Amb.conditions(11.0,0,12.0,0.0,false,false).borboletas==0,"dia frio: sem borboletas")
	check(Amb.conditions(22.0,1,22.0,0.0,false,false).borboletas==0,"à noite: sem borboletas")
	check(Amb.conditions(11.0,3,20.0,0.0,false,false).borboletas==0 and Amb.conditions(11.0,2,20.0,0.0,false,false).borboletas==0,"outono e inverno: sem borboletas")
	check(Amb.conditions(11.0,0,20.0,0.0,false,false,0.0).borboletas==0 and Amb.conditions(11.0,0,20.0,0.0,false,false,0.2).borboletas<Amb.conditions(11.0,0,20.0,0.0,false,false,1.0).borboletas,"menos vegetação simulada, menos borboletas")
	# fireflies: warm dusk of spring/summer
	check(Amb.conditions(20.5,1,19.0,0.0,false,false).vagalumes>0,"entardecer quente de verão: vagalumes")
	check(Amb.conditions(13.0,1,19.0,0.0,false,false).vagalumes==0 and Amb.conditions(20.5,3,19.0,0.0,false,false).vagalumes==0,"sem vagalumes de dia nem no inverno")
	check(Amb.conditions(20.5,1,19.0,4.0,false,false).vagalumes==0,"chuva apaga os vagalumes")
	# leaves: autumn daytime without rain
	check(Amb.conditions(14.0,2,12.0,0.0,false,false).folhas and not Amb.conditions(14.0,0,12.0,0.0,false,false).folhas,"folhas só no outono")
	check(not Amb.conditions(14.0,2,12.0,5.0,false,false).folhas,"sem folhas voando na chuva")
	# accessibility: reduce motion switches everything off
	var off: Dictionary=Amb.conditions(7.0,0,20.0,0.0,true,true,1.0)
	check(not off.fumaca and off.borboletas==0 and off.vagalumes==0 and not off.folhas,"reduzir movimento desliga todos os efeitos")
	# M17 (IV-18): vento vetorial único, relógio único, chaminés ancoradas por construção, culling pelo viewport real
	var Vento=preload("res://scripts/sim/vento.gd")
	var w1: Dictionary=Vento.sample(10.0,40,7,false)
	var w2: Dictionary=Vento.sample(10.0,40,7,false)
	check(w1.vec==w2.vec and absf(w1.dir.length()-1.0)<0.001,"vento determinístico por dia/semente/tempo, direção unitária")
	var dirs: Dictionary={}
	for d in range(0,60):
		dirs[snappedf(Vento.base_dir(d,7).angle(),0.05)]=true
	check(dirs.size()>=8,"a direção do vento muda entre os dias (%d direções)" % dirs.size())
	var west_ok: bool=true
	for d in range(0,120):
		if Vento.base_dir(d,3).x<0.4:
			west_ok=false
	check(west_ok,"predomínio de oeste→leste (componente x positiva, desvio ≤ 60°)")
	check(Vento.sample(10.0,40,7,true,20.0).speed>Vento.sample(10.0,40,7,false).speed,"tempestade aumenta a força do vento")
	check(Vento.fall_dir(Vento.sample(10.0,40,7,true),false).x>0.0 or Vento.sample(10.0,40,7,true).vec.x<=0.0,"chuva inclina a favor do vento")
	check(absf(Vento.fall_dir({"vec":Vector2(0.8,0.0)},true).x)>absf(Vento.fall_dir({"vec":Vector2(0.8,0.0)},false).x),"neve se deixa levar mais que chuva")
	var amb=Amb.new()
	amb.set_process(false)
	var t0: float=amb.t_clock
	amb.tick(1.0)
	check(absf(amb.t_clock-t0-1.0)<0.0001,"o relógio avança uma vez por tick (antes dobrava)")
	var casa=Amb.load_chimneys([{"id":"casa","x":798.0,"y":372.0}])
	var casa_a: Vector2=casa[0].p if casa.size()>0 else Vector2.ZERO
	var casa_b=Amb.load_chimneys([{"id":"casa","x":900.0,"y":400.0}])
	check(casa.size()>=1 and casa_a==Vector2(827,174) and casa_b[0].p==Vector2(929,202),"chaminé segue a construção pelo ID (offset relativo), não constante de mundo")
	check(Amb.load_chimneys([]).size()==1 and Amb.load_chimneys([])[0].lote!="","chaminé do povoado ancorada no lote")
	amb.chimneys=Amb.load_chimneys([{"id":"casa","x":798.0,"y":372.0}])
	amb.smoke_on=true
	for i in range(30):
		amb.tick(0.1)
	check(amb.puffs.size()>0 and amb.puffs[0].id=="casa_fogao","fumaça nasce da chaminé ancorada quando o fogo está aceso")
	var dx0: float=amb.puffs[0].p.x
	amb.smoke_on=false
	amb.free()
	print("M12_AMBIENTE ",JSON.stringify({"failures":failures.size()}))
	if failures.is_empty():
		print("M12_AMBIENTE_OK")
	else:
		for f in failures:
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
