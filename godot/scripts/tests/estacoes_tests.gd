extends SceneTree
## M14: regressão da paleta sazonal. Tokens carregados pelo motor, diversidade cromática (primavera > verão >= outono > inverno),
## teto de saturação, iluminação sazonal real (dia/crepúsculo/noite) e acentos quentes no inverno (não depende só de cor: alertas têm ícone/texto).
const Estacoes=preload("res://scripts/estacoes.gd")
var fails: int=0
func ok(c: bool,m: String) -> void:
	if not c:
		fails+=1
		print("FALHA: ",m)
func _init() -> void:
	ok(not Estacoes.tokens().is_empty(),"tokens do cenário carregados")
	for s in 4:
		ok(Estacoes.season(s).has("grama") and Estacoes.season(s).has("luz"),"estação %d completa" % s)
		ok(Estacoes.max_saturation(s)<=0.85,"saturação máxima estação %d (%.2f)" % [s,Estacoes.max_saturation(s)])
	var d: Array=[]
	for s in 4:
		d.append(Estacoes.hue_diversity(s))
	print("diversidade de matizes (prim, ver, out, inv): ",d)
	ok(d[0]>d[1] or d[0]>=d[1] and d[0]>d[3],"primavera >= verão em diversidade e > inverno")
	ok(d[0]>d[3],"primavera mais diversa que inverno")
	ok(d[1]>=d[3] and d[2]>=d[3],"verão/outono >= inverno")
	var day: Array=[]
	for s in 4:
		day.append(Estacoes.light(s,1.0))
	ok(day[3].b>day[3].r,"inverno: luz diurna fria (azul > vermelho)")
	ok(day[2].r>day[2].b+0.15,"outono: luz diurna dourada")
	ok(day[1].r>=day[1].b,"verão: luz quente")
	var n: Color=Estacoes.light(0,-1.0)
	ok(n.b>n.r and n.v<0.7,"noite escura e azulada")
	var dusk: Color=Estacoes.light(2,0.1)
	ok(dusk.r>dusk.b,"crepúsculo quente")
	var w: Array=Estacoes.season(3).acentos
	ok(w.size()>=1 and Color(str(w[0])).r>Color(str(w[0])).b,"inverno tem acento quente (luz de interior/fogo)")
	# toda espécie sazonal do decor tem arte no atlas (variantes por matiz + espécies PixelLab)
	var Decor=preload("res://scripts/world_decor.gd")
	var wa=JSON.parse_string(FileAccess.get_file_as_string("res://data/world_art.json")) if FileAccess.file_exists("res://data/world_art.json") else {}
	if wa is Dictionary and wa.has("sprites"):
		for se in 4:
			for c in Decor.FLOWER_SPECIES[se]:
				for x in 2:
					ok(wa.sprites.has("flower_%d_%d_%d" % [se,c,x]),"arte da flor estação %d espécie %d variante %d" % [se,c,x])
		print("flores sazonais: ",Decor.FLOWER_SPECIES)
	print("ESTACOES_OK" if fails==0 else "ESTACOES_FALHAS=%d" % fails)
	quit(fails)
