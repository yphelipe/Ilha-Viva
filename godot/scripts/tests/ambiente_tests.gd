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
	print("M12_AMBIENTE ",JSON.stringify({"failures":failures.size()}))
	if failures.is_empty():
		print("M12_AMBIENTE_OK")
	else:
		for f in failures:
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
