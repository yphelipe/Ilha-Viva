extends SceneTree
## M12 música e som contextuais: godot --headless --path godot -s res://scripts/tests/audio_tests.gd
const AM=preload("res://scripts/audio_manager.gd")
var failures: Array=[]

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func _init() -> void:
	check(AM.pick_track({"place":"title"})=="tema_titulo","título: tema do título")
	check(AM.pick_track({"hour":12.0,"season":0})=="tema_vale","primavera de dia: tema do vale")
	check(AM.pick_track({"hour":12.0,"season":1})=="tema_vale","verão de dia: tema do vale")
	check(AM.pick_track({"hour":12.0,"season":2})=="tema_outono","outono de dia: tema do outono")
	check(AM.pick_track({"hour":12.0,"season":3})=="tema_inverno","inverno de dia: tema do inverno")
	check(AM.pick_track({"hour":22.0,"season":2})=="tema_noite","à noite: tema da noite em qualquer estação")
	check(AM.pick_track({"hour":12.0,"season":2,"festa":true})=="tema_festa","dia de festa: tema da festa")
	check(AM.pick_track({"hour":22.0,"season":2,"festa":true})=="tema_noite","a festa não vence a noite")
	for n in ["tema_vale","tema_outono","tema_inverno","tema_festa","tema_noite","tema_titulo"]:
		check(FileAccess.file_exists("res://audio/%s.ogg" % n) or ResourceLoader.exists("res://audio/%s.ogg" % n),"faixa existe: "+n)
	for n in ["passo_lama","passo_areia","passo_grama","passo_terra","respingo","ordenha","galo","sino"]:
		check(FileAccess.file_exists("res://audio/%s.wav" % n) or ResourceLoader.exists("res://audio/%s.wav" % n),"efeito existe: "+n)
	# footsteps follow the surface
	check(AM.footstep_for(true,0.0,0.0,0.0,false)=="respingo","na água: respingo")
	check(AM.footstep_for(false,0.9,0.2,0.5,false)=="passo_lama","chão molhado e gasto: lama")
	check(AM.footstep_for(false,0.3,0.6,0.4,false)=="passo_areia","areia seca batida: areia")
	check(AM.footstep_for(false,0.3,0.2,0.8,false)=="passo_terra","terra muito batida: terra")
	check(AM.footstep_for(false,0.3,0.2,0.05,false)=="passo_grama","grama intacta: grama")
	check(AM.footstep_for(false,0.9,0.9,0.9,true)=="passo_terra","dentro de casa: piso")
	check(AM.footstep_for(false,0.3,0.2,0.05,false,3)=="passo_neve","inverno: neve sobre grama")
	check(AM.footstep_for(false,0.3,0.2,0.05,false,2)=="passo_folhas","outono: folhas secas sobre grama")
	check(AM.footstep_for(false,0.3,0.2,0.8,false,3)=="passo_terra","caminho muito batido no inverno continua terra")
	check(AM.footstep_for(false,0.9,0.2,0.5,false,3)=="passo_lama","lama vence a neve")
	check(AM.footstep_for(true,0.0,0.0,0.0,false,3)=="respingo","água vence a estação")
	check(FileAccess.file_exists("res://audio/passo_neve.wav") and FileAccess.file_exists("res://audio/passo_folhas.wav"),"arquivos de passo sazonais existem")
	# PF-04: histerese do som de porta (positivo e negativo)
	check(AM.door_sfx_allowed(-99.0,5.0),"porta: primeiro cruzamento toca")
	check(AM.door_sfx_allowed(5.0,5.0+AM.DOOR_SFX_COOLDOWN+0.01),"porta: novo cruzamento depois do cooldown toca")
	check(not AM.door_sfx_allowed(5.0,5.3),"NEGATIVO porta: oscilar no limiar (0,3 s) nao reativa o som")
	check(not AM.door_sfx_allowed(5.0,5.79),"NEGATIVO porta: logo abaixo do cooldown nao toca")
	check(FileAccess.file_exists("res://audio/porta_rangendo.wav"),"arquivo porta_rangendo existe")
	print("M12_AUDIO ",JSON.stringify({"failures":failures.size()}))
	if failures.is_empty():
		print("M12_AUDIO_OK")
	else:
		for f in failures:
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
