extends SceneTree
## Capturas A/B no mesmo minuto, pé e câmera. Não toca nas partidas do jogador.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
var s := Farm.new()
var w := World.new()
var pasta := OS.get_environment("AGUA_OUT")
var falhas := 0
var n := 0

func _init() -> void:
	call_deferred("rodar")

func testar(ok: bool, caso: String) -> void:
	n += 1
	if not ok:
		falhas += 1
		push_error(caso)

func foto(nome: String, ativa: bool = true) -> Image:
	w.atualizar(0.0)
	w.redesenhar()
	w.varanda.atualizar(s,true,ativa)
	await process_frame
	await process_frame
	w.camera.force_update_scroll()
	if pasta.is_empty() or DisplayServer.get_name()=="headless":
		return null
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	testar(im.get_size()==Vector2i(1152,648) and im.save_png(pasta.path_join(nome+".png"))==OK, nome)
	return im

func rodar() -> void:
	root.content_scale_size = Vector2i(576,324)
	root.size = Vector2i(1152,648)
	s.day=68
	s.minute=675
	s.clima="sol"
	s.pos=Farm._centro(Vector2i(10,15))
	root.add_child(w)
	w.iniciar(s)
	w.foco_camera=Vector2(288,162)
	var luzes: Dictionary = w.varanda.pontos
	var esperadas := ["casa","galinheiro","casa_teo","mercearia","padaria","moinho","apiario","cura","estufim","entreposto","secagem","trancado","tinturaria"]
	testar(luzes.size()==esperadas.size() and luzes.has_all(esperadas),"Treze fachadas distintas, incluindo o apiário, a encosta e a Enseada")
	testar(luzes.casa.luz.texture == luzes.galinheiro.luz.texture and luzes.casa.luz.material == luzes.mercearia.luz.material,"Perfil e material compartilhados")
	var original: Dictionary = s.para_dict()
	await foto("dia")
	for id in luzes:
		testar((luzes[id].janela==null)==(id in ["trancado","secagem","tinturaria"]),"Vão envidraçado ou alpendre de "+id)
		testar(not luzes[id].luz.visible and (luzes[id].janela==null or not luzes[id].janela.visible),"Sem luz ao meio dia "+id)
	testar(original==s.para_dict(),"A luz não altera a partida")
	await comparar_vidros(luzes)
	s.minute=1170
	await foto("entardecer")
	testar(luzes.mercearia.luz.visible and luzes.casa.luz.visible,"Comércio e casa no fim da tarde")
	var tarde: float = luzes.casa.luz.self_modulate.a
	s.minute=1200
	w.atualizar(0.0)
	testar(not luzes.mercearia.luz.visible and not luzes.mercearia.janela.visible,"Fechamento da loja")
	for id in ["padaria","moinho","apiario","cura","estufim","entreposto","secagem","trancado","tinturaria"]:
		testar(luzes[id].luz.visible and (luzes[id].janela==null or luzes[id].janela.visible),"Atendimento até 22h "+id)
	s.minute=1320
	w.atualizar(0.0)
	for id in ["padaria","moinho","apiario","cura","estufim","entreposto","secagem","trancado","tinturaria"]:
		testar(not luzes[id].luz.visible and (luzes[id].janela==null or not luzes[id].janela.visible),"Posto fechado "+id)
	s.minute=1350
	var antes := await foto("noite_sem_luz",false)
	var depois := await foto("noite")
	testar(luzes.casa.luz.self_modulate.a > tarde and luzes.galinheiro.luz.visible and luzes.casa_teo.luz.visible,"Volta da noite")
	if antes != null:
		var p := Vector2i(82,302)
		var q := Vector2i(250,268)
		testar(depois.get_pixelv(p).is_equal_approx(antes.get_pixelv(p)),"Mata distante sem clarão")
		testar(depois.get_pixelv(q).r>antes.get_pixelv(q).r,"Soleira iluminada")
		testar(depois.get_pixel(190,177).r>antes.get_pixel(190,177).r+0.25,"Vidro aceso")
	# Mesma hora e luz ao trocar de camada: sem reflexo perdido ou duplicado.
	var base:Dictionary=luzes.galinheiro
	s.entregas.ampliacao=1
	w.atualizar(0.0)
	testar(not base.janela.visible and not base.luz.visible,"Obra sem iluminação da camada anterior")
	s.entregas.erase("ampliacao")
	s.vagas_galinheiro=6
	await foto("abrigo")
	var abrigo:Dictionary=luzes.galinheiro
	testar(abrigo.janela.get_parent()==w._servico.fardo and abrigo.janela.is_visible_in_tree() and not base.luz.visible,"Só o abrigo ampliado")
	s.vagas_galinheiro=8
	await foto("alpendre")
	testar(luzes.galinheiro.luz.is_visible_in_tree() and luzes.galinheiro.luz.get_parent()==w._servico.terreiro.alpendre.get_child(0) and not abrigo.luz.visible,"Só o alpendre")
	s.vagas_galinheiro=4
	w.atualizar(0.0)
	testar(base.luz.is_visible_in_tree() and not abrigo.luz.visible,"Restaura a porta humana original")
	s.clima="chuva"
	await foto("chuva_noite")
	s.minute=1500
	w.atualizar(0.0)
	testar(luzes.casa.luz.visible and not luzes.mercearia.luz.visible,"Depois da meia-noite")
	w.mostrar_local("casa")
	for id in luzes:
		testar(not luzes[id].luz.visible and (luzes[id].janela==null or not luzes[id].janela.visible),"Sem luz externa dentro da casa "+id)
	w.mostrar_local("fazenda")
	testar(luzes.casa.luz.visible,"Recupera na saída")
	s.minute=480
	w.atualizar(0.0)
	testar(not luzes.casa.luz.visible,"Apaga pela manhã")
	w.queue_free()
	await process_frame
	print("VARANDA_MM40B checks=",n," falhas=",falhas)
	quit(1 if falhas else 0)

# Aplicar a mesma força às duas cópias. A máscara recortada deve devolver
# exatamente os mesmos pixels da execução anterior, inclusive nas ampliações.
func comparar_vidros(luzes:Dictionary) -> void:
	if DisplayServer.get_name()=="headless": return
	var todos := luzes.duplicate()
	for id in w.varanda._aviarios:
		todos[id] = w.varanda._aviarios[id]
	var visor := SubViewport.new()
	visor.size=Vector2i(1152,520)
	visor.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	visor.canvas_item_default_texture_filter=Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(visor)
	var original:=0
	var atual:=0
	var ids:=[]
	for id in todos:
		var p:Sprite2D=todos[id].janela
		if p==null: continue
		var j:=ids.size()
		var xy:=Vector2(288*(j%4),104*floori(j/4.0))
		var mat:=p.material.duplicate() as ShaderMaterial
		mat.set_shader_parameter("forca",0.94)
		for lado in 2:
			var copia:=Sprite2D.new()
			copia.texture=p.texture
			copia.material=mat
			copia.centered=false
			copia.position=xy+Vector2(lado*144,0)
			if lado==1:
				copia.region_enabled=p.region_enabled
				copia.region_rect=p.region_rect
				copia.offset=p.offset
			visor.add_child(copia)
		original+=int(p.texture.get_size().x*p.texture.get_size().y)
		atual+=int(p.region_rect.get_area())
		ids.append(id)
	await process_frame
	await RenderingServer.frame_post_draw
	var imagem:=visor.get_texture().get_image()
	for i in ids.size():
		var pos:=Vector2i(288*(i%4),104*floori(i/4.0))
		var a:=imagem.get_region(Rect2i(pos,Vector2i(144,104)))
		var b:=imagem.get_region(Rect2i(pos+Vector2i(144,0),Vector2i(144,104)))
		testar(a.get_data()==b.get_data(),"Mudança nos vidros de "+ids[i])
	testar(ids.size()>=10 and atual*4<original,"Conferir fachadas e áreas dos passes de luz")
	print("VIDROS_OK_EXTENSAO ",ids," pixels potenciais ",original," -> ",atual)
	visor.queue_free()
