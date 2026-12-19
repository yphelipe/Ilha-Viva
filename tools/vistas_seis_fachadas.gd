extends "vistas_oito_ilha.gd"
## Janela 585×270, --fixed-fps 20, ROTA_AVATAR e OITO_OUT como vistas_oito_ilha.
## FACHADA_BASE=1 no projeto-base percorre as mesmas portas sem exigir as correções.
const CASAS := {"cura": 4, "estufim":3, "entreposto":3, "tinturaria":7, "secagem":5, "trancado":6}
const Fibras=preload("res://scripts/sim/fibras.gd")
const Rota=preload("res://scripts/sim/rota_mudas.gd")
const Baunilha=preload("res://scripts/sim/baunilha.gd")
const Tinta=preload("res://scripts/sim/tinturaria.gd")
const PORTAS:={"cura":46,"estufim":53,"entreposto":54,"tinturaria":37,"secagem":56,"trancado":40}
const LOTES:={
	"cura":{"arca":{"vagem_abafada":10}},
	"estufim":{"plantada":{"horto_abertura":8,"muda_corte":11},"enraizada":{"horto_abertura":8,"muda_corte":10,"muda_rega":10}},
	"entreposto":{"aguardando":{"horto_abertura":8,"muda_peso":11}},
	"tinturaria":{"vitrine":{"tinta_semeadura":9,"tinta_passo":5}},
	"secagem":{"umida":{"fibra_pedido":8,"fibra_corte":11,"fibra_tendal":11},"seca":{"fibra_pedido":8,"fibra_corte":9,"fibra_tendal":9}},
	"trancado":{"faixa":{"fibra_pedido":6,"fibra_corte":7,"fibra_tendal":7,"fibra_seca":8,"fibra_aula":8,"fibra_faixa":9}},
}
var anterior := OS.get_environment("FACHADA_BASE")=="1"

# Estados visuais isolados e reversíveis. Não são parte da caminhada por toque.
func conferir(id:String,fase:String):
	if anterior: return
	var w=m.world
	match id:
		"cura":assert(w.encosta_view.feixes.visible==(fase=="arca"))
		"entreposto":assert(w.rota.pedido_rua.visible==(fase=="aguardando"))
		"estufim":
			assert(w.rota.vaso_rua.visible==(fase=="enraizada"))
			assert(w.rota.mudas_rua.visible==(fase=="plantada"))
		"secagem":
			assert(w.fibras.varal_rua.visible==(fase=="umida"))
			assert(w.fibras.varal_pronto.visible==(fase=="seca"))
			assert(w.fibras.veneziana.visible==fase.is_empty())
		"trancado":assert(w.fibras.faixa_rua.visible==(fase=="faixa"))
		"tinturaria":
			var encontrados:=0
			for tecido in w.tintura.estados:
				if w.tintura.estados[tecido]==[5,6]:
					assert(tecido.visible==(fase=="vitrine"))
					encontrados+=1
			assert(encontrados>0)

func comparar_lotes(id:String,rua:Vector2i):
	var stats:Dictionary=s.prog.stats
	var original:=stats.duplicate(true)
	for fase in LOTES[id]:
		var lote:Dictionary=LOTES[id][fase]
		stats.merge(lote,true)
		assert(Rota.validar(stats,dia_vista) and Fibras.validar(stats,dia_vista))
		assert(Tinta.validar(stats,dia_vista) and Baunilha.validar(stats,dia_vista))
		await capturar([id+"_"+fase,rua.x,rua.y,"cima"])
		conferir(id,fase)
		stats.clear()
		stats.merge(original)
	assert(stats==original)

func visitar(id:String):
	var p:Dictionary=s.lay.portal_sala(id)
	var c:Vector2i=p.portas[0]
	var rua:Vector2i=p.retorno
	var no:Node2D=m.world.objetos_nodes[id]
	var sp:Sprite2D
	for filho in no.get_children():
		if filho is Sprite2D and filho.has_meta("tipo"):
			sp=filho
	assert(sp!=null)
	print("PORTA ",id," ", c, " retorno ",rua," entrada ",p.entrada," sprite ",sp.position," alvo ",Vector2(c.x*16+8,c.y*16)-sp.global_position, " sombra ", no.get_node("Sombra").global_position)
	for luz in [["sol",MANHA,"sol"],["noite",NOITE,"sol"]]:
		await capturar([id+"_"+luz[0],rua.x,rua.y,"cima",luz[1],luz[2]])
		assert(sp.modulate.a==1.0 and sp.scale==Vector2.ONE)
		assert(sp.global_position+Vector2(PORTAS[id],sp.texture.get_height())==Vector2(c.x*16+8,c.y*16))
		assert(no.get_node("Sombra").global_position.y==c.y*16)
		assert(not s._pe_livre(Farm._centro(c+Vector2i.UP)))
		if not anterior:
			assert(m.world.varanda.pontos[id].luz.visible==(luz[0]=="noite"))
		conferir(id,"")
	await comparar_lotes(id,rua)
	var atras:=c-Vector2i(0,CASAS[id])
	if s._pe_livre(Farm._centro(atras)):
		await capturar([id+"_costas",atras.x,atras.y,"baixo"])
		if not anterior and id in ["cura","estufim","entreposto"]:
			assert(sp.modulate.a<0.4)
		print("ATRAS ",id," ",sp.modulate.a)
	else:
		assert(id=="tinturaria") # A norte da loja fica o canal.
	assert(await posar([id,rua.x,rua.y,"cima"]))
	conferir(id,"")
	await andar(c,id,p.entrada)
	await passar(15)
	await andar(p.saidas[0],"fazenda",rua)
	await passar(16)
	assert(m.trajeto.pontos.is_empty())
	print("VISITA ",avatar," ",id," ",c," → ",p.entrada," → ",s.celula())

func rodar():
	assert(avatar in ["feminino","masculino"] and DisplayServer.get_name()!="headless")
	assert(not diretorio.is_empty() and DirAccess.make_dir_recursive_absolute(diretorio)==OK)
	seed(1912)
	root.size=RESOLUCAO
	slot="user://seis_marcos_%d.json"%OS.get_process_id()
	await criar()
	diario=FileAccess.open(diretorio.path_join("cameras.csv"),FileAccess.WRITE)
	diario.store_line("vista,avatar,dia,hora,clima,mare,pe_x,pe_y,olhar,camera_x,camera_y,zoom,luz_rgb,largura,altura")
	for id in CASAS:await visitar(id)
	diario.close()
	assert(not falhas and vistas==25)
	await preload("encerrar_m08.gd").liberar(m,true)
	print("FACHADAS_OK ",avatar," fotos=",vistas)
	quit()
