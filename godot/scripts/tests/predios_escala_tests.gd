extends SceneTree
## Issue #3 (M18): GATE permanente de escala e harmonização de TODAS as construções. Mede a arte efetivamente usada (caixa dos pixels opacos) contra a régua
## godot/design/regua_predios_m18.json, confere pegada/porta/sala, relações entre construções, variantes de reforma e paleta. Falha se qualquer arte/estado usado faltar na régua
## ou a referência não existir. A parte "cena real" (fatias efetivamente renderizadas, escala de transformação global, colisão do pé) roda em `-- --campaign --predios` (field_capture.run_predios).
## NEGATIVOS: miniatura, gigante, proporção distorcida, transparência/margem enganosa, pixels soltos, referência ausente, variante fora da régua, escala de render, paleta estridente,
## pegada/porta/sala incoerentes, hierarquia de função quebrada. Imprime M18_PREDIOS_REGUA_OK.
const Reg=preload("res://scripts/sim/predios_regua.gd")
var fails: int=0
var regua: Dictionary={}

func check(ok: bool,msg: String) -> void:
	if not ok:
		fails+=1
		print("FALHA: ",msg)

func _tem(lista: Array,trecho: String) -> bool:
	for s in lista:
		if str(s).contains(trecho):
			return true
	return false

func _caixa(w: int,h: int,cw: int,ch: int,cor: Color,ox: int=-1,oy: int=-1) -> Image:
	var im: Image=Image.create(cw,ch,false,Image.FORMAT_RGBA8)
	var x0: int=(cw-w)/2 if ox<0 else ox
	var y0: int=(ch-h)/2 if oy<0 else oy
	for y in range(y0,y0+h):
		for x in range(x0,x0+w):
			im.set_pixel(x,y,cor)
	return im

func _initialize() -> void:
	regua=Reg.carregar()
	check(not regua.is_empty() and int(regua.altura_heroi_px)==36 and absf(float(regua.px_por_metro)-20.6)<0.001,"régua carregada com herói 36 px e 20,6 px/m")
	var field: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/field.json"))
	var inter: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://data/interior_layout.json")).rooms
	var m06: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://design/interiores_m06.json"))["cômodos"]
	var pov: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://design/interiores_povoado_m18.json")).salas
	var estados: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://design/estados_visuais_m06.json")).estruturas
	var lotes: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://design/povoado_planta_m17.json")).lotes
	# ---- 1. cobertura: todo estado de reforma e todo lote do povoado usado no jogo está na régua (variante nova fora da régua não passa em silêncio)
	var por_arte: Dictionary={}
	for e in regua.predios:
		por_arte[str(e.arte)]=e
	var n_estados: int=0
	for id in estados:
		for st in estados[id]:
			var d: Dictionary=estados[id][st]
			if d.has("sprite"):
				n_estados+=1
				check(por_arte.has(str(d.sprite)),"estado %s/%s (%s) sem entrada na régua das construções" % [id,st,d.sprite])
	check(n_estados>=8,"os 8 estados de reforma com arte (casa 2, celeiro 2, galinheiro 2, depósito 2) estão mapeados (%d)" % n_estados)
	for k in lotes:
		var arte: String="res://data/world_art/x_%s.png" % lotes[k].arte
		check(por_arte.has(arte),"lote %s (%s) sem entrada na régua" % [k,lotes[k].arte])
	# ---- 2. medidas reais de cada arte efetivamente usada
	var medidas: Dictionary={}
	var todos: Array=[]
	for e in regua.predios:
		var chave: String=str(e.chave)
		var im: Image=Reg.carregar_imagem(str(e.arte))
		var m: Dictionary=Reg.medir(im) if im!=null else {}
		medidas[chave]=m
		var def: Array=Reg.avaliar_arte(chave,str(e.classe),m,regua)
		for s in def:
			check(false,"[%s] %s" % ["real",s])
		todos.append(chave)
		if not e.has("sala"):
			continue
		var sala: String=str(e.sala)
		var origem: Vector2=Vector2.INF
		var cantos: Array=[]
		var vao: float=-1.0
		if m4_prop(sala):
			var b: Dictionary={}
			for x in field.buildings:
				if str(x.id)==sala:
					b=x
			cantos=b.corners
			if sala=="casa" or sala=="celeiro":
				var org: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art_pixellab/construcoes/%s/origem.json" % sala))
				origem=Vector2(float(org.x0),float(org.y0))
			else:
				for sp in field.sprites:
					if str(sp.get("room",""))==sala and not bool(sp.get("open",true)):
						origem=Vector2(float(sp.left),float(sp.top))
			var r: Dictionary=inter[sala]
			var pa: Vector2=Vector2(float(r.door.a[0]),float(r.door.a[1]))
			var pb: Vector2=Vector2(float(r.door.b[0]),float(r.door.b[1]))
			vao=pa.distance_to(pb)
			var gd: Array=Reg.avaliar_geometria(chave,m,origem,cantos,pa,pb,float(m06[sala].largura_m),float(m06[sala].profundidade_m),regua)
			for s in gd:
				check(false,"[real] %s" % s)
		else:
			var pr: Dictionary=pov[sala]
			vao=(float(pr.porta.s1)-float(pr.porta.s0))*float(regua.px_por_metro)
		for s in Reg.avaliar_porta(chave,str(e.classe),vao,regua):
			check(false,"[real] %s" % s)
	# ---- 3. relações de função e variantes de reforma
	var larg: Dictionary={"casa":medidas["casa/habitavel"].get("bw",0),"celeiro":medidas["celeiro/interditado"].get("bw",0),"galinheiro":medidas["galinheiro/reparado"].get("bw",0),"deposito":medidas["deposito/reparado"].get("bw",0)}
	for s in Reg.avaliar_relacoes(larg,regua):
		check(false,"[real] %s" % s)
	for p in ["casa","celeiro","galinheiro","deposito"]:
		var ms: Array=[]
		for e in regua.predios:
			if str(e.chave).begins_with(p+"/"):
				ms.append(medidas[str(e.chave)])
		for s in Reg.avaliar_variantes(p,ms,regua):
			check(false,"[real] %s" % s)
	_negativos()
	if fails==0:
		print("M18_PREDIOS_REGUA_OK ",todos.size()," artes medidas")
	else:
		print("M18_PREDIOS_REGUA_FALHOU ",fails)
	quit(1 if fails>0 else 0)

func m4_prop(sala: String) -> bool:
	return sala in ["casa","celeiro","galinheiro","deposito"]

## Fixtures negativos e positivos sintéticos: provam que o gate PEGA os defeitos (e não reprova um prédio correto).
func _negativos() -> void:
	var ok_cor: Color=Color(0.42,0.33,0.24,1)
	var bom: Dictionary=Reg.medir(_caixa(128,116,128,116,ok_cor))
	check(Reg.avaliar_arte("fixture/correto","anexo_pequeno",bom,regua).is_empty(),"fixture correta (128x116 marrom fosco) passa: %s" % str(Reg.avaliar_arte("fixture/correto","anexo_pequeno",bom,regua)))
	var mini: Array=Reg.avaliar_arte("fixture/miniatura","anexo_pequeno",Reg.medir(_caixa(84,76,84,76,ok_cor)),regua)
	check(_tem(mini,"largura") and _tem(mini,"altura"),"miniatura 84x76 (2,3 H) reprovada")
	var gig: Array=Reg.avaliar_arte("fixture/gigante","anexo_pequeno",Reg.medir(_caixa(220,200,220,200,ok_cor)),regua)
	check(_tem(gig,"largura") and _tem(gig,"altura"),"gigante 220x200 reprovado")
	var dist: Array=Reg.avaliar_arte("fixture/distorcida","anexo_pequeno",Reg.medir(_caixa(128,70,128,70,ok_cor)),regua)
	check(_tem(dist,"proporção") or _tem(dist,"altura"),"proporção distorcida 128x70 reprovada")
	var larga: Array=Reg.avaliar_arte("fixture/esticada","anexo_pequeno",Reg.medir(_caixa(160,116,160,116,ok_cor)),regua)
	check(_tem(larga,"largura") or _tem(larga,"proporção"),"arte esticada 160x116 reprovada")
	# transparência/margem enganosa: canvas nominal 256x232 com o prédio miniatura no centro; e canvas certo com caixa pequena
	var pad: Array=Reg.avaliar_arte("fixture/margem","anexo_pequeno",Reg.medir(_caixa(128,116,256,232,ok_cor)),regua)
	check(_tem(pad,"canvas"),"margem transparente enganosa (caixa 25% do canvas) reprovada")
	var pad2: Array=Reg.avaliar_arte("fixture/canvas_certo_caixa_pequena","anexo_pequeno",Reg.medir(_caixa(60,50,128,116,ok_cor)),regua)
	check(_tem(pad2,"largura"),"canvas nominal 128x116 mas caixa 60x50 reprovada (mede a caixa, não o canvas)")
	# pixels soltos nos cantos formam a "caixa" sem preencher
	var solto: Image=_caixa(30,30,128,116,ok_cor)
	solto.set_pixel(0,0,ok_cor)
	solto.set_pixel(127,115,ok_cor)
	var sol: Array=Reg.avaliar_arte("fixture/pixels_soltos","anexo_pequeno",Reg.medir(solto),regua)
	check(_tem(sol,"preenchimento"),"pixels soltos nos cantos reprovados por preenchimento")
	# referência ausente / vazia
	check(_tem(Reg.avaliar_arte("fixture/ausente","anexo_pequeno",{},regua),"ausente"),"referência ausente reprovada (não pulada)")
	check(_tem(Reg.avaliar_arte("fixture/vazia","anexo_pequeno",Reg.medir(Image.create(128,116,false,Image.FORMAT_RGBA8)),regua),"transparente"),"arte totalmente transparente reprovada")
	check(Reg.carregar_imagem("res://art_pixellab/construcoes/nao_existe/x.png")==null,"carregar_imagem de arquivo inexistente devolve nulo (vira defeito, não exceção)")
	check(_tem(Reg.avaliar_arte("fixture/classe","classe_que_nao_existe",bom,regua),"classe"),"classe inexistente reprovada")
	# escala de render por transformação (ampliar baixa resolução)
	check(_tem(Reg.avaliar_arte("fixture/escala2x","anexo_pequeno",bom,regua,2.0),"escala de render"),"arte ampliada 2x por transformação reprovada")
	check(_tem(Reg.avaliar_arte("fixture/escala_meia","anexo_pequeno",bom,regua,0.5),"escala de render"),"arte reduzida por transformação reprovada")
	# paleta estridente (vermelho vivo brilhante) sem aprovação visual
	var vivo: Array=Reg.avaliar_arte("fixture/estridente","anexo_pequeno",Reg.medir(_caixa(128,116,128,116,Color(0.95,0.15,0.1,1))),regua)
	check(_tem(vivo,"paleta"),"paleta estridente reprovada")
	var laranja: Array=Reg.avaliar_arte("fixture/laranja","anexo_pequeno",Reg.medir(_caixa(128,116,128,116,Color(0.85,0.55,0.30,1))),regua)
	check(_tem(laranja,"paleta"),"telhado laranja saturado (S 0,65 V 0,85) reprovado")
	# variante fora da régua: reparado 128 px com ruína de 84 px
	var v: Array=[Reg.medir(_caixa(128,116,128,116,ok_cor)),Reg.medir(_caixa(84,76,84,76,ok_cor))]
	check(_tem(Reg.avaliar_variantes("fixture/galinheiro",v,regua),"variantes"),"variante de reforma com tamanho diferente reprovada")
	# geometria: pegada, âncora, vão e sala
	var cantos: Array=[[1200.0,308.0],[1271.5,331.0],[1325.0,293.0],[1253.0,271.5]]
	var org: Vector2=Vector2(1198.5,215.0)
	var m_ok: Dictionary=Reg.medir(_caixa(128,116,128,116,ok_cor))
	var pa: Vector2=Vector2(1245.0,319.0)
	var pb: Vector2=Vector2(1267.0,327.0)
	var geo_ok: Array=Reg.avaliar_geometria("fixture/geo_ok",m_ok,org,cantos,pa,pb,3.6,3.1,regua)
	check(geo_ok.is_empty(),"geometria coerente passa: %s" % str(geo_ok))
	var pequena: Dictionary=Reg.medir(_caixa(84,76,84,76,ok_cor))
	check(_tem(Reg.avaliar_geometria("fixture/geo_mini",pequena,org,cantos,pa,pb,3.6,3.1,regua),"pegada"),"arte miniatura sobre pegada grande reprovada")
	check(_tem(Reg.avaliar_geometria("fixture/geo_desloc",m_ok,org+Vector2(40,0),cantos,pa,pb,3.6,3.1,regua),"sobra lateral"),"arte deslocada da pegada reprovada")
	check(_tem(Reg.avaliar_geometria("fixture/geo_ancora",m_ok,org+Vector2(0,30),cantos,pa,pb,3.6,3.1,regua),"âncora"),"âncora (pé) errada reprovada")
	check(_tem(Reg.avaliar_geometria("fixture/geo_porta",m_ok,org,cantos,Vector2(1255,324),Vector2(1265,328),3.6,3.1,regua),"vão da porta"),"vão de porta estreito reprovado")
	check(_tem(Reg.avaliar_geometria("fixture/geo_sala",m_ok,org,cantos,pa,pb,2.0,1.6,regua),"sala"),"sala em metros incoerente com a pegada reprovada")
	check(_tem(Reg.avaliar_geometria("fixture/geo_semmedida",{},org,cantos,pa,pb,3.6,3.1,regua),"sem medidas"),"geometria sem medida da arte reprovada")
	check(_tem(Reg.avaliar_porta("fixture/porta_h","anexo_pequeno",15.0,regua),"vão da porta"),"porta de 15 px (0,42 H) reprovada")
	check(Reg.avaliar_porta("fixture/porta_ok","anexo_pequeno",26.0,regua).is_empty(),"porta de 26 px (0,72 H) aprovada")
	# hierarquia de função
	check(_tem(Reg.avaliar_relacoes({"galinheiro":84,"casa":210,"deposito":144,"celeiro":235},regua),"anexo_pequeno_vs_moradia"),"galinheiro 40% da casa reprovado")
	check(Reg.avaliar_relacoes({"galinheiro":128,"casa":210,"deposito":144,"celeiro":235},regua).is_empty(),"hierarquia correta (128/144/210/235) passa")
	check(_tem(Reg.avaliar_relacoes({"galinheiro":128,"casa":210},regua),"não medida"),"relação sem referência reprovada (não pulada)")
