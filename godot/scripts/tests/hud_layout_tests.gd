extends SceneTree
## PF-38: geometria do HUD real, incluindo molduras, conteúdo e preferências.
## Não carrega cenário nem substitui os formatadores de moedas, cocho ou horta.
## godot --headless --audio-driver Dummy --path godot -s res://scripts/tests/hud_layout_tests.gd
const Prefs=preload("res://scripts/prefs.gd")
const S=preload("res://scripts/tests/scenarios.gd")

class TestVale extends "res://scripts/vale.gd":
	var test_insets: Vector2=Vector2.ZERO
	func _ready() -> void:
		set_process(false)
	# O hardware headless não possui recorte. Injeta somente a leitura da margem.
	func _hud_safe_insets() -> Vector2:
		return test_insets

class TestHero extends CharacterBody2D:
	var touch_control: Control
	var speed_scale: float=1.0

class TestCamp extends "res://scripts/campaign_scene.gd":
	var offered: Array=[]
	func actions_here() -> Array:
		return offered

var checks: int=0
var failures: Array=[]
var samples: Array=[]

func check(ok: bool,context: String) -> void:
	checks+=1
	if not ok:
		failures.append(context)
		push_error("FALHA: "+context)

func make_fixture():
	var vale=TestVale.new()
	root.add_child(vale)
	vale.data=JSON.parse_string(FileAccess.get_file_as_string("res://data/field.json"))
	vale.sim=S.make({"profile":"campaign"})
	vale.hero=TestHero.new()
	vale.add_child(vale.hero)
	vale.beds=Node2D.new()
	vale.add_child(vale.beds)
	vale.rooms={"galinheiro":{"label":"Galinheiro"}}
	vale._build_ui()
	vale.camps=TestCamp.new()
	vale.camps.vale=vale
	vale.money_label.visible=true
	vale.menu_button.visible=true
	for b in vale.hud_bar.get_children():
		if b is Button and b.text in ["Salvar","Carregar"]:
			b.visible=false
	return vale

func rect_data(r: Rect2) -> Array:
	return [r.position.x,r.position.y,r.size.x,r.size.y]

func characters_fit(l: Label,panel: Control) -> bool:
	var bounds: Rect2=panel.get_global_rect().grow(-2.0)
	for idx in l.text.length():
		var glyph: Rect2=l.get_character_bounds(idx)
		if not glyph.has_area():
			continue
		glyph.position+=l.global_position
		if not bounds.grow(0.1).encloses(glyph):
			return false
	return l.get_visible_line_count()==l.get_line_count() and not l.clip_text and l.max_lines_visible==-1

func inspect(vale,context: String) -> void:
	var mp: Panel=vale.hud_panels[vale.money_label]
	var sp: Panel=vale.hud_panels[vale.stock_label]
	var mr: Rect2=mp.get_global_rect()
	var sr: Rect2=sp.get_global_rect()
	check(mp.is_visible_in_tree() and sp.is_visible_in_tree(),context+": moedas e informação rural continuam visíveis")
	check(not mr.intersects(sr) and sr.position.y>=mr.end.y,context+": molduras de moedas/alertas e cocho/horta não se sobrepõem")
	check(not mr.intersects(vale.hud_bar.get_global_rect()),context+": moedas não cobrem os botões do cabeçalho")
	var safe: Rect2=Rect2(Vector2(vale.test_insets.x+4.0,3.0),Vector2(root.size.x-vale.test_insets.x-vale.test_insets.y-8.0,354.0))
	var inside: bool=true
	var text_fit: bool=true
	var rects: Array=[]
	for l in [vale.status,vale.hint_label,vale.money_label,vale.stock_label]:
		var p: Panel=vale.hud_panels[l]
		if not p.visible:
			continue
		inside=inside and safe.grow(0.1).encloses(p.get_global_rect())
		text_fit=text_fit and characters_fit(l,p)
		rects.append(p.get_global_rect())
	check(inside,context+": todas as molduras ficam na área segura")
	check(text_fit,context+": glifos e linhas inteiros dentro das molduras, sem recorte")
	var separate: bool=true
	for a in rects.size():
		for b in range(a+1,rects.size()):
			separate=separate and not rects[a].intersects(rects[b])
	check(separate,context+": blocos das duas colunas não se sobrepõem")
	var lay: Dictionary=Prefs.layout(Vector2(root.size))
	var controls_clear: bool=true
	for key in ["stick","act","tool","tool_cycle","run"]:
		var radius_key: String="radius" if key=="stick" else key+"_r"
		var radius: float=float(lay[radius_key])
		var area: Rect2=Rect2(lay[key]-Vector2.ONE*radius,Vector2.ONE*radius*2.0)
		for r in rects:
			controls_clear=controls_clear and not r.intersects(area)
	check(controls_clear,context+": textos não cobrem os controles na mão escolhida")
	check(vale.money_label.get_theme_font_size("font_size")==roundi(12.0*Prefs.text_scale()) and vale.stock_label.get_theme_font_size("font_size")==roundi(11.0*Prefs.text_scale()),context+": escala de texto escolhida preservada")
	samples.append({"context":context,"money":vale.money_label.text,"stock":vale.stock_label.text,"money_panel":rect_data(mr),"stock_panel":rect_data(sr),"money_lines":vale.money_label.get_line_count(),"stock_lines":vale.stock_label.get_line_count()})

func settle(vale) -> void:
	vale._update_hud()
	await process_frame
	vale._update_hud()

func run_case(vale,width: int,big: bool,left: bool) -> void:
	Prefs._c={"escala":1.0,"canhoto":left,"texto":1.4 if big else 1.0,"contraste":false}
	vale.test_insets=Vector2(40,32) if big else Vector2.ZERO
	vale.apply_text_scale()
	vale.layout_hud()
	var prefix: String="%dx360 texto%s %s" % [width,"1.4" if big else "1.0","canhoto" if left else "destro"]
	var c: Dictionary=vale.sim.camp()
	c.money=463
	c.needs={"hunger":0.0,"thirst":0.0,"energy":1.0}
	c.trough.C=0.378
	c.nest.eggs=0
	vale.active_room="galinheiro"
	vale.camps.offered=[]
	await settle(vale)
	inspect(vale,prefix+" sem alertas")
	var original_y: float=vale.stock_label.position.y
	c.needs.thirst=0.9
	vale._update_hud()
	check(characters_fit(vale.money_label,vale.hud_panels[vale.money_label]) and not vale.hud_panels[vale.money_label].get_global_rect().intersects(vale.hud_panels[vale.stock_label].get_global_rect()),prefix+": alerta novo já tem moldura e espaço no mesmo quadro")
	await settle(vale)
	check(vale.money_label.text=="463 moedas\ncom sede" and vale.stock_label.text.begins_with("Cocho 1.0 kg • Ovos 0"),prefix+": conteúdo real da reprodução PF-37.V5")
	inspect(vale,prefix+" com sede")
	c.needs.hunger=0.9
	c.needs.energy=0.1
	c.money=987654321
	c.nest.eggs=12345
	await settle(vale)
	check(vale.money_label.text.contains("com fome, com sede, cansado") and vale.stock_label.text.contains("Ovos 12345"),prefix+": nenhum alerta ou quantidade foi omitido")
	inspect(vale,prefix+" três alertas e números longos")
	vale.active_room=""
	var cell: int=int(vale.sim.state.farm.garden.plots[0].index)
	vale.camps.offered=[{"kind":"plant","label":"Plantar feijão-vagem","index":cell,"crop":"bean"}]
	await settle(vale)
	check(vale.stock_label.text.begins_with("Canteiro livre • Feijão:"),prefix+": informação da horta usa o formatador real")
	inspect(vale,prefix+" horta e três alertas")
	c.needs={"hunger":0.0,"thirst":0.0,"energy":1.0}
	c.money=463
	c.nest.eggs=0
	vale.active_room="galinheiro"
	vale.camps.offered=[]
	await settle(vale)
	check(is_equal_approx(vale.stock_label.position.y,original_y),prefix+": a coluna encolhe quando os alertas terminam")
	vale.active_room=""
	await settle(vale)
	check(vale.stock_label.text.is_empty() and not vale.hud_panels[vale.stock_label].visible,prefix+": sair do contexto remove a moldura vazia")

func check_without_campaign(vale,width: int) -> void:
	var campaign_scene=vale.camps
	vale.camps=null
	Prefs._c={"escala":1.0,"canhoto":false,"texto":1.0,"contraste":false}
	vale.test_insets=Vector2.ZERO
	vale.money_label.visible=false
	vale.menu_button.visible=false
	for b in vale.hud_bar.get_children():
		if b is Button and b.text in ["Salvar","Carregar"]:
			b.visible=true
	vale.apply_text_scale()
	await settle(vale)
	var panel: Panel=vale.hud_panels[vale.stock_label]
	var prefix: String="%dx360 sem campanha: " % width
	check(not vale.hud_panels[vale.money_label].visible and panel.is_visible_in_tree(),prefix+"moedas ocultas não ocultam estoque")
	check(not panel.get_global_rect().intersects(vale.hud_bar.get_global_rect()),prefix+"estoque separado de Salvar/Carregar")
	check(panel.get_global_rect().end.x<=width-4.0 and characters_fit(vale.stock_label,panel),prefix+"estoque multilinha legível dentro da tela")
	check(vale.stock_label.text.contains("Mudas") and vale.stock_label.text.contains("Cisterna"),prefix+"conteúdo do HUD original preservado")
	vale.camps=campaign_scene
	vale.money_label.visible=true
	vale.menu_button.visible=true
	for b in vale.hud_bar.get_children():
		if b is Button and b.text in ["Salvar","Carregar"]:
			b.visible=false

func _init() -> void:
	await process_frame
	var previous: Dictionary=Prefs._c.duplicate(true)
	root.size=Vector2i(640,360)
	var vale=make_fixture()
	for width in [640,780]:
		root.size=Vector2i(width,360)
		await process_frame
		check(vale.world_hud.get_viewport_rect().size.is_equal_approx(Vector2(width,360)),"viewport real %dx360" % width)
		for big in [false,true]:
			for left in [false,true]:
				await run_case(vale,width,big,left)
		await check_without_campaign(vale,width)
	Prefs._c=previous
	vale.queue_free()
	await process_frame
	await process_frame
	print("PF38_HUD_GEOMETRY "+JSON.stringify(samples))
	print("PF38_HUD_LAYOUT "+JSON.stringify({"checks":checks,"failures":failures.size()}))
	if failures.is_empty():
		print("PF38_HUD_LAYOUT_OK")
	quit(0 if failures.is_empty() else 1)
