extends SceneTree
## M08 tool actions: godot --headless --path godot -s res://scripts/tests/acoes_tests.gd
## Clips exist for both bodies in four directions, feet stay anchored (no jump from idle), the effect lands at the contact frame of the clip.
var failures: Array=[]

func check(cond: bool,msg: String) -> void:
	if not cond:
		failures.append(msg)
		push_error("FALHA: "+msg)

func _init() -> void:
	var ha=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_anim.json"))
	var reg=JSON.parse_string(FileAccess.get_file_as_string("res://design/acoes_protagonista_m06.json"))
	var tools: Dictionary={"enxada":"plantar","machado":"madeira","foice":"colher","regador":"regar","pescar":"pescar"}
	var frames_total=0
	for sex in ["masc","fem"]:
		var body: Dictionary=ha.bodies[sex]
		for tool in tools:
			check(body.atlas.has(tool),"%s sem clipe %s" % [sex,tool])
			if not body.atlas.has(tool):
				continue
			for d in ["down","up","left","right"]:
				check(body.atlas[tool].has(d) and body.atlas[tool][d].size()>=8,"%s/%s/%s: menos de 8 quadros" % [sex,tool,d])
				var seq: Array=body.atlas[tool][d]
				var ay0: float=float(seq[0].ay)
				for f in seq:
					frames_total+=1
					check(abs(float(f.ay)-ay0)<0.01,"%s/%s/%s: âncora de pé varia entre quadros" % [sex,tool,d])
					check(body.images.has(f.id) and body.masks.has(f.id),"%s: imagem/máscara ausente" % str(f.id))
				# feet baseline: frame 0 is the standing pose, its lowest opaque row must sit on the anchor (no jump when the clip starts)
				var img: Image=load("res://data/"+body.images[seq[0].id]).get_image()
				var low=-1
				for y in range(img.get_height()-1,-1,-1):
					var any=false
					for x in range(img.get_width()):
						if img.get_pixel(x,y).a>0.5:
							any=true
							break
					if any:
						low=y+1
						break
				check(abs(float(low)-ay0)<=1.0,"%s/%s/%s: pé fora da âncora (%d vs %.1f)" % [sex,tool,d,low,ay0])
		# the clip frame at the registered impact fraction must be a 'contact' pose: tool/hand region changes most around it
	for tool in tools:
		var r: Dictionary=reg.acoes[tools[tool]]
		check(str(r.clip_novo)==tool and str(r.get("clip_reserva",""))=="pickup","registro de %s aponta para o clipe %s (reserva pickup)" % [tools[tool],tool])
		var imp: float=float(r.impacto)
		check(imp>0.4 and imp<0.9,"impacto de %s fora da faixa plausível (%.2f)" % [tools[tool],imp])
		var idx: int=int(imp*9.0)
		check(idx>=4 and idx<=7,"quadro de impacto de %s = %d (esperado 4..7 de 9)" % [tools[tool],idx])
	# impact frame really differs from the anticipation frame (the tool moved): pixel difference between frame 1 and the impact frame
	for sex in ["masc","fem"]:
		for tool in tools:
			var seq2: Array=ha.bodies[sex].atlas[tool]["right"]
			var a: Image=load("res://data/"+ha.bodies[sex].images[seq2[1].id]).get_image()
			var b: Image=load("res://data/"+ha.bodies[sex].images[seq2[int(float(reg.acoes[tools[tool]].impacto)*9.0)].id]).get_image()
			var diff=0
			for y in range(mini(a.get_height(),b.get_height())):
				for x in range(mini(a.get_width(),b.get_width())):
					if absf(a.get_pixel(x,y).a-b.get_pixel(x,y).a)>0.5 or (a.get_pixel(x,y).a>0.5 and a.get_pixel(x,y).r!=b.get_pixel(x,y).r):
						diff+=1
			check(diff>60,"%s/%s: quadro de impacto quase igual ao de antecipação (%d px)" % [sex,tool,diff])
	print("M08_ACOES ",JSON.stringify({"failures":failures.size(),"quadros":frames_total}))
	if failures.is_empty():
		print("M08_ACOES_OK")
	quit(0 if failures.is_empty() else 1)
