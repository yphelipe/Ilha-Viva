extends SceneTree
## M18 bloqueador "deformacoes nos novos corpos": invariantes do pacote REAL (hero_anim.json + hero_layers.json) lidas pelo motor.
## Por corpo novo: altura util igual entre frente/lado/costas (<=1 px), pes ancorados no centro dos pes (<=1.5 px), escala por direcao registrada,
## e chapeu proprio por corpo (sprite + posicao para TODOS os quadros, dentro do quadro). NEGATIVOS: fixtures com defeito devem reprovar o verificador.
var fails: int=0

func check(ok: bool,msg: String) -> void:
	if not ok:
		fails+=1
		push_error("FALHA: "+msg)

func _bbox(img: Image) -> Rect2i:
	return img.get_used_rect()

## violacoes de um corpo: dir -> {h, base, ax, feet_cx}
func verificar(m: Dictionary) -> Array:
	var v: Array=[]
	var hs: Array=[]
	for d in m:
		hs.append(int(m[d].h))
		if absf(float(m[d].feet_cx)-float(m[d].ax))>1.5:
			v.append("pivo dos pes %s" % d)
	if hs.max()-hs.min()>1:
		v.append("altura entre direcoes %s" % str(hs))
	return v

func _initialize() -> void:
	var ha=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_anim.json"))
	var hl=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_layers.json"))
	check(ha is Dictionary and hl is Dictionary,"pacotes carregados")
	var novos: Array=[]
	for k in ha.bodies:
		if k!="masc" and k!="fem":
			novos.append(k)
	check(novos.size()==4,"4 corpos novos no pacote")
	for k in novos:
		var b: Dictionary=ha.bodies[k]
		check(b.has("scale_dir") and b.scale_dir.has("south") and b.scale_dir.has("north") and b.scale_dir.has("east"),k+": escala por direcao registrada")
		var m: Dictionary={}
		for d in ["down","right","up"]:
			var f: Dictionary=b.atlas.walk[d][0]
			var t=load("res://data/"+b.images[f.id])
			var img: Image=t.get_image()
			var r: Rect2i=_bbox(img)
			# centro dos pes: 15% inferiores da figura
			var n: int=0
			var sx: float=0.0
			var y0: int=r.end.y-1-maxi(2,int(round(r.size.y*0.15)))
			for y in range(maxi(y0,r.position.y),r.end.y):
				for x in range(img.get_width()):
					if img.get_pixel(x,y).a>=0.5:
						sx+=x+0.5
						n+=1
			m[d]={"h":r.size.y,"ax":float(f.ax),"feet_cx":sx/maxf(n,1)}
		check(verificar(m).is_empty(),k+": "+str(verificar(m))+" "+str(m))
		# negativos controlados sobre o corpo real
		var bad: Dictionary=m.duplicate(true)
		bad.up.h=int(bad.up.h)+3
		check(not verificar(bad).is_empty(),k+": fixture de altura deveria reprovar")
		bad=m.duplicate(true)
		bad.down.ax=float(bad.down.ax)+4.0
		check(not verificar(bad).is_empty(),k+": fixture de pivo deveria reprovar")
		# chapeus
		for hid in hl.hats:
			var h: Dictionary=hl.hats[hid]
			check(h.has("sprites_corpo") and h.sprites_corpo.has(k),"%s/%s: sprite de chapeu proprio do corpo" % [hid,k])
			check(h.pos.has(k),"%s/%s: posicoes do chapeu" % [hid,k])
			if not (h.has("sprites_corpo") and h.pos.has(k)):
				continue
			var faltam: int=0
			var fora: int=0
			for act in b.atlas:
				for d in b.atlas[act]:
					var v: String={"down":"south","up":"north","left":"west","right":"east"}[d]
					for f in b.atlas[act][d]:
						if not h.pos[k].has(f.id):
							faltam+=1
							continue
						var sp: Dictionary=h.sprites_corpo[k][v]
						var px: float=float(f.ax)+float(h.pos[k][f.id][0])
						var py: float=float(f.ay)+float(h.pos[k][f.id][1])
						if px<-2.0 or py<-2.0 or px+float(sp.w)>float(f.w)+2.0:
							fora+=1
			check(faltam==0,"%s/%s: %d quadros sem posicao de chapeu" % [hid,k,faltam])
			check(fora==0,"%s/%s: %d quadros com o chapeu fora do canvas" % [hid,k,fora])
			check(h.has("ajuste_vertical") and h.ajuste_vertical.has(k) and absf(float(h.ajuste_vertical[k].rosto_coberto)-float(h.ajuste_vertical[k].rosto_coberto_masc))<=0.12,"%s/%s: rosto coberto como no masculino aprovado" % [hid,k])
	if fails==0:
		print("M18_CORPOS_CONSISTENCIA_OK novos=%d" % novos.size())
	quit(1 if fails>0 else 0)
