extends SceneTree
## M18: retratos de dialogo dos moradores (PixelLab character_to_portrait). godot --headless --path godot -s res://scripts/tests/retratos_tests.gd
const Retratos=preload("res://scripts/retratos.gd")
const Cuts=preload("res://scripts/sim/cutscenes.gd")
const Mor=preload("res://scripts/sim/moradores.gd")
var failures: Array=[]

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func _init() -> void:
	var hashes: Dictionary={}
	for id in ["helena","tobias","clara"]:
		var p: String=Retratos.caminho(id)
		check(p!="","retrato existe para "+id)
		var tx: Texture2D=Retratos.textura("%s Sobrenome • Ofício" % id.capitalize())
		check(tx!=null and tx.get_width()==64 and tx.get_height()==64,"%s: retrato 64x64 pelo nome do falante" % id)
		if tx!=null:
			var im: Image=tx.get_image()
			var opaque: int=0
			for y in range(im.get_height()):
				for x in range(im.get_width()):
					if im.get_pixel(x,y).a>0.5:
						opaque+=1
			check(opaque>=64*64*0.55,"%s: busto preenche o quadro (%d px opacos)" % [id,opaque])
			check(im.get_pixel(0,0).a<0.1,"%s: canto superior esquerdo transparente (sem fundo contaminado)" % id)
			hashes[id]=im.get_data().hex_encode().sha256_text()
	check(hashes.size()==3 and hashes.values().size()==Array(hashes.values()).reduce(func(a,b): return a if b in a else a+[b],[]).size(),"três retratos distintos (identidades não repetidas)")
	# negativos: sem retrato, o diálogo segue só com texto
	for quem in ["Você","Vale do Amieiro","","  ","Helenas Qualquer","Desconhecido Silva"]:
		check(Retratos.textura(quem)==null,"sem retrato para falante '%s'" % quem)
	check(Retratos.caminho("heroi")=="" and Retratos.caminho("")=="","caminho inexistente devolve vazio")

	# --- expressões dinâmicas (adendo M18): 3 moradores x 4 humores x 3 posições de boca ---
	var vistos: Dictionary={}
	for id in ["helena","tobias","clara"]:
		var neutro: String=Retratos.textura("%s X" % id.capitalize()).get_image().get_data().hex_encode().sha256_text()
		var por_humor: Dictionary={}
		for h in Retratos.HUMORES:
			var bocas: Dictionary={}
			for b in Retratos.BOCAS:
				var p: String=Retratos.caminho_expressao(id,h,b)
				check(p!="","expressão %s/%s/%s existe" % [id,h,b])
				var tx: Texture2D=Retratos.textura("%s X" % id.capitalize(),h,b)
				check(tx!=null and tx.get_width()==64 and tx.get_height()==64,"%s/%s/%s: 64x64 (escala do retrato preservada)" % [id,h,b])
				if tx!=null:
					var im: Image=tx.get_image()
					var op: int=0
					for y in range(64):
						for x in range(64):
							if im.get_pixel(x,y).a>0.5:
								op+=1
					check(op>=64*64*0.5,"%s/%s/%s: busto preenche o quadro (%d)" % [id,h,b,op])
					bocas[b]=im.get_data().hex_encode().sha256_text()
			check(bocas.size()==3 and bocas["rest"]!=bocas["open"] and bocas["open"]!=bocas["round"],"%s/%s: boca muda entre repouso, aberta e arredondada" % [id,h])
			por_humor[h]=bocas.get("rest","")
			check(bocas.get("rest","")!=neutro,"%s/%s: expressão difere do retrato neutro" % [id,h])
			check(not vistos.has(bocas.get("rest","")),"%s/%s: expressão única entre moradores/humores" % [id,h])
			vistos[bocas.get("rest","")]=true
		check(Array(por_humor.values()).size()==4,"%s: quatro humores distintos" % id)
	# negativos: humor desconhecido/ vazio cai no neutro; boca inválida cai em repouso; falante sem retrato nunca ganha expressão
	var neutro_h: String=Retratos.textura("Helena D").get_image().get_data().hex_encode().sha256_text()
	for h in ["","raiva","HAPPY","feliz","../x"]:
		check(Retratos.textura("Helena D",h).get_image().get_data().hex_encode().sha256_text()==neutro_h,"humor '%s' sem arte cai no retrato neutro" % h)
		check(Retratos.caminho_expressao("helena",h)=="","caminho_expressao vazio para humor '%s'" % h)
	check(Retratos.caminho_expressao("helena","happy","gritando")==Retratos.caminho_expressao("helena","happy","rest"),"boca inválida cai em repouso")
	check(Retratos.textura("Você","happy")==null and Retratos.textura("Vale do Amieiro","sad")==null,"herói/narrador não ganham retrato por emoção")
	check(Retratos.caminho_expressao("","happy")=="" and Retratos.caminho_expressao("heroi","happy")=="","sem morador, sem expressão")
	check(Retratos.humor_valido("") and Retratos.humor_valido("angry") and not Retratos.humor_valido("furioso"),"humor_valido")
	# animação de boca determinística
	check(Retratos.boca_no_tempo(0.0,2.0)=="open" and Retratos.boca_no_tempo(0.25,2.0)=="round" and Retratos.boca_no_tempo(0.45,2.0)=="open" and Retratos.boca_no_tempo(0.7,2.0)=="rest","ciclo da boca open/round/open/rest")
	check(Retratos.boca_no_tempo(2.0,2.0)=="rest" and Retratos.boca_no_tempo(9.0,2.0)=="rest" and Retratos.boca_no_tempo(-0.1,2.0)=="rest","boca em repouso fora do intervalo de fala")
	# dados: toda emoção declarada em diálogos e cutscenes é válida; cada morador usa >=2 humores diferentes; validação rejeita humor inválido
	var humores_res: Dictionary={}
	for l in Mor.dialogs().linhas:
		var e: String=str(l.get("emocao",""))
		check(Retratos.humor_valido(e),"diálogo %s: emoção '%s' válida" % [l.id,e])
		if e!="":
			var rs: String=str(l.res)
			if not humores_res.has(rs):
				humores_res[rs]={}
			humores_res[rs][e]=true
	for id in ["helena","tobias","clara"]:
		check(humores_res.has(id) and humores_res[id].size()>=2,"%s: falas com pelo menos 2 humores diferentes" % id)
	check(Cuts.validate_defs(Cuts.defs()).is_empty(),"cutscenes (com emoção) válidas: %s" % str(Cuts.validate_defs(Cuts.defs())))
	var com_emo: int=0
	for cid in Cuts.defs().cutscenes:
		for st in Cuts.defs().cutscenes[cid].passos:
			if st.tipo=="dialogo" and str(st.get("emocao",""))!="":
				com_emo+=1
	check(com_emo>=10,"cutscenes com emoção por passo (%d)" % com_emo)
	var ruim: Dictionary={"cutscenes":{"x":{"titulo":"x","pulavel":true,"passos":[{"tipo":"dialogo","quem":"Helena D","texto":"oi","emocao":"furioso"}]}}}
	check(not Cuts.validate_defs(ruim).is_empty(),"humor inventado reprova na validação de cutscene")
	var ok: Dictionary={"cutscenes":{"x":{"titulo":"x","pulavel":true,"passos":[{"tipo":"dialogo","quem":"Helena D","texto":"oi","emocao":"sad"},{"tipo":"dialogo","quem":"Você","texto":"oi"}]}}}
	check(Cuts.validate_defs(ok).is_empty(),"passo com humor válido e passo sem humor aprovam")
	# talk devolve a emoção da linha escolhida (campo presente sempre)
	var st: Dictionary={}
	Mor.ensure(st)
	var l0: Dictionary=Mor.talk(st,"helena",{"day":5,"hour":10.0,"rain":0.0,"fatos":[],"clima":"seco","season":0},0.5)
	check(l0.id=="h_primeira" and l0.emocao=="happy","primeira fala da Helena carrega o humor 'happy' dos dados")
	var l1: Dictionary=Mor.talk(st,"helena",{"day":5,"hour":10.0,"rain":0.0,"fatos":[],"clima":"seco","season":0},0.0)
	check(l1.has("emocao") and Retratos.humor_valido(str(l1.emocao)),"Moradores.talk sempre devolve emocao válida (vazia = neutro)")
	print("M18_RETRATOS ",JSON.stringify({"falhas":failures.size()}))
	if failures.is_empty():
		print("M18_RETRATOS_OK")
	quit(0 if failures.is_empty() else 1)
