extends SceneTree
## PF-37/V4: a linha real da loja deve distinguir bovino de aves com recursos existentes.
## godot --headless --path godot -s res://scripts/tests/animal_icon_tests.gd
const Menu=preload("res://scripts/campaign_menu.gd")
const Icon=preload("res://scripts/ui_icon.gd")
const S=preload("res://scripts/tests/scenarios.gd")
const COW_PATH: String="res://art_pixellab/cow/_post/walk_e/east_00.png"
const POULTRY_PATH: String="res://data/ui_icons/animal.png"

class TestVale extends Node:
	var sim
	var audio=null

class TestCamp extends RefCounted:
	var sim
	func camp() -> Dictionary:
		return sim.camp()

var checks: int=0
var failures: Array=[]

func check(value: bool,message: String) -> void:
	checks+=1
	if not value:
		failures.append(message)
		push_error("FALHA: "+message)

func labels(node: Node) -> Array:
	var out: Array=[]
	if node is Label:
		out.append(node.text)
	for child in node.get_children():
		out.append_array(labels(child))
	return out

func row_with(menu,first_text: String) -> Control:
	for child in menu.body.get_children():
		if child is PanelContainer:
			var texts: Array=labels(child)
			if not texts.is_empty() and str(texts[0]).begins_with(first_text):
				return child
	return null

func row_icon(node: Node) -> Control:
	if node==null:
		return null
	if node.get_script()==Icon:
		return node
	for child in node.get_children():
		var found: Control=row_icon(child)
		if found!=null:
			return found
	return null

func row_texture(row: Control,title: String) -> Texture2D:
	check(row!=null,"linha real presente: "+title)
	var icon: Control=row_icon(row)
	var texture: Texture2D=Icon.icon_tex(str(icon.get("kind"))) if icon!=null else null
	check(texture!=null,"textura carregada sem fallback: "+title)
	return texture

func _init() -> void:
	await process_frame
	var w=S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})
	var vale=TestVale.new()
	var camps=TestCamp.new()
	var menu=Menu.new()
	vale.sim=w
	camps.sim=w
	root.add_child(vale)
	root.add_child(menu)
	menu.setup(vale,camps)
	menu.set_process(false)
	menu.visible=true
	menu._tab("shop")
	var cow: Texture2D=row_texture(row_with(menu,"Vaca leiteira"),"oferta de vaca")
	var hen: Texture2D=row_texture(row_with(menu,"Galinha poedeira adulta"),"oferta de galinha")
	var rooster: Texture2D=row_texture(row_with(menu,"Galo adulto"),"oferta de galo")
	check(cow!=null and cow.resource_path==COW_PATH,"oferta de vaca usa o frame bovino PixelLab existente")
	check(hen!=null and hen.resource_path==POULTRY_PATH,"oferta de galinha preserva sua textura de ave")
	check(rooster!=null and rooster.resource_path==POULTRY_PATH,"oferta de galo preserva sua textura de ave")
	check(cow!=null and hen!=null and cow!=hen,"vaca e galinha têm representações distintas")
	# O contexto deve sobreviver ao mesmo item aparecer nas etapas seguintes da compra.
	var c: Dictionary=w.camp()
	c.orders=[{"id":"vaca_caminho","item":"vaca","qty":1.0,"price":340,"status":"in_transit","due_day":int(w.day())+1},{"id":"vaca_recebida","item":"vaca","qty":1.0,"price":340,"status":"delivered","due_day":int(w.day())-1}]
	menu.shop_history=true
	menu._tab("shop")
	var pending: Texture2D=row_texture(row_with(menu,"vaca_caminho: Vaca leiteira"),"vaca a caminho")
	var delivered_row: Control=row_with(menu,"vaca_recebida: Vaca leiteira")
	var delivered: Texture2D=row_texture(delivered_row,"vaca no histórico")
	check(pending!=null and pending.resource_path==COW_PATH,"pedido a caminho mantém a representação bovina")
	check(delivered!=null and delivered.resource_path==COW_PATH,"histórico mantém a representação bovina")
	check(delivered_row!=null and labels(delivered_row).has("Animal recebido na propriedade"),"histórico preserva o destino do animal, fora da caixa de produtos")
	menu.free()
	vale.free()
	await process_frame
	await process_frame
	print("PF37_ANIMAL_ICONS "+JSON.stringify({"checks":checks,"failures":failures.size()}))
	if failures.is_empty():
		print("PF37_ANIMAL_ICONS_OK")
	quit(0 if failures.is_empty() else 1)
