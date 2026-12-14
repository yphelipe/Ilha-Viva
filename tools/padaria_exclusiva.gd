extends "res://scripts/world/oficios_art.gd"
## A prova histórica também aceita PNGs ainda externos ao projeto.
func carregar(peca:String)->Image:
	if not fontes_novas.has(peca):
		var base:=OS.get_environment("ORIGINAIS_OFICIOS")
		if base.is_empty(): base=ProjectSettings.globalize_path("res://").path_join("../art_candidatos/oficios_exclusivos")
		var caminho:=base.path_join("oficio_%s_%s.png"%[ambiente,peca]).simplify_path()
		if not FileAccess.file_exists(caminho): caminho=base.path_join("../../godot/art/sprites/"+caminho.get_file()).simplify_path()
		var im:=Image.load_from_file(caminho)
		assert(im!=null and not im.is_empty(),peca)
		im.convert(Image.FORMAT_RGBA8)
		fontes_novas[peca]=im
		print("FONTE ",peca," ",im.get_size()," ",FileAccess.get_sha256(caminho))
	return fontes_novas[peca]

func prova(sd:Dictionary)->Image:
	return padaria(sd,false)

func instalar(m,s):
	var sala:Node=m.world._salas_nodes[ambiente]
	var sp:Sprite2D=sala.get_child(1)
	var f=m.world.fornada
	assert(sp.material==f.materiais[ambiente])
	var nova:=prova(s.lay.sala_dados(ambiente))
	assert(nova.get_size()==Vector2i(sp.texture.get_size()))
	sp.texture=ImageTexture.create_from_image(nova)
	sp.material.set_shader_parameter("abertura_a",Vector4(54,40,15,72))
	sp.material.set_shader_parameter("abertura_b",Vector4(198,40,14,74))
	f.fases.clear()
	for nome in ["","brasa","broa"]:
		var fogo:=Image.create(36,24,false,Image.FORMAT_RGBA8)
		if nome!="": por(fogo,nome,18,23)
		f.fases.append(ImageTexture.create_from_image(fogo))
	f.boca.position=Vector2(144,70)
	assert(fontes_novas.size()==16)
