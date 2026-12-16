extends SceneTree
## M05 | Inspeção visual no primeiro posto de trabalho de cada anexo.
## As caminhadas, ações e recargas de cada cenário estão em anexos_m05.gd.
## Para medir a referência antiga, execute com HUD_ANTES=1 sobre 350d81b9.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Main = preload("res://scripts/main.gd")
## M05_LARGURA=480 para 16:9, 585 para 19,5:9. O padrão repete a prancha.
var tela := Vector2i(576,270)
const POSTOS = {
	"tinturaria":Vector2i(2,7),
	"secagem":Vector2i(10,6),
	"trancado":Vector2i(3,6),
	"apiario":Vector2i(4,5),
	"cura":Vector2i(6,5),
	"estufim":Vector2i(4,6),
	"entreposto":Vector2i(5,4),
	"estufa":Vector2i(3,7),
	"celeiro":Vector2i(2,6)
}
var pasta := OS.get_environment("COSTA_OUT")
var s := Farm.new()
var m := Main.new()
var centros := {}
var sobreposicoes := 0

func _init():
	call_deferred("rodar")

func conferir_hud(id:String, hora:int):
	var t:Transform2D = m.world.get_global_transform_with_canvas()
	var conferir := {"avatar":Rect2(t*s.pos-Vector2(10,30),Vector2(20,30))}
	var i:=0
	for c in s.lay.salas[id].saida:
		conferir["saida%d"%i]=t*Rect2(c[0]*16,c[1]*16,16,16)
		i+=1
	for rotulo:Label in [m.hud.lbl_ferramenta,m.hud.rotulo_ctx]:
		assert(rotulo.is_visible_in_tree() and Rect2(Vector2.ZERO,m.hud.raiz.size).encloses(rotulo.get_rect()))
		for nome in conferir:
			if conferir[nome].intersects(rotulo.get_rect()):
				print("SOBREPOSICAO ",id," ",hora," ",nome," ",rotulo.text)
				sobreposicoes+=1

func vista(id:String, hora:int):
	s.loc = id
	s.pos = Farm._centro(POSTOS[id]+Vector2i.DOWN)
	s.facing = "cima"
	s.minute = hora
	s.clima = "sol"
	s.clima_forcado = "sol"
	s.tool_idx = Farm.Defs.TOOLS.find("mao")
	m.world.redesenhar()
	m._process(0.0)
	await process_frame
	await create_timer(0.32).timeout
	m.world.camera.reset_smoothing()
	m.world.camera.force_update_scroll()
	m._process(0.0)
	await RenderingServer.frame_post_draw
	assert(m.world._veu==null or m.world._veu.modulate.a<0.001)
	assert(s.loc==id and s.alvo()==POSTOS[id] and s._pe_livre(s.pos),id)
	assert(s.minute==hora and s.day==5 and s.clima=="sol")
	assert(m.hud.visible and m.touch.visible and not m.pausado)
	var centro:Vector2 = m.world.camera.get_screen_center_position()
	if not centros.has(id): centros[id]=centro
	assert(centro==centros[id] and m.world.camera.zoom==Vector2.ONE)
	var foto:=root.get_texture().get_image()
	assert(foto.get_size()==tela)
	var contexto:Dictionary = s.contexto()
	assert(contexto.tipo!="nada" and contexto.rotulo!="",id)
	conferir_hud(id,hora)
	var nome := "%s%d"%[id,hora]
	print("VISTA ",nome," minuto=",s.minute," pe=",s.pos," centro=",centro," ",contexto.rotulo)
	assert(foto.save_png(pasta.path_join(nome+".png"))==OK)

func rodar():
	seed(505)
	assert(not pasta.is_empty() and DirAccess.make_dir_recursive_absolute(pasta)==OK)
	if OS.has_environment("M05_LARGURA"):
		tela.x = OS.get_environment("M05_LARGURA").to_int()
	assert(tela.x in [480,576,585])
	root.size = tela
	s.avatar = OS.get_environment("ROTA_AVATAR")
	assert(s.avatar in ["feminino","masculino"])
	s.day = 5
	s.minute = 610
	s.obras.estufa = {"estado":"pronta","lote":"sul_a","pedido":1,"pronta":5}
	s.obras.celeiro = {"estado":"pronta","lote":"sul_b","pedido":1,"pronta":5}
	m.save_path="user://anexos_m05_%d.json"%OS.get_process_id()
	assert(not FileAccess.file_exists(m.save_path) and s.salvar(m.save_path))
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s=m.sim
	await create_timer(0.65).timeout
	for hora in [610,1260]:
		for id in POSTOS: await vista(id,hora)
	if OS.get_environment("HUD_ANTES")=="1":
		assert(sobreposicoes==14, "a base 350d81b9 deve reproduzir os 14 contatos")
	else:
		assert(sobreposicoes==0,"rótulo sobre o jogador ou a soleira")
	print("VISTAS_ANEXOS_M05_OK ",s.avatar," sobreposicoes=",sobreposicoes)
	m.queue_free()
	await process_frame
	quit()
