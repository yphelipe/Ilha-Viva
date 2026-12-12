extends "res://scripts/tests/captura_estacoes.gd"
## Ensaio externo. Nem as texturas nem esta cena entram no jogo.
var raiz := ProjectSettings.globalize_path("res://")+"../art_candidatos/terrain/"

func foto(nome: String) -> void:
	if not nome in ["lago_inverno","lagoa_inverno","campo_outono","praca_outono"]:
		return
	await super.foto(nome+"_base")
	var mundo = main.world
	var l = main.sim.lay
	var gelo := nome.ends_with("inverno")
	var pasta := "escarcha_mm29" if gelo else "barro_mm29"
	if gelo and OS.get_environment("AMOSTRAS") == "mm30":
		pasta = "cristal_mm30"
	var imgs := {}
	for arquivo in DirAccess.get_files_at(raiz+pasta):
		if arquivo.ends_with(".png"):
			imgs[arquivo.get_basename()] = Image.load_from_file(raiz+pasta+"/"+arquivo)
	assert(imgs.size()==16)
	var area := Image.create(l.w*16,l.h*16,false,Image.FORMAT_RGBA8)
	var material := func(c: Vector2i) -> bool:
		return l.congela(c) if gelo else l.terreno(c) == "p"
	var protegida := func(c: Vector2i) -> bool: return l.terreno(c) == "f" or l.material_terreno(c) in ["praca","servico"]
	var agua := func(c: Vector2i) -> bool: return l.terreno(c) == "w"
	var ruido := FastNoiseLite.new()
	ruido.seed = 2903
	ruido.frequency = 0.22
	var geada := func(c: Vector2i) -> bool:
		return ruido.get_noise_2d(c.x,c.y) > 0.12
	var contagem := {}
	for y in range(l.h+1):
		for x in range(l.w+1):
			var k: String = mundo._chave_tile({},x,y,material)
			if k == "llll":
				continue
			# Barro ocupa llll. No gelo amostramos o mesmo campo contínuo nos cantos.
			k = k.replace("l","x").replace("u","l").replace("x","u")
			if gelo:
				k = mundo._chave_tile({},x,y,geada)
			contagem[k] = contagem.get(k,0)+1
			var pos := Vector2i(x*16-8,y*16-8)
			if not gelo and mundo._chave_tile({},x,y,protegida) != "llll":
				continue
			var tile: Image = imgs[k]
			var kw: String = mundo._chave_tile({},x,y,agua)
			if gelo and kw != "uuuu":
				# A máscara da margem pertence ao lago. As bordas do gelo ficam na água.
				var margem: Image = mundo._agua_img[kw]
				for j in 16:
					for i in 16:
						var cor := margem.get_pixel(i,j)
						if cor.a>0 and cor.b>cor.r*1.3 and cor.g>cor.r:
							area.set_pixelv(pos+Vector2i(i,j),tile.get_pixel(i,j))
			elif gelo or (kw=="llll" and k=="llll"):
				area.blit_rect(tile,Rect2i(0,0,16,16),pos)
			elif kw=="llll":
				# Recorta a grama da candidata para ver a emenda no terreno ativo.
				for j in 16:
					for i in 16:
						var cor := tile.get_pixel(i,j)
						if cor.r > cor.g*1.10:
							area.set_pixelv(pos+Vector2i(i,j),cor)
	print(nome," peças usadas ",contagem)
	var overlay := Sprite2D.new()
	overlay.texture = ImageTexture.create_from_image(area)
	overlay.centered = false
	# Mistura visual no renderizador. O PNG original e a física permanecem intactos.
	overlay.modulate = Color(0.91,0.98,1.0,0.84) if gelo else Color(1,1,1,0.72)
	overlay.z_index = -9
	mundo.add_child(overlay)
	await super.foto(nome+"_ensaio")
	mundo.remove_child(overlay)
	overlay.free()
