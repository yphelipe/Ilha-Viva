extends SceneTree
## Duas decisões no mesmo balcão. Carreira de teste já com o pedido disponível.
const F = preload("res://scripts/sim/farm_sim.gd")
const Main = preload("res://scripts/main.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const SLOT := "user://balcao_mm40.json"
var m := Main.new()
var pasta := OS.get_environment("QUINTAL_OUT")

func _init() -> void:
	call_deferred("rodar")

func falar() -> Node:
	m._agir()
	for d in m.get_children():
		if d is Main.Dialogo and not d.is_queued_for_deletion():
			return d
	return null

func foto(d:Node,nome:String) -> void:
	await create_timer(1.4).timeout
	await RenderingServer.frame_post_draw
	print(nome," ",d.texto.text)
	assert(d.texto.get_line_count()<=d.texto.get_visible_line_count())
	assert(root.get_texture().get_image().save_png(pasta.path_join(nome+".png"))==OK)

func rodar() -> void:
	var s = F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
	s.day = 6
	s.minute = 675
	s.loc = "mercearia"
	s.pos = F._centro(Vector2i(4,8))
	s.facing = "cima"
	s.tool_idx = 3
	s.inv.nabo = 4
	s._atualiza_pedido()
	assert(s.salvar(SLOT))
	m.save_path = SLOT
	root.add_child(m)
	m.set_process(false)
	await process_frame
	assert(m._escolher_titulo(true))
	s = m.sim
	m._process(0.05)
	var ouro: int = s.gold
	for i in [1,0]:
		var d := falar()
		assert(d!=null)
		d.opcoes.get_node("pedido").pressed.emit()
		assert(d.opcoes.get_child_count()==2)
		if i==1:
			await foto(d,"pedido")
		d.opcoes.get_child(i).pressed.emit()
		if i==1:
			assert(s.gold==ouro and s.inv.nabo==4 and not s.pedido.feito)
		else:
			assert(s.gold>ouro and s.inv.nabo==0 and s.pedido.feito)
			d.fechar_menu()
		await process_frame
	var volta := falar()
	assert(volta.texto.text.contains("folhas"))
	await foto(volta,"reencontro")
	volta.fechar_menu()
	m.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
	print("BALCAO_OK")
	quit()
