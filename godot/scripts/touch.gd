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

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			var s: Vector2 = get_viewport_rect().size
			if event.position.x<s.x*.42 and event.position.y>s.y*.55 and move_id<0:
				move_id=event.index
				anchor=event.position
			elif event.position.distance_to(Vector2(s.x-50,s.y-124))<30 and action_label!="":
				action_pressed.emit()
			elif event.position.x>s.x*.78 and event.position.y>s.y*.56 and run_id<0:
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
		axis=((event.position-anchor)/RADIUS).limit_length()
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
	var center = anchor if move_id>=0 else Vector2(62,s.y-62)
	draw_circle(center,RADIUS,Color(0.19,0.28,0.20,0.65))
	draw_arc(center,RADIUS,0,TAU,48,Color(0.95,0.92,0.77,0.7),2,true)
	draw_circle(center+axis*RADIUS*.7,17,Color(0.89,0.86,0.66,0.8))
	var run_center=Vector2(s.x-50,s.y-52)
	draw_circle(run_center,30,Color(0.21,0.34,0.25,0.78) if not running else Color(0.66,0.53,0.29,0.92))
	draw_string(ThemeDB.fallback_font,run_center+Vector2(-22,5),"Correr",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color.WHITE)
	if action_label!="":
		var act=Vector2(s.x-50,s.y-124)
		draw_circle(act,28,Color(0.55,0.42,0.22,0.88))
		draw_arc(act,28,0,TAU,40,Color(0.98,0.90,0.66,0.9),2,true)
		draw_string(ThemeDB.fallback_font,act+Vector2(-26,5),action_label,HORIZONTAL_ALIGNMENT_CENTER,52,13,Color.WHITE)
