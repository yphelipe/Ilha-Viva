extends SceneTree
const Lote = preload("res://scripts/world/copas_ilha.gd")
const Habitats = preload("res://scripts/world/habitats.gd")
func _initialize():
	var mapa=JSON.parse_string(FileAccess.get_file_as_string("res://data/farm_layout.json"))
	var man=JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json")).assets
	var contagem:Dictionary={}
	var locais:Dictionary={}
	var pontos=0
	for original in mapa.objects:
		var obj=Habitats.visual(original)
		var chave=Lote.chave(obj,"")
		if chave.is_empty(): continue
		assert(chave==Lote.chave(Habitats.visual(original.duplicate(true)),""))
		pontos+=1
		locais[Vector2i(obj.x,obj.y)]=true
		if not contagem.has(chave):
			var path="res://art/"+chave+".png"
			var tex=load(path).get_image()
			var meta=man[chave]
			assert(tex.get_size()==Vector2i(meta.w,meta.h))
			assert(tex.detect_alpha()==Image.ALPHA_BIT)
			assert(FileAccess.get_sha256(path)==meta.sha256)
		contagem[chave]=contagem.get(chave,0)+1
	for tipo in Lote.TIPOS:
		var a="sprites/r21_copa_"+tipo+"_0"
		var b="sprites/r21_copa_"+tipo+"_1"
		assert(man[a].sha256!=man[b].sha256)
		print(tipo," ",contagem.get(a,0)," / ",contagem.get(b,0)," / ",contagem.get("sprites/r21_copa_"+tipo+"_2",0))
	for extra in ["talude_0","talude_1","talude_2","travessia"]:
		var key="sprites/r21_"+extra
		var path="res://art/"+key+".png"
		assert(FileAccess.get_sha256(path)==man[key].sha256)
		assert(load(path).get_size()==(Vector2(64,23) if extra=="travessia" else Vector2(96,56)))
	assert(contagem.size()==45)
	print("DISTRIBUICAO_OK objetos=",pontos," coordenadas=",locais.size()," texturas=",contagem.size())
	quit()
