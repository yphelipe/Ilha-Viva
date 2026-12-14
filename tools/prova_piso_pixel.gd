extends RefCounted
## Uma composição ImageTexture perde resource_path. Provar a contribuição
## em pixels da fonte importada, no sprite realmente visível da sala.
const Art=preload("res://scripts/art.gd")
const AMOSTRAS={
	"teo":[Vector2i.ZERO,Vector2i(32,64)],
	"remendos":[Vector2i(20,74),Vector2i(16,64)],
	"trancado":[Vector2i(20,70),Vector2i(16,64)],
	"secagem":[Vector2i(20,92),Vector2i(16,96)]}

static func registrar(m:Object,s:Object,visivel:Rect2,presentes:Array[String],sufixo:String):
	if not AMOSTRAS.has(s.loc): return
	var sala:Dictionary=s.lay.sala_dados(s.loc)
	var caminho:String="res://art/"+sala.arte+".png"
	if s.loc=="teo":
		if sufixo!="_pescadores.png": return
	elif not caminho.ends_with(sufixo): return
	# A sala atual é um compósito exclusivo. Verificar todos os pixels originais
	# da composição no nó visível, incluindo a região de 64×24 da prova inicial.
	var sp:Sprite2D=m.world._salas_nodes[s.loc].get_child(1)
	assert(sp.is_visible_in_tree() and sp.texture.get_size()==Vector2(sala.w,sala.h)*16)
	var area:=Rect2(AMOSTRAS[s.loc][1],Vector2i(64,24))
	assert(visivel.encloses(sp.get_global_transform_with_canvas()*area))
	var arte:=preload("res://scripts/world/oficios_art.gd").new()
	var alvo:=arte.montar(s.loc,sala)
	var impresso:=sp.texture.get_image()
	impresso.convert(Image.FORMAT_RGBA8)
	assert(alvo.get_data()==impresso.get_data())
	var piso:String="conves" if s.loc=="remendos" else "piso"
	assert(arte.fontes_novas.has(piso))
	for chave in arte.fontes_novas:
		var fonte:String="res://art/sprites/oficio_"+s.loc+"_"+chave+".png"
		assert(ResourceLoader.exists(fonte))
		presentes.append(fonte)
	print("PISO_EM_CENA ",s.loc," ",piso," ",alvo.get_size())
