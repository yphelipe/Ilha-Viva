extends SceneTree
## Diagnostic used for the PF41 graph baseline. This is deliberately not a
## success gate: it reports the full graph, including routes outside this task.
## Dynamic actors remain in the mask, matching the original baseline corpus;
## each hit records its class so Player hits are not called static defects.
const Mor=preload("res://scripts/sim/moradores.gd")
class ProbeWorld extends "res://scripts/vale.gd":
	func _capture_mode() -> bool: return true
func _init() -> void: run.call_deferred()
func point(p: Vector2) -> Array: return [p.x,p.y]
func run() -> void:
	var report: String="user://pf41_graph_physics.json"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--report="): report=arg.trim_prefix("--report=")
	var world=ProbeWorld.new()
	root.add_child(world)
	await process_frame
	await process_frame
	world.set_process(false)
	world.hero.set_physics_process(false)
	world._setup_residents()
	for n in world.npcs.values(): n.set_process(false)
	for a in world.fauna: a.paused=true
	var probe=CharacterBody2D.new()
	probe.collision_layer=0
	probe.collision_mask=1
	var shape=CollisionShape2D.new()
	var circle=CircleShape2D.new()
	circle.radius=2.5
	shape.shape=circle
	probe.add_child(shape)
	world.add_child(probe)
	await physics_frame
	await physics_frame
	var blocked: Array=[]
	var edges: Array=Mor.defs().grafo.arestas
	for e in edges:
		var a: Vector2=Mor.node_pos(e[0])
		var b: Vector2=Mor.node_pos(e[1])
		var hit=KinematicCollision2D.new()
		if probe.test_move(Transform2D(0.0,a),b-a,hit,0.0,true):
			var collider=hit.get_collider()
			blocked.append({"nodes":e,"from":point(a),"to":point(b),"hit":point(hit.get_position()),"collider":str(collider),"class":collider.get_class(),"collider_position":point(collider.global_position)})
	var out={"engine":Engine.get_version_info().string,"radius":2.5,"edges":edges.size(),"blocked":blocked,"physics":"real scene collision mask 1","dynamic_actors_excluded":false,"graph_sha256":FileAccess.get_sha256(Mor.GRAFO_M17)}
	var f=FileAccess.open(report,FileAccess.WRITE)
	if f==null:
		push_error("Could not write graph probe: "+report)
		quit(1)
		return
	f.store_string(JSON.stringify(out,"\t")+"\n")
	f.close()
	print("PF41_GRAPH_DIAGNOSTIC ",JSON.stringify({"edges":edges.size(),"blocked":blocked.size(),"engine":out.engine,"report":report}))
	world.queue_free()
	await process_frame
	quit()
