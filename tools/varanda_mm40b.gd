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
