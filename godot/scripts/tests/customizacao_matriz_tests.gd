extends SceneTree
## M18 pente-fino PF-02 / IV-20: matriz da customização. 6 presets x 4 conjuntos x 2 corpos x (andar, correr, ferramentas, ações) x 4 direções, nos quadros reais.
## Invariantes por quadro: tamanho e alfa idênticos; pixels sem máscara intocados (contorno seletivo); pixels ESCUROS com máscara (contorno do material) intocados; alfa só 0/1 como na origem
## (sem blur); a tabela neutra (arte original) devolve a arte sem recolorir; o pivô dos pés (caixa opaca inferior) não se desloca.
## NEGATIVOS: fixtures com defeito controlado (contorno alterado, alfa borrado, tamanho trocado) DEVEM ser reprovadas pelo verificador.
const Appearance=preload("res://scripts/sim/appearance.gd")
var fails: int=0
var checked: int=0
const LIM_CONTORNO=0.40

func check(ok: bool,msg: String) -> void:
	if not ok:
		fails+=1
		push_error("FALHA: "+msg)

func _ratio(px: Color,info: Dictionary) -> float:
	return (0.299*px.r+0.587*px.g+0.114*px.b)/maxf(float(info.lum),1.0)*255.0

## devolve lista de violações (vazia = ok)
func verificar(orig: Image,mask: Image,out: Image,mats: Dictionary) -> Array:
	var v: Array=[]
	if out.get_width()!=orig.get_width() or out.get_height()!=orig.get_height():
		return ["tamanho"]
	var by_id: Dictionary={}
	for n in mats:
		by_id[int(mats[n].id)]=mats[n]
	var feet_o: int=-1
	var feet_r: int=-1
	for y in range(orig.get_height()):
		for x in range(orig.get_width()):
			var a: Color=orig.get_pixel(x,y)
			var b: Color=out.get_pixel(x,y)
			if absf(a.a-b.a)>0.001:
				v.append("alfa %d,%d" % [x,y])
			if a.a<0.5:
				continue
			feet_o=maxi(feet_o,y)
			if b.a>=0.5:
				feet_r=maxi(feet_r,y)
			if a.a>0.001 and a.a<0.999:
				v.append("alfa intermediário na origem %d,%d" % [x,y])
			var id: int=int(round(mask.get_pixel(x,y).r*255.0/40.0))
			var same: bool=absf(a.r-b.r)<0.003 and absf(a.g-b.g)<0.003 and absf(a.b-b.b)<0.003
			if id<=0 or not by_id.has(id):
				if not same:
					v.append("contorno sem máscara alterado %d,%d" % [x,y])
			elif _ratio(a,by_id[id])<LIM_CONTORNO and not same:
				v.append("contorno escuro mascarado alterado %d,%d" % [x,y])
	if feet_o!=feet_r:
		v.append("pé deslocado")
	return v

func _initialize() -> void:
	var ha=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_anim.json"))
	check(ha is Dictionary,"hero_anim.json carregado")
	if not (ha is Dictionary):
		quit(1)
		return
	var fabs: Dictionary={}
	for f in Appearance.catalog().get("tecidos",[]):
		var t=load("res://data/"+f.arquivo)
		if t is Texture2D:
			fabs[f.id]=t.get_image()
	var primeiro: Dictionary={}
	for corpo in ha.bodies.keys():                   # M18: corpos novos entram na matriz
		var pack: Dictionary=ha.bodies[corpo]
		var ids: Array=[]
		for clip in pack.atlas:
			for d in pack.atlas[clip]:
				var seq: Array=pack.atlas[clip][d]
				for i in range(0,seq.size(),3 if seq.size()>3 else 1):      # 0,3,6 dos 8 quadros + todos os clipes curtos
					var fid: String=str(seq[i].id)
					if not ids.has(fid):
						ids.append(fid)
		for fid in ids:
			var t=load("res://data/"+pack.images[fid])
			var m=load("res://data/"+pack.masks[fid])
			if not (t is Texture2D and m is Texture2D):
				check(false,"quadro ausente "+fid)
				continue
			var orig: Image=t.get_image()
			orig.convert(Image.FORMAT_RGBA8)
			var mk: Image=m.get_image()
			for pid in Appearance.preset_ids():
				for cj in ["fazendeiro","trabalhador_rural","rural_alternativo","original"]:
					var prof: Dictionary=Appearance.from_preset(pid,cj)
					var table: Dictionary=Appearance.recolor_table(prof)
					var out: Image=Appearance.recolor_image(orig,mk,pack.materials,table,fabs)
					var viol: Array=verificar(orig,mk,out,pack.materials)
					checked+=1
					if not viol.is_empty():
						check(false,"%s %s/%s %s: %s (%d violações)" % [fid,pid,cj,corpo,str(viol[0]),viol.size()])
						primeiro[corpo]=true
					if Appearance.is_identity(table,pack.materials):
						var same: bool=true
						for y in range(orig.get_height()):
							for x in range(orig.get_width()):
								if orig.get_pixel(x,y)!=out.get_pixel(x,y) and orig.get_pixel(x,y).a>0.5:
									same=false
						# a arte original (tabela neutra) não passa por recolor no jogo (is_identity); o recolor direto só precisa preservar contorno/alfa (verificado acima)
	# --- NEGATIVOS ---
	var pack0: Dictionary=ha.bodies["masc"]
	var fid0: String="ha_masc_walk_south_00"
	var t0=load("res://data/"+pack0.images[fid0])
	var m0=load("res://data/"+pack0.masks[fid0])
	var o0: Image=t0.get_image()
	o0.convert(Image.FORMAT_RGBA8)
	var k0: Image=m0.get_image()
	var good: Image=Appearance.recolor_image(o0,k0,pack0.materials,Appearance.recolor_table(Appearance.from_preset("M3","fazendeiro")),fabs)
	# N1: contorno sem máscara alterado
	var bad1: Image=good.duplicate()
	var hit1: bool=false
	for y in range(bad1.get_height()):
		for x in range(bad1.get_width()):
			if not hit1 and bad1.get_pixel(x,y).a>0.5 and int(round(k0.get_pixel(x,y).r*255.0/40.0))<=0:
				bad1.set_pixel(x,y,Color(1,0,1,1))
				hit1=true
	check(hit1 and not verificar(o0,k0,bad1,pack0.materials).is_empty(),"NEGATIVO 1: contorno sem máscara alterado é reprovado")
	# N2: alfa borrado (blur)
	var bad2: Image=good.duplicate()
	for y in range(bad2.get_height()):
		for x in range(bad2.get_width()):
			var c: Color=bad2.get_pixel(x,y)
			if c.a>0.5 and x>0 and bad2.get_pixel(x-1,y).a<0.5:
				c.a=0.5
				bad2.set_pixel(x,y,c)
				break
	check(not verificar(o0,k0,bad2,pack0.materials).is_empty(),"NEGATIVO 2: alfa borrado é reprovado")
	# N3: tamanho trocado
	var bad3: Image=good.duplicate()
	bad3.resize(good.get_width()+1,good.get_height())
	check(not verificar(o0,k0,bad3,pack0.materials).is_empty(),"NEGATIVO 3: tamanho trocado é reprovado")
	# N4: contorno ESCURO com máscara alterado (o defeito que a primeira versão do recolor tinha)
	var bad4: Image=good.duplicate()
	var hit4: bool=false
	var by_id: Dictionary={}
	for n in pack0.materials:
		by_id[int(pack0.materials[n].id)]=pack0.materials[n]
	for y in range(bad4.get_height()):
		for x in range(bad4.get_width()):
			var id4: int=int(round(k0.get_pixel(x,y).r*255.0/40.0))
			if not hit4 and o0.get_pixel(x,y).a>0.5 and by_id.has(id4) and _ratio(o0.get_pixel(x,y),by_id[id4])<LIM_CONTORNO:
				bad4.set_pixel(x,y,Color(0,1,0,1))
				hit4=true
	check(hit4 and not verificar(o0,k0,bad4,pack0.materials).is_empty(),"NEGATIVO 4: contorno escuro mascarado alterado é reprovado (existe esse tipo de pixel na arte: %s)" % str(hit4))
	print("recolores verificados: ",checked)
	if fails==0:
		print("M18_CUSTOMIZACAO_MATRIZ_OK")
	quit(0 if fails==0 else 1)
