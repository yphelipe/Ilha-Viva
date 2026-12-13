extends SceneTree
## Microensaio fora da partida. Força montagem apenas para medir cada operação.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
const Servico = preload("res://scripts/world/servico_quintal.gd")

func _init() -> void:
	call_deferred("medir")

func medir() -> void:
	var s := Farm.new()
	var w := World.new()
	root.add_child(w)
	w.iniciar(s)
	await process_frame
	await RenderingServer.frame_post_draw
	var textura := w._grama_tex
	var pecas := []
	var atualizacao := []
	var chao := []
	var amostra:=w._servico.cocho.texture.get_image().get_data()
	for i in 3:
		var antes := Time.get_ticks_usec()
		var t := w._compoe_grama(s.lay)
		assert(t!=null)
		chao.append(Time.get_ticks_usec()-antes)
	for i in 101:
		var inicio := Time.get_ticks_usec()
		var madeira:=Servico._madeira_cocho()
		pecas.append(Time.get_ticks_usec()-inicio)
		assert(madeira.get_size()==Vector2(32,11))
		assert(madeira.get_image().get_data()==amostra)
		inicio = Time.get_ticks_usec()
		w.atualizar(0.025)
		atualizacao.append(Time.get_ticks_usec()-inicio)
	assert(w._grama_tex==textura)
	chao.sort()
	pecas.sort()
	atualizacao.sort()
	print("MEDIANAS_US chao=",chao[1]," recorte_cocho=",pecas[50]," atualizar=",atualizacao[50])
	w.queue_free()
	await process_frame
	quit()
