extends SceneTree
## M07 visual states of the buildings: godot --headless --path godot -s res://scripts/tests/estados_tests.gd
const Visuais=preload("res://scripts/sim/estados_visuais.gd")
const Campaign=preload("res://scripts/sim/campaign.gd")
var failures: Array=[]

func check(cond: bool,msg: String) -> void:
	if not cond:
		failures.append(msg)
		push_error("FALHA: "+msg)

func _init() -> void:
	var wa=JSON.parse_string(FileAccess.get_file_as_string("res://data/world_art.json"))
	var names: Array=wa.sprites.keys()
	var errs: Array=Visuais.validate(Campaign.STRUCTS,names)
	check(errs.is_empty(),"registro de estados visuais inválido: "+str(errs))
	# derived state: the house is "melhorada" only when everything was repaired
	var c: Dictionary={"structures":{"casa":{"state":"habitavel"},"galinheiro":{"state":"ruina"},"deposito":{"state":"parcial"},"cerca_horta":{"state":"quebrada"},"celeiro":{"state":"interditado"}}}
	check(Visuais.look_state(c,"casa")=="habitavel","casa começa simples")
	c.structures.galinheiro.state="reparado"
	c.structures.deposito.state="reparado"
	check(Visuais.look_state(c,"casa")=="habitavel","casa ainda simples sem a cerca")
	c.structures.cerca_horta.state="reparada"
	check(Visuais.look_state(c,"casa")=="melhorada","casa melhorada com tudo reformado")
	check(Visuais.look_state(c,"galinheiro")=="reparado","estado simulado preservado")
	# states are visibly distinct beyond tint (dressing sets differ), and a ruin reads darker than a repaired one
	for id in ["galinheiro","deposito"]:
		var a: Dictionary=Visuais.entry(id,"ruina" if id=="galinheiro" else "parcial")
		var b: Dictionary=Visuais.entry(id,"reparado")
		check(JSON.stringify(a.vestimenta)!=JSON.stringify(b.vestimenta),"%s: estados só por tintura" % id)
		check(a.vestimenta.size()>b.vestimenta.size() or id=="deposito","%s: ruína deve ter mais mato/entulho" % id)
	check(Visuais.tint("galinheiro","ruina").v<Visuais.tint("galinheiro","reparado").v,"ruína mais escura que reformado")
	var s: Dictionary=Visuais.art_summary()
	print("M07_ESTADOS ",JSON.stringify({"failures":failures.size(),"resumo":s}))
	if failures.is_empty():
		print("M07_ESTADOS_OK")
	quit(0 if failures.is_empty() else 1)
