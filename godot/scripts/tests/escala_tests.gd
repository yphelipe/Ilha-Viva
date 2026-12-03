extends SceneTree
## M09.2 regressão de escala: godot --headless --path godot -s res://scripts/tests/escala_tests.gd
## Toda espécie renderizada (arte promovida de art_promoted.json, senão a aprovada) deve respeitar a régua única
## design/escala_referencia_m06.json: comprimento ±12%, altura ±30%, pivô nos pés, sombra proporcional; protagonista e moradores na mesma altura.
var failures: Array=[]
var report: Dictionary={}
const NAMES={"cow":"vaca","fox":"raposa","hen":"galinha","rooster":"galo","rabbit":"coelho","squirrel":"esquilo","cardinal":"cardeal","chick":"pintinho"}

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func bbox(path: String) -> Rect2i:
	var im: Image=Image.load_from_file(ProjectSettings.globalize_path(path))
	if im==null:
		return Rect2i()
	return im.get_used_rect()

func median(a: Array) -> float:
	a.sort()
	return float(a[a.size()/2])

func _init() -> void:
	var ref=JSON.parse_string(FileAccess.get_file_as_string("res://design/escala_referencia_m06.json"))
	var tol: Dictionary=ref.tolerancia
	var promoted=JSON.parse_string(FileAccess.get_file_as_string("res://data/art_promoted.json"))
	var sets={"approved":JSON.parse_string(FileAccess.get_file_as_string("res://data/animal_approved.json")).species,"pixellab":JSON.parse_string(FileAccess.get_file_as_string("res://data/animal_pixellab.json")).species}
	var rig=JSON.parse_string(FileAccess.get_file_as_string("res://data/animal_rig.json")).species
	for kind in NAMES:
		var src: String="pixellab" if str(promoted.get(kind,""))=="pixellab" and sets.pixellab.has(kind) else "approved"
		var sp: Dictionary=sets[src][kind]
		var g: Dictionary=sp.gaits.get("walk",sp.gaits.values()[0])
		var ws: Array=[]
		var hs: Array=[]
		var bottoms: Array=[]
		for f in g.e:
			var r: Rect2i=bbox("res://data/"+str(f.file))
			ws.append(r.size.x)
			hs.append(r.size.y)
			bottoms.append(r.end.y)
		var w: float=median(ws)
		var h: float=median(hs)
		var t: Array=ref.alvos_px[NAMES[kind]]
		report[kind]={"fonte":src,"medido":[w,h],"alvo":t}
		check(absf(w-float(t[0]))<=float(t[0])*float(tol.comprimento_pct)/100.0+0.5,"%s (%s): comprimento %.0f px fora da régua %d px (±%d%%)" % [kind,src,w,int(t[0]),int(tol.comprimento_pct)])
		var hp: float=float(tol.altura_pct)
		if tol.get("altura_pct_excecoes",{}).has(NAMES[kind]):
			hp=float(tol.altura_pct_excecoes[NAMES[kind]].pct)      # exceção documentada na régua (arte aprovada preservada)
		check(absf(h-float(t[1]))<=float(t[1])*hp/100.0+0.5,"%s (%s): altura %.0f px fora da régua %d px (±%d%%)" % [kind,src,h,int(t[1]),int(hp)])
		# pivot: the anchor row sits on the feet row of the sprite
		var anc: Array=sp.anchor
		check(absf(float(anc[1])-median(bottoms))<=4.0,"%s: pivô fora dos pés (âncora %.0f, base %.0f)" % [kind,float(anc[1]),median(bottoms)])
		# shadow footprint proportional to the body length
		var sh: Array=rig[kind].shadow if rig.has(kind) else [5.0,1.6]
		check(float(sh[0])>=w*0.25 and float(sh[0])<=w*1.3,"%s: sombra %.1f px desproporcional ao comprimento %.0f" % [kind,float(sh[0]),w])
	# behaviour clips (eat/rest) share the walk's scale: no size jump when the animal stops walking and starts eating or resting
	for kind in ["hen","rabbit","squirrel","cardinal","rooster"]:
		var spx: Dictionary=sets.pixellab[kind]
		var wl: Array=[]
		for f in spx.gaits.walk.e:
			wl.append(float(bbox("res://data/"+str(f.file)).size.y))
		var walk_h: float=median(wl)
		for clip in ["eat","rest"]:
			if not spx.clips.has(clip):
				continue
			var cl: Array=[]
			for f in spx.clips[clip]:
				cl.append(float(bbox("res://data/"+str(f.file)).size.y))
			var ch: float=median(cl)
			check(ch>=walk_h*0.4 and ch<=walk_h*1.35,"%s: clipe %s com altura %.0f px fora da escala do andar (%.0f px)" % [kind,clip,ch,walk_h])
		check(spx.clips.has("eat"),"%s tem clipe próprio de comer (não cai no repouso estático)" % kind)
	check(sets.pixellab.hen.clips.has("rest") and sets.pixellab.rabbit.clips.has("rest"),"galinha e coelho têm clipe de descanso próprio")
	# relative order of sizes (real-life sanity): cow > fox > rooster >= hen > rabbit, cardinal smallest in length
	var L: Dictionary={}
	for k in report:
		L[k]=float(report[k].medido[0])
	check(L.cow>L.fox and L.fox>L.rooster and L.rooster>=L.hen and L.hen>=L.rabbit-1.0 and L.rabbit>=L.cardinal,"ordem de tamanhos dos animais incoerente: "+str(L))
	check(float(report.rooster.medido[0])<=float(report.cow.medido[0])*0.5,"galo não pode passar da metade da vaca")
	# protagonist and residents share one height
	var ha=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_anim.json"))
	var lo_h: float=float(tol.protagonista_altura_px[0])
	var hi: float=float(tol.protagonista_altura_px[1])
	for key in ha.bodies:
		var f0=ha.bodies[key].atlas.idle.down[0]
		var r0: Rect2i=bbox("res://data/"+str(ha.bodies[key].images[f0.id]))
		report["protagonista_"+key]=r0.size.y
		check(float(r0.size.y)>=lo_h and float(r0.size.y)<=hi,"protagonista %s: altura %d fora de %d..%d" % [key,r0.size.y,int(lo_h),int(hi)])
	var mc=JSON.parse_string(FileAccess.get_file_as_string("res://data/moradores_corpos.json"))
	for rid in mc.bodies:
		var f1=mc.bodies[rid].atlas.idle.down[0]
		var r1: Rect2i=bbox("res://data/"+str(mc.bodies[rid].images[f1.id]))
		report["morador_"+rid]=r1.size.y
		check(float(r1.size.y)>=lo_h-1.0 and float(r1.size.y)<=hi+3.0,"morador %s: altura %d incoerente com o protagonista" % [rid,r1.size.y])
	# the tallest animal must not tower over the hero, and the hen must not be taller than the hero's waist-high ratio
	check(float(report.cow.medido[1])<float(report.protagonista_masc),"vaca mais alta que o protagonista no quadro")
	# props de cena contra a régua: porteira = altura da cerca (+2); árvores/pedras não passam da casa
	var wa=JSON.parse_string(FileAccess.get_file_as_string("res://data/world_art.json")).sprites
	var fence_h: float=float(ref.referencias_medidas.cerca_altura_px)
	check(wa.has("porteira") and absf(float(wa.porteira.size[1])-fence_h)<=fence_h*0.25,"porteira %s px fora da altura da cerca %d px" % [str(wa.get("porteira",{}).get("size","?")),int(fence_h)])
	var house_h: float=float(ref.referencias_medidas.casa_altura_px)
	for k in wa:
		check(float(wa[k].size[1])<=house_h,"prop %s mais alto que a casa" % k)
		check(float(wa[k].anchor[1])<=float(wa[k].size[1]) and float(wa[k].anchor[1])>=float(wa[k].size[1])*0.5,"prop %s com pivô fora da base" % k)
	# interiors: every piece's drawn width follows its real footprint (width+depth in metres x px/m), same band as the approved house furniture
	var lay=JSON.parse_string(FileAccess.get_file_as_string("res://data/interior_layout.json")).rooms
	var des=JSON.parse_string(FileAccess.get_file_as_string("res://design/interiores_m06.json"))["cômodos"]
	var pov=JSON.parse_string(FileAccess.get_file_as_string("res://design/interiores_povoado_m18.json")).salas      # M18 P0b: salas do povoado entram na mesma régua
	for pk in pov:
		des[pk]={"itens":pov[pk].itens}
	for rid in lay:
		for lo in lay[rid].items:
			for di in des[rid].itens:
				if str(di.id)==str(lo.id):
					var ratio: float=float(lo.w)/((float(di.w)+float(di.d))*float(ref.px_por_metro))
					check(ratio>=0.6 and ratio<=1.1,"interior %s/%s: largura %.0f px = %.2f da pegada (faixa 0,6 a 1,1)" % [rid,str(lo.id),float(lo.w),ratio])
	print("M09_ESCALA ",JSON.stringify({"failures":failures.size(),"medidas":report}))
	if failures.is_empty():
		print("M09_ESCALA_OK")
	else:
		for f in failures:
			print("  - ",f)
	quit(0 if failures.is_empty() else 1)
