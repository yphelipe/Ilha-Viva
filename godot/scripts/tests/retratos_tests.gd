extends SceneTree
## M18: retratos de dialogo dos moradores (PixelLab character_to_portrait). godot --headless --path godot -s res://scripts/tests/retratos_tests.gd
const Retratos=preload("res://scripts/retratos.gd")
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
	print("M18_RETRATOS ",JSON.stringify({"falhas":failures.size()}))
	if failures.is_empty():
		print("M18_RETRATOS_OK")
	quit(0 if failures.is_empty() else 1)
