extends SceneTree
## Auditoria exclusivamente externa. Inclui as rejeições para comparação,
## sem registrar texturas no jogo ou fornecê-las como referências de geração.
const Apoio = preload("res://scripts/world/world_view.gd").Apoio
var raiz:=OS.get_environment("MM34_RAIZ")
var saida:=OS.get_environment("MM34_OUT")
var man: Dictionary
var palco:=Node2D.new()
var pilotos: Dictionary={}

func _init():
	call_deferred("rodar")

func exibir(chave: String,p: Vector2):
	var a: Dictionary=man[pilotos.get(chave,chave)]
	var caminho:=raiz+"/"+str(a.file)
	assert(FileAccess.get_sha256(caminho)==a.sha256)
	var img:=Image.load_from_file(caminho)
	var sp:=Sprite2D.new()
	sp.centered=false
	sp.texture=ImageTexture.create_from_image(img)
	sp.offset=Apoio.deslocamento(sp.texture)
	sp.position=p
	palco.add_child(sp)
	assert(sp.global_transform.get_scale()==Vector2.ONE)

func linha(ids: Array, y: int):
	for i in ids.size():
		exibir(ids[i],Vector2(28+i*48,y))

func rodar():
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	root.size=Vector2i(768,270)
	RenderingServer.set_default_clear_color(Color("#96927d"))
	root.add_child(palco)
	palco.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	man=JSON.parse_string(FileAccess.get_file_as_string("res://art/MANIFEST.json")).assets
	for k in man:
		if k.ends_with("_mm34"):
			pilotos[k.get_file().trim_suffix("_mm34")]=k
	assert(pilotos.size()==16)
	var fichas: Array=JSON.parse_string(FileAccess.get_file_as_string(raiz+"/tools/identidade_elenco.json")).atores
	var frente: Array=[]
	var andando: Array=[]
	for f in fichas:
		frente.append(f.prefixo+"/Idle_rotations_south")
		andando.append(f.prefixo+"/anim_walk/south_03")
	linha(frente+["vola_pilao","tovo","mialy_horta"],50)
	linha(["sprites/galinha_b","galinha","galinha_poedeira","pinto","animals/zebu_f1/Idle_rotations_south","zebu","maki","camaleao","fody"],108)
	linha(["cao","cao_coton","gato","gato_malhado","vola","mialy"],167)
	linha(andando+["animals/zebu_f1/anim_walk/south_03"],225)
	exibir("sprites/interior_casa_d",Vector2(630,231))
	await process_frame
	await RenderingServer.frame_post_draw
	assert(palco.get_child_count()==34)
	var captura:=root.get_texture().get_image()
	assert(captura.get_size()==Vector2i(768,270))
	assert(captura.save_png(saida+"/regua_nativa.png")==OK)
	print("REGUA_NATIVA_OK")
	quit()
