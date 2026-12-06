extends SceneTree
const Route=preload("res://scripts/animal_route.gd")
func _initialize():
 run.call_deferred()
func inspect(body: CharacterBody2D,label: String):
 var info={"label":label,"position":str(body.position),"probes":[]}
 for margin in [0.0,0.001,0.04,0.08]:
  for recovery in [false,true]:
   for motion in [Vector2.ZERO,Vector2(0,20),Vector2(20,0),Vector2(0,-20),Vector2(20,-20)]:
    var c=KinematicCollision2D.new()
    var blocked=body.test_move(body.global_transform,motion,c,margin,recovery)
    info.probes.append({"margin":margin,"recovery":recovery,"motion":str(motion),"blocked":blocked,"travel":str(c.get_travel()),"remainder":str(c.get_remainder()),"normal":str(c.get_normal()),"depth":c.get_depth()})
 var path=Route.plan(body,Vector2(140,90),Rect2(0,0,200,140))
 info.route=str(path)
 info.stats=Route.last_stats.duplicate()
 print("CONTACT_PROBE ",JSON.stringify(info))
func run():
 var wall=StaticBody2D.new()
 wall.position=Vector2(80,57)
 wall.collision_layer=1
 var shape=CollisionShape2D.new()
 var rectangle=RectangleShape2D.new()
 rectangle.size=Vector2(60,6)
 shape.shape=rectangle
 wall.add_child(shape)
 root.add_child(wall)
 var body=CharacterBody2D.new()
 body.position=Vector2(80,60)
 body.motion_mode=CharacterBody2D.MOTION_MODE_FLOATING
 body.collision_mask=5
 body.collision_layer=2
 var bs=CollisionShape2D.new()
 var circle=CircleShape2D.new()
 circle.radius=2
 bs.shape=circle
 body.add_child(bs)
 root.add_child(body)
 await physics_frame
 await process_frame
 inspect(body,"initial_overlap")
 for i in range(12):
  body.velocity=Vector2.ZERO
  body.move_and_slide()
  await physics_frame
 inspect(body,"recovered_tangent")
 wall.queue_free()
 body.queue_free()
 await process_frame
 await process_frame
 quit()
