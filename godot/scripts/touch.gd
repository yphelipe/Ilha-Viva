extends Control
signal action_pressed
signal tool_pressed
signal tool_cycle_pressed
var tool_count: int=0
var tool_label: String = ""
var tool_sub: String = ""
var action_label: String = ""
var axis: Vector2 = Vector2.ZERO
var running: bool = false
var move_id: int = -1
var run_id: int = -1
var anchor: Vector2 = Vector2.ZERO
const RADIUS = 42.0

func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

const Prefs=preload("res://scripts/prefs.gd")

func _in_stick_zone(pos: Vector2,s: Vector2,lay: Dictionary) -> bool:
	var half: bool=pos.y>s.y*0.5
	return half and ((pos.x>s.x*0.58) if lay.left else (pos.x<s.x*0.42))

## Bloqueio explícito do gameplay quando um menu/modal ocupa a tela.
## Soltar os dedos virtuais evita corrida ou movimento presos ao fechar o menu.
var blocked: bool=false

func reset_gesture() -> void:
	move_id=-1
	run_id=-1
	axis=Vector2.ZERO
	running=false
	queue_redraw()

func set_blocked(on: bool) -> void:
	if blocked==on:
		return
	blocked=on
	if on:
		reset_gesture()
	else:
		queue_redraw()

func _input(event: InputEvent) -> void:
	if blocked or not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			var s: Vector2 = get_viewport_rect().size
			var lay: Dictionary=Prefs.layout(s)
			if _in_stick_zone(event.position,s,lay) and event.position.y>s.y*.55 and move_id<0:
				move_id=event.index
				anchor=event.position
			elif tool_count>1 and event.position.distance_to(lay.tool_cycle)<lay.tool_cycle_r+4.0:
				tool_cycle_pressed.emit()
			elif event.position.distance_to(lay.tool)<lay.tool_r+6.0:
				tool_pressed.emit()
			elif event.position.distance_to(lay.act)<lay.act_r+4.0 and action_label!="":
				action_pressed.emit()
			elif event.position.distance_to(lay.run)<lay.run_r+14.0 and run_id<0:
				run_id=event.index
				running=true
		else:
			if event.index==move_id:
				move_id=-1
				axis=Vector2.ZERO
			if event.index==run_id:
				run_id=-1
				running=false
		queue_redraw()
	elif event is InputEventScreenDrag and event.index==move_id:
		axis=((event.position-anchor)/Prefs.layout(get_viewport_rect().size).radius).limit_length()
		queue_redraw()

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT or (what==NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree()):
		reset_gesture()

func _draw() -> void:
	if blocked:
		return
	var s: Vector2 = get_viewport_rect().size
	var lay: Dictionary=Prefs.layout(s)
	var hc: bool=bool(Prefs.get_pref("contraste"))
	var R: float=lay.radius
	var center: Vector2 = anchor if move_id>=0 else lay.stick
	var wood: Color=Color(0.16,0.12,0.08,0.82 if hc else 0.62)
	var ring: Color=Color(1.0,0.95,0.78,1.0 if hc else 0.8)
	# direcional: base de madeira escura, aro dourado e cruz sutil (orienta sem texto)
	draw_circle(center+Vector2(0,2),R+2,Color(0,0,0,0.25))
	draw_circle(center,R,wood)
	draw_arc(center,R,0,TAU,48,ring,2.5 if hc else 2.0,true)
	for d in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
		draw_circle(center+d*R*0.72,2.2,ring)
	draw_circle(center+axis*R*.62,R*0.4,Color(0.89,0.80,0.52,0.92))
	draw_arc(center+axis*R*.62,R*0.4,0,TAU,32,Color(0.35,0.25,0.12,0.9),1.5,true)
	var rc: Vector2=lay.run
	var rr: float=lay.run_r
	draw_circle(rc+Vector2(0,2),rr+2,Color(0,0,0,0.25))
	draw_circle(rc,rr,Color(0.66,0.53,0.29,0.95) if running else Color(0.18,0.30,0.21,0.9 if hc else 0.78))
	draw_arc(rc,rr,0,TAU,40,ring,2.0,true)
	# ícone de corrida (setas de velocidade), não só texto
	var ic: Color=Color.WHITE
	draw_line(rc+Vector2(-9,-4),rc+Vector2(4,-4),ic,2.0)
	draw_line(rc+Vector2(-12,2),rc+Vector2(1,2),ic,2.0)
	draw_line(rc+Vector2(-9,8),rc+Vector2(4,8),ic,2.0)
	draw_polyline(PackedVector2Array([rc+Vector2(6,-6),rc+Vector2(12,2),rc+Vector2(6,10)]),ic,2.2)
	_draw_tool(lay,ring,hc)
	if tool_count>1:
		var cc: Vector2=lay.tool_cycle
		var cr: float=lay.tool_cycle_r
		draw_circle(cc+Vector2(0,2),cr+2,Color(0,0,0,0.25))
		draw_circle(cc,cr,Color(0.23,0.32,0.23,0.96))
		draw_arc(cc,cr,0,TAU,32,ring,1.5,true)
		var cf: Font=ThemeDB.fallback_font
		var cs: int=maxi(8,roundi(10.0*float(lay.k)*Prefs.text_scale()))
		while cs>8 and cf.get_string_size("Trocar",HORIZONTAL_ALIGNMENT_LEFT,-1,cs).x>cr*1.8:
			cs-=1
		draw_string(cf,cc+Vector2(-cr,-1),"Trocar",HORIZONTAL_ALIGNMENT_CENTER,cr*2,cs,Color.WHITE)
		draw_string(cf,cc+Vector2(-cr,cs),str(tool_count)+" opções",HORIZONTAL_ALIGNMENT_CENTER,cr*2,maxi(7,cs-2),Color(1.0,0.95,0.7))
	if action_label!="":
		var ac: Vector2=lay.act
		var ar: float=lay.act_r
		draw_circle(ac+Vector2(0,2),ar+2,Color(0,0,0,0.25))
		draw_circle(ac,ar,Color(0.55,0.42,0.22,0.95))
		draw_arc(ac,ar,0,TAU,40,Color(0.98,0.90,0.66,1.0),2.5,true)
		# rótulo em até duas linhas, com fonte ajustada ao círculo (nada é cortado)
		var words: PackedStringArray=action_label.split(" ",false)
		var font: Font=ThemeDB.fallback_font
		var fs: int=maxi(int(round(13.0*float(lay.k)*Prefs.text_scale())),8)
		# progresso "(0/4)" vai para linha propria; o resto divide em 1-2 linhas pela menor largura maxima
		var prog: String=""
		if words.size()>=2 and str(words[words.size()-1]).begins_with("("):
			prog=str(words[words.size()-1])
			words=words.slice(0,words.size()-1)
		var lines: Array=[" ".join(words)]
		var best: float=INF
		for cut in range(1,words.size()):
			var l1: String=" ".join(words.slice(0,cut))
			var l2: String=" ".join(words.slice(cut))
			var w: float=maxf(font.get_string_size(l1,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x,font.get_string_size(l2,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x)
			if w<best:
				best=w
				lines=[l1,l2]
		if prog!="":
			lines.append(prog)
		# fonte reduzida ate a linha mais larga caber no circulo (medido, nada e cortado)
		while fs>8:
			var wmax: float=0.0
			for ln in lines:
				wmax=maxf(wmax,font.get_string_size(str(ln),HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x)
			if wmax<=ar*1.78:
				break
			fs-=1
		var y0: float=ac.y+fs*0.35-(lines.size()-1)*fs*0.55
		for i in range(lines.size()):
			var lw: float=font.get_string_size(str(lines[i]),HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
			draw_string(font,Vector2(ac.x-lw*0.5,y0+i*fs*1.1),str(lines[i]),HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color.WHITE)

## Botao de FERRAMENTA (M18 sprint final): sempre visivel; mostra a ferramenta e o verbo do contexto (Enxada/Plantar, Regador/Regar, Machado/Cortar, Vara/Pescar).
## Sem uso de ferramenta no lugar, fica apagado e diz "Ferramenta" (tocar explica onde usar).
func _draw_tool(lay: Dictionary,ring: Color,hc: bool) -> void:
	var tc: Vector2=lay.tool
	var tr: float=lay.tool_r
	var on: bool=tool_label!=""
	draw_circle(tc+Vector2(0,2),tr+2,Color(0,0,0,0.25))
	draw_circle(tc,tr,Color(0.30,0.46,0.26,0.96) if on else Color(0.20,0.20,0.18,0.80 if hc else 0.62))
	draw_arc(tc,tr,0,TAU,40,Color(0.98,0.90,0.66,1.0) if on else Color(ring.r,ring.g,ring.b,0.55),2.5 if on else 1.5,true)
	var k: float=float(lay.k)*Prefs.text_scale()
	var l1: String=tool_label if on else "Ferra-\nmenta"
	var fs: int=maxi(int(round(12.0*k)),8)
	var f: Font=ThemeDB.fallback_font
	var col: Color=Color.WHITE if on else Color(1,1,1,0.65)
	if on:
		draw_string(f,Vector2(tc.x-tr,tc.y-fs*0.15),l1,HORIZONTAL_ALIGNMENT_CENTER,tr*2.0,fs,col)
		draw_string(f,Vector2(tc.x-tr,tc.y+fs*1.05),tool_sub,HORIZONTAL_ALIGNMENT_CENTER,tr*2.0,maxi(fs-2,7),Color(1.0,0.95,0.7))
	else:
		var parts: PackedStringArray=l1.split("\n")
		for i in range(parts.size()):
			draw_string(f,Vector2(tc.x-tr,tc.y+fs*0.35-(parts.size()-1)*fs*0.55+i*fs*1.1),parts[i],HORIZONTAL_ALIGNMENT_CENTER,tr*2.0,fs,col)
