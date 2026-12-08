extends RefCounted
## Issue #3 (M18): régua e GATE permanente de escala/harmonização das construções. Lógica pura (sem cena): mede a arte EFETIVA (caixa dos pixels opacos, nunca o canvas nominal)
## e confere classe da régua (godot/design/regua_predios_m18.json), pegada/porta/sala (propriedade), relações entre construções e paleta.
## Toda função devolve uma lista de defeitos (String); lista vazia = aprovado. Arte ausente/ilegível é DEFEITO (nunca "pulado").
const REGUA_PATH="res://design/regua_predios_m18.json"
const ALFA=0.5

static func carregar() -> Dictionary:
	var txt: String=FileAccess.get_file_as_string(REGUA_PATH)
	var d: Variant=JSON.parse_string(txt)
	return d if d is Dictionary else {}

static func carregar_imagem(path: String) -> Image:
	if not FileAccess.file_exists(path):
		return null
	var im: Image=Image.load_from_file(ProjectSettings.globalize_path(path))
	if im==null or im.is_empty():
		return null
	im.convert(Image.FORMAT_RGBA8)
	return im

## Medidas da arte: canvas, caixa opaca (alfa >= 0,5), preenchimento da caixa, fração do canvas ocupada, S/V médios e fração "brilhante" (S>0,65 e V>0,70).
static func medir(img: Image) -> Dictionary:
	var w: int=img.get_width()
	var h: int=img.get_height()
	var x0: int=w
	var y0: int=h
	var x1: int=-1
	var y1: int=-1
	var n: int=0
	var s_sum: float=0.0
	var v_sum: float=0.0
	var loud: int=0
	for y in range(h):
		for x in range(w):
			var c: Color=img.get_pixel(x,y)
			if c.a<ALFA:
				continue
			n+=1
			x0=mini(x0,x)
			y0=mini(y0,y)
			x1=maxi(x1,x)
			y1=maxi(y1,y)
			var mx: float=maxf(c.r,maxf(c.g,c.b))
			var mn: float=minf(c.r,minf(c.g,c.b))
			var s: float=0.0 if mx<=0.0 else (mx-mn)/mx
			s_sum+=s
			v_sum+=mx
			if s>0.65 and mx>0.70:
				loud+=1
	if n==0:
		return {"vazia":true,"canvas":Vector2i(w,h)}
	var bw: int=x1-x0+1
	var bh: int=y1-y0+1
	return {"vazia":false,"canvas":Vector2i(w,h),"x0":x0,"y0":y0,"x1":x1+1,"y1":y1+1,"bw":bw,"bh":bh,"opacos":n,
		"preench":float(n)/float(bw*bh),"caixa_no_canvas":float(bw*bh)/float(w*h),"s":s_sum/float(n),"v":v_sum/float(n),"brilhante":float(loud)/float(n)}

static func _fora(v: float,faixa: Array) -> bool:
	return v<float(faixa[0])-1e-6 or v>float(faixa[1])+1e-6

## Arte x classe da régua (tamanho em alturas do herói, aspecto, preenchimento, enchimento do canvas, escala de render) + paleta.
static func avaliar_arte(chave: String,classe: String,m: Dictionary,regua: Dictionary,escala_render: float=1.0) -> Array:
	var out: Array=[]
	if m.is_empty() or bool(m.get("vazia",true)):
		return ["%s: arte ausente, ilegível ou totalmente transparente (não verificado não é aprovado)" % chave]
	if not regua.classes.has(classe):
		return ["%s: classe '%s' inexistente na régua" % [chave,classe]]
	var cl: Dictionary=regua.classes[classe]
	var H: float=float(regua.altura_heroi_px)
	var wh: float=float(m.bw)/H
	var hh: float=float(m.bh)/H
	if _fora(wh,cl.w_h):
		out.append("%s: largura %.2f H (%d px) fora da faixa %.2f-%.2f H da classe %s (miniatura ou gigante)" % [chave,wh,m.bw,cl.w_h[0],cl.w_h[1],classe])
	if _fora(hh,cl.alt_h):
		out.append("%s: altura %.2f H (%d px) fora da faixa %.2f-%.2f H da classe %s" % [chave,hh,m.bh,cl.alt_h[0],cl.alt_h[1],classe])
	var asp: float=float(m.bw)/float(m.bh)
	if _fora(asp,cl.aspecto):
		out.append("%s: proporção largura/altura %.2f fora de %.2f-%.2f (arte distorcida)" % [chave,asp,cl.aspecto[0],cl.aspecto[1]])
	var ae: Dictionary=regua.arte_efetiva
	if float(m.preench)<float(ae.preenchimento_caixa_min):
		out.append("%s: preenchimento da caixa %.2f < %.2f (transparência enganosa: pixels soltos formam a caixa)" % [chave,m.preench,ae.preenchimento_caixa_min])
	if float(m.caixa_no_canvas)<float(ae.caixa_no_canvas_min):
		out.append("%s: a caixa opaca ocupa só %.2f do canvas (< %.2f): preenchimento/margem transparente maquia o tamanho" % [chave,m.caixa_no_canvas,ae.caixa_no_canvas_min])
	if absf(escala_render-float(ae.escala_render))>1e-4:
		out.append("%s: escala de render %.3f != 1,0 (arte de baixa resolução ampliada ou reduzida por transformação)" % [chave,escala_render])
	var pal: Dictionary=regua.paleta
	var aprov: Dictionary=regua.aprovacao_visual
	var sat_ok: bool=not _fora(float(m.s),pal.s_media)
	var val_ok: bool=not _fora(float(m.v),pal.v_media)
	var loud_ok: bool=float(m.brilhante)<=float(pal.brilhante_max)+1e-6
	if not (sat_ok and val_ok and loud_ok) and not aprov.has(chave):
		out.append("%s: paleta fora da família da fazenda (S %.2f faixa %.2f-%.2f; V %.2f faixa %.2f-%.2f; brilhante %.3f <= %.2f) sem aprovação visual registrada" % [chave,m.s,pal.s_media[0],pal.s_media[1],m.v,pal.v_media[0],pal.v_media[1],m.brilhante,pal.brilhante_max])
	return out

## Geometria da propriedade: pegada (cantos A oeste, B sul, C leste, D norte), origem da arte, sala (porta, medidas em metros).
static func avaliar_geometria(chave: String,m: Dictionary,origem: Vector2,cantos: Array,porta_a: Vector2,porta_b: Vector2,largura_m: float,prof_m: float,regua: Dictionary) -> Array:
	var out: Array=[]
	if m.is_empty() or bool(m.get("vazia",true)):
		return ["%s: sem medidas da arte para conferir a pegada" % chave]
	var g: Dictionary=regua.geometria_propriedade
	var A: Vector2=Vector2(float(cantos[0][0]),float(cantos[0][1]))
	var B: Vector2=Vector2(float(cantos[1][0]),float(cantos[1][1]))
	var C: Vector2=Vector2(float(cantos[2][0]),float(cantos[2][1]))
	var D: Vector2=Vector2(float(cantos[3][0]),float(cantos[3][1]))
	var larg_pegada: float=maxf(maxf(A.x,B.x),maxf(C.x,D.x))-minf(minf(A.x,B.x),minf(C.x,D.x))
	var razao: float=float(m.bw)/larg_pegada
	if _fora(razao,g.razao_arte_pegada):
		out.append("%s: arte %d px / pegada %.0f px = %.2f fora de %.2f-%.2f (volume visual não corresponde à pegada física)" % [chave,m.bw,larg_pegada,razao,g.razao_arte_pegada[0],g.razao_arte_pegada[1]])
	var esq: float=minf(minf(A.x,B.x),minf(C.x,D.x))-(origem.x+float(m.x0))
	var dir: float=(origem.x+float(m.x1))-maxf(maxf(A.x,B.x),maxf(C.x,D.x))
	if _fora(esq,g.sobra_lateral_px) or _fora(dir,g.sobra_lateral_px):
		out.append("%s: sobra lateral da arte sobre a pegada esq %.1f / dir %.1f px fora de %d..%d (arte deslocada da pegada)" % [chave,esq,dir,g.sobra_lateral_px[0],g.sobra_lateral_px[1]])
	var pe: float=(origem.y+float(m.y1))-B.y
	if _fora(pe,g.pe_arte_menos_canto_sul_px):
		out.append("%s: pé da arte %.1f px do canto sul fora de %d..%d (âncora errada)" % [chave,pe,g.pe_arte_menos_canto_sul_px[0],g.pe_arte_menos_canto_sul_px[1]])
	var ab: float=A.distance_to(B)
	var ad: float=A.distance_to(D)
	var ppm_f: float=ab/largura_m
	var ppm_p: float=ad/prof_m
	if _fora(ppm_f,g.px_por_metro_sala) or _fora(ppm_p,g.px_por_metro_sala):
		out.append("%s: sala %.1fx%.1f m não bate com a pegada (%.1f / %.1f px/m, esperado %.1f-%.1f)" % [chave,largura_m,prof_m,ppm_f,ppm_p,g.px_por_metro_sala[0],g.px_por_metro_sala[1]])
	var vao: float=porta_a.distance_to(porta_b)
	if vao<float(g.porta_vao_min_px)-1e-6:
		out.append("%s: vão da porta %.1f px < %d px (herói não entra com folga)" % [chave,vao,g.porta_vao_min_px])
	# o vão tem de cair dentro da frente da arte
	var xa: float=minf(porta_a.x,porta_b.x)
	var xb: float=maxf(porta_a.x,porta_b.x)
	if xa<origem.x+float(m.x0) or xb>origem.x+float(m.x1):
		out.append("%s: vão da porta fora da largura da arte" % chave)
	return out

## Faixa de porta em alturas do herói (propriedade e povoado).
static func avaliar_porta(chave: String,classe: String,vao_px: float,regua: Dictionary) -> Array:
	var cl: Dictionary=regua.classes.get(classe,{})
	if not cl.has("porta_h"):
		return []
	var ph: float=vao_px/float(regua.altura_heroi_px)
	if _fora(ph,cl.porta_h):
		return ["%s: vão da porta %.2f H (%.1f px) fora de %.2f-%.2f H" % [chave,ph,vao_px,cl.porta_h[0],cl.porta_h[1]]]
	return []

## Relações entre construções (hierarquia de função: anexo < moradia <= celeiro; galinheiro < depósito) pela largura efetiva entre estados de referência.
static func avaliar_relacoes(larguras: Dictionary,regua: Dictionary) -> Array:
	var out: Array=[]
	for r in regua.relacoes:
		var a: String=str(r.menor)
		var b: String=str(r.maior)
		if not larguras.has(a) or not larguras.has(b):
			out.append("relação %s: largura de '%s' ou '%s' não medida (referência ausente)" % [r.id,a,b])
			continue
		var raz: float=float(larguras[a])/float(larguras[b])
		if _fora(raz,r.razao_larg):
			out.append("relação %s: %s/%s = %.2f fora de %.2f-%.2f (hierarquia de função quebrada)" % [r.id,a,b,raz,r.razao_larg[0],r.razao_larg[1]])
	return out

## Variantes de reforma do mesmo prédio devem manter largura/canvas coerentes (nenhum estado pode ser miniatura ou gigante em relação aos irmãos).
static func avaliar_variantes(predio: String,medidas: Array,regua: Dictionary) -> Array:
	var out: Array=[]
	if medidas.size()<2:
		return out
	var lo: float=1e9
	var hi: float=0.0
	for m in medidas:
		lo=minf(lo,float(m.bw))
		hi=maxf(hi,float(m.bw))
	var dif: float=(hi-lo)/hi
	if dif>float(regua.geometria_propriedade.variantes_largura_max_dif)+1e-6:
		out.append("%s: variantes de reforma com larguras %d-%d px (dif %.2f > %.2f)" % [predio,int(lo),int(hi),dif,regua.geometria_propriedade.variantes_largura_max_dif])
	return out
