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
	# states are distinct beyond tint: different PixelLab sprite (same canvas as the original, so the anchor holds) and/or different dressing
	# Issue #3: a tela de cada estado segue o CONTRATO da própria construção (origem.json: casa/celeiro = arte original; galinheiro/depósito = arte PixelLab na escala da régua,
	# godot/design/regua_predios_m18.json). Todos os estados do mesmo prédio têm a MESMA tela (âncora estável); a escala em si é conferida em predios_escala_tests.gd.
	var canvas: Dictionary={}
	for cid in ["galinheiro","deposito","casa","celeiro"]:
		var org: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art_pixellab/construcoes/%s/origem.json" % cid))
		canvas[cid]=Vector2i(int(org.w),int(org.h))
	for id in canvas:
		var seen: Dictionary={}
		for st in Visuais.reg().estruturas[id]:
			var path: String=Visuais.sprite(id,st)
			check(path!="" and ResourceLoader.exists(path),"%s/%s: sprite PixelLab ausente (%s)" % [id,st,path])
			if path=="" or not ResourceLoader.exists(path):
				continue
			var tx: Texture2D=load(path)
			check(Vector2i(tx.get_width(),tx.get_height())==canvas[id],"%s/%s: tela %dx%d difere da original (âncora)" % [id,st,tx.get_width(),tx.get_height()])
			var h: int=hash(tx.get_image().get_data())
			check(not seen.has(h),"%s: estados %s e %s têm a mesma imagem" % [id,st,str(seen.get(h,""))])
			seen[h]=st
	var gr: Dictionary=Visuais.reg().estruturas.galinheiro
	check(JSON.stringify(gr.ruina.vestimenta)!=JSON.stringify(gr.reparado.vestimenta),"galinheiro: vestimenta de cena difere entre ruína e reformado")
	var s: Dictionary=Visuais.art_summary()
	print("M07_ESTADOS ",JSON.stringify({"failures":failures.size(),"resumo":s}))
	if failures.is_empty():
		print("M07_ESTADOS_OK")
	quit(0 if failures.is_empty() else 1)
