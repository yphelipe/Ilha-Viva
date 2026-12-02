extends Control
signal action_pressed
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

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			var s: Vector2 = get_viewport_rect().size
			var lay: Dictionary=Prefs.layout(s)
			if _in_stick_zone(event.position,s,lay) and event.position.y>s.y*.55 and move_id<0:
				move_id=event.index
				anchor=event.position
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
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		move_id=-1
		run_id=-1
		axis=Vector2.ZERO
		running=false
		queue_redraw()

func _draw() -> void:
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
	if action_label!="":
		var ac: Vector2=lay.act
		var ar: float=lay.act_r
		draw_circle(ac+Vector2(0,2),ar+2,Color(0,0,0,0.25))
		draw_circle(ac,ar,Color(0.55,0.42,0.22,0.95))
		draw_arc(ac,ar,0,TAU,40,Color(0.98,0.90,0.66,1.0),2.5,true)
		# rótulo em até duas linhas, com fonte ajustada ao círculo (nada é cortado)
		var words: PackedStringArray=action_label.split(" ",false)
		var lines: Array=[action_label]
		if words.size()>=2:
			lines=[words[0]," ".join(words.slice(1))]
		var longest: int=0
		for ln in lines:
			longest=maxi(longest,str(ln).length())
		var fs: int=mini(int(round(13.0*float(lay.k)*Prefs.text_scale())),int(floor(ar*1.75/(0.52*float(maxi(longest,1))))))
		fs=maxi(fs,8)
		var y0: float=ac.y+fs*0.35-(lines.size()-1)*fs*0.55
		for i in range(lines.size()):
			draw_string(ThemeDB.fallback_font,Vector2(ac.x-ar,y0+i*fs*1.1),str(lines[i]),HORIZONTAL_ALIGNMENT_CENTER,ar*2.0,fs,Color.WHITE)
