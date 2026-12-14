extends RefCounted
## Uma composição ImageTexture perde resource_path. Provar a contribuição
## em pixels da fonte importada, no sprite realmente visível da sala.
const Art=preload("res://scripts/art.gd")
const AMOSTRAS={
	"remendos":[Vector2i(20,74),Vector2i(16,64)],
	"trancado":[Vector2i(20,70),Vector2i(16,64)],
	"secagem":[Vector2i(20,92),Vector2i(16,96)]}

static func registrar(m:Object,s:Object,visivel:Rect2,presentes:Array[String],sufixo:String):
	if not AMOSTRAS.has(s.loc): return
	var sala:Dictionary=s.lay.sala_dados(s.loc)
	var caminho:String="res://art/"+sala.arte+".png"
	if not caminho.ends_with(sufixo): return
	var origem:Image=Art.tex(sala.arte).get_image()
	if origem.is_compressed(): assert(origem.decompress()==OK)
	origem.convert(Image.FORMAT_RGBA8)
	var par:Array=AMOSTRAS[s.loc]
	var tamanho:=Vector2i(64,24)
	var recorte:=origem.get_region(Rect2i(par[0],tamanho))
	assert(recorte.get_used_rect().size==tamanho)
	var lote:Node=m.world._salas_nodes[s.loc]
	for node in lote.get_children():
		if not node is Sprite2D or not node.is_visible_in_tree(): continue
		if node.texture.get_size()!=Vector2(sala.w,sala.h)*16: continue
		var tela:Rect2=node.get_global_transform_with_canvas()*Rect2(par[1],tamanho)
		if not visivel.encloses(tela): continue
		var impresso:Image=node.texture.get_image().get_region(Rect2i(par[1],tamanho))
		impresso.convert(Image.FORMAT_RGBA8)
		if recorte.get_data()==impresso.get_data():
			if not caminho in presentes: presentes.append(caminho)
			print("PISO_EM_CENA ",s.loc," ",caminho," ",tamanho)
			return
	assert(false,"Ausente ou diferente na superfície em cena "+caminho)
