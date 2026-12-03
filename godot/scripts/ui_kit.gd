extends RefCounted
## M11 UI kit rural: componentes reutilizáveis (painel de madeira, abas, botões, medidores, linhas com ícone, selos de preço) com a
## mesma paleta em todas as telas. Ícones são desenhados por código (sem arte nova) e coerentes entre inventário, comércio e diário.
const WOOD=Color("#2a1f14")
const WOOD_LIGHT=Color("#4a3622")
const MOSS=Color("#1f2e21")
const GOLD=Color("#d9b665")
const CREAM=Color("#fff1ce")
const MUTED=Color("#c9b98f")
const GOOD=Color("#8fc46a")
const WARN=Color("#e6a54a")
const BAD=Color("#d65b4a")

static func box(bg: Color,border: Color,radius: int=5,bw: int=1,shadow: bool=false) -> StyleBoxFlat:
	var sb=StyleBoxFlat.new()
	sb.bg_color=bg
	sb.border_color=border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left=8.0
	sb.content_margin_right=8.0
	sb.content_margin_top=3.0
	sb.content_margin_bottom=3.0
	if shadow:
		sb.shadow_color=Color(0,0,0,0.35)
		sb.shadow_size=4
	return sb

## Molduras funcionais compartilhadas: relevo, contorno e estado de interação.
## Não gera ilustração: os ícones continuam vindo dos recursos PixelLab.
static var _styles: Dictionary={}

static func surface(bg: Color,edge: Color,depth: int=3) -> StyleBoxFlat:
	var key: String="%s/%s/%d" % [bg.to_html(true),edge.to_html(true),depth]
	if _styles.has(key):
		return _styles[key]
	var sb: StyleBoxFlat=box(bg,edge,3,2,false)
	sb.border_width_bottom=depth
	sb.content_margin_left=9.0
	sb.content_margin_right=9.0
	sb.content_margin_top=5.0
	sb.content_margin_bottom=5.0
	sb.shadow_color=Color(0.06,0.035,0.02,0.42)
	sb.shadow_size=2
	sb.shadow_offset=Vector2(0,2)
	_styles[key]=sb
	return sb

static func panel() -> Panel:
	var p=Panel.new()
	p.add_theme_stylebox_override("panel",surface(Color("#302317"),Color("#b9904d"),4))
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return p

static func style_button(b: Button,kind: String="primary") -> void:
	var base: Color=Color("#344c30")
	var edge: Color=Color("#b8a36b")
	var ink: Color=CREAM
	match kind:
		"tab":
			base=Color("#503c29")
			edge=Color("#987244")
		"tab_on":
			base=Color("#e6c589")
			edge=Color("#8d5729")
			ink=Color("#392719")
		"danger":
			base=Color("#713d31")
			edge=Color("#d19b70")
		"blocked":
			base=Color("#38352f")
			edge=Color("#77705f")
			ink=MUTED
	b.add_theme_stylebox_override("normal",surface(base,edge))
	b.add_theme_stylebox_override("hover",surface(base.lightened(0.10),edge.lightened(0.18)))
	b.add_theme_stylebox_override("pressed",surface(base.darkened(0.16),edge.lightened(0.13),2))
	b.add_theme_stylebox_override("disabled",surface(Color("#38352f"),Color("#77705f")))
	b.add_theme_color_override("font_color",ink)
	b.add_theme_color_override("font_hover_color",ink)
	b.add_theme_color_override("font_pressed_color",ink)
	b.add_theme_color_override("font_focus_color",ink)
	b.add_theme_color_override("font_disabled_color",Color("#c4bba5"))
	b.focus_mode=Control.FOCUS_NONE
	_micro(b)

## Micro-animation of focus/press (M12): 4% grow on hover, 4% shrink on press, short (80 ms) and cancelable; off with "reduzir movimento".
static func _micro(b: Control) -> void:
	if b.has_meta("micro") or ambiente_reduce():
		return
	b.set_meta("micro",true)
	b.resized.connect(func(): b.pivot_offset=b.size*0.5)
	var go=func(sc: float):
		if not b.is_inside_tree() or ambiente_reduce():
			return
		var old=b.get_meta("tw") if b.has_meta("tw") else null
		if old!=null and old.is_valid():
			old.kill()
		var tw=b.create_tween()
		b.set_meta("tw",tw)
		tw.tween_property(b,"scale",Vector2(sc,sc),0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	b.mouse_entered.connect(func(): go.call(1.04))
	b.mouse_exited.connect(func(): go.call(1.0))
	b.button_down.connect(func(): go.call(0.96))
	b.button_up.connect(func(): go.call(1.0))

static func ambiente_reduce() -> bool:
	var cf=ConfigFile.new()
	return cf.load("user://config.cfg")==OK and bool(cf.get_value("motion","reduce",false))

static func label(text: String,size: int=11,color: Color=CREAM,wrap: bool=true) -> Label:
	var l=Label.new()
	l.text=text
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	return l

static func heading(text: String) -> Control:
	var h=HBoxContainer.new()
	var l=label(text,14,Color("#efd093"))
	l.autowrap_mode=TextServer.AUTOWRAP_OFF
	h.add_child(l)
	var line=ColorRect.new()
	line.color=Color(GOLD.r,GOLD.g,GOLD.b,0.35)
	line.custom_minimum_size=Vector2(20,1)
	line.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	line.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	h.add_child(line)
	h.custom_minimum_size=Vector2(556,22)
	return h

## Need/quantity meter: label, value 0..1, `good_high` tells whether a high value is good (energy) or bad (hunger, thirst).
static func meter(title: String,value: float,good_high: bool) -> Control:
	var m=Control.new()
	m.custom_minimum_size=Vector2(185,38)
	m.set_script(preload("res://scripts/ui_meter.gd"))
	m.set("title",title)
	m.set("value",clampf(value,0.0,1.0))
	m.set("good_high",good_high)
	return m

## Code-drawn icon (no art): `kind` in egg|leaf|seed|grain|milk|cheese|fish|wood|coin|tool|animal|jar|home.
static func icon(kind: String,size: float=22.0) -> Control:
	var c=Control.new()
	c.custom_minimum_size=Vector2(size,size)
	c.set_script(preload("res://scripts/ui_icon.gd"))
	c.set("kind",kind)
	return c

static func icon_for_item(id: String,item: Dictionary) -> String:
	if id.begins_with("conserva") or id=="tomate_seco":
		return "jar"
	match id:
		"ovo":
			return "egg"
		"leite":
			return "milk"
		"queijo_fresco":
			return "cheese"
		"peixe":
			return "fish"
		"madeira":
			return "wood"
		"racao","feno":
			return "grain"
		"galinha","galo","vaca":
			return "animal"
	match str(item.get("kind","")):
		"seed":
			return "seed"
		"produce":
			return "leaf"
		"feed":
			return "grain"
		"animal":
			return "animal"
		"egg":
			return "egg"
	return "leaf"

## Item row: icon, title + subtitle, price chip and one action button (disabled with the reason when blocked).
static func row(icon_kind: String,title: String,subtitle: String,price_text: String,btn_text: String,cb: Callable,blocked: String="") -> Control:
	var pc=PanelContainer.new()
	pc.add_theme_stylebox_override("panel",box(Color("#423223"),Color("#84633b"),3,1))
	pc.custom_minimum_size=Vector2(556,44)
	var h=HBoxContainer.new()
	h.add_theme_constant_override("separation",8)
	pc.add_child(h)
	h.add_child(icon(icon_kind,28.0))
	var v=VBoxContainer.new()
	v.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation",0)
	v.add_child(label(title,13,CREAM,true))
	var sub=label(blocked if blocked!="" else subtitle,11,WARN if blocked!="" else MUTED,true)
	v.add_child(sub)
	h.add_child(v)
	if price_text!="":
		var chip=Label.new()
		chip.text=price_text
		chip.add_theme_font_size_override("font_size",12)
		chip.add_theme_color_override("font_color",GOLD)
		h.add_child(chip)
	if btn_text!="":
		var b=Button.new()
		b.text=btn_text
		b.add_theme_font_size_override("font_size",12)
		b.custom_minimum_size=Vector2(86,34)
		style_button(b,"blocked" if blocked!="" else "primary")
		b.disabled=blocked!=""
		b.pressed.connect(cb)
		h.add_child(b)
	return pc

## Smooth open/close: fade + small slide (0.16 s). Safe to call when the node is not in the tree.
static func animate_open(node: Control,on: bool,instant: bool=false) -> void:
	# Reabertura rápida não pode deixar um tween antigo esconder o menu novo.
	if node.has_meta("open_tween"):
		var old: Tween=node.get_meta("open_tween")
		if old!=null and old.is_valid():
			old.kill()
	if instant or ambiente_reduce() or not node.is_inside_tree():
		node.visible=on
		node.modulate.a=1.0
		node.position.y=0.0
		return
	var tw=node.create_tween()
	node.set_meta("open_tween",tw)
	if on:
		node.visible=true
		node.modulate.a=0.0
		node.position.y=10.0
		tw.set_parallel(true)
		tw.tween_property(node,"modulate:a",1.0,0.16)
		tw.tween_property(node,"position:y",0.0,0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_property(node,"modulate:a",0.0,0.1)
		tw.tween_callback(func(): node.visible=false)
