extends SceneTree
## PF38 directed physics tests. No campaign state, animal relocation or assets.
## --negative-direct replaces returned routes by an unsafe straight segment;
## the actual collision traversal must reject this isolated negative control.
const Route=preload("res://scripts/animal_route.gd")
var checks: int=0
var failures: Array[String]=[]
var cases: Array=[]
var negative: bool=false

func _init() -> void:
	negative="--negative-direct" in OS.get_cmdline_user_args()
	_run.call_deferred()

func check(ok: bool,message: String) -> void:
	checks+=1
	if not ok:
		failures.append(message)
		push_error("PF38_ANIMAL_ROUTE: "+message)

func _box(parent: Node2D,position_: Vector2,size: Vector2,layer: int=1) -> StaticBody2D:
	var body: StaticBody2D=StaticBody2D.new()
	body.position=position_
	body.collision_layer=layer
	body.collision_mask=0
	var shape: CollisionShape2D=CollisionShape2D.new()
	var rect: RectangleShape2D=RectangleShape2D.new()
	rect.size=size
	shape.shape=rect
	body.add_child(shape)
	parent.add_child(body)
	return body

func _bird(parent: Node2D,position_: Vector2,radius: float=2.0) -> CharacterBody2D:
	var body: CharacterBody2D=CharacterBody2D.new()
	body.position=position_
	body.collision_layer=2
	body.collision_mask=5
	body.motion_mode=CharacterBody2D.MOTION_MODE_FLOATING
	body.velocity=Vector2(3.0,-4.0)
	var shape: CollisionShape2D=CollisionShape2D.new()
	var circle: CircleShape2D=CircleShape2D.new()
	circle.radius=radius
	shape.shape=circle
	body.add_child(shape)
	parent.add_child(body)
	return body

func _scene() -> Node2D:
	var scene: Node2D=Node2D.new()
	root.add_child(scene)
	return scene

func _sync_physics() -> void:
	await physics_frame
	await process_frame

func _dispose(scene: Node2D) -> void:
	scene.queue_free()
	await process_frame
	await physics_frame

func _plan(name_: String,body: CharacterBody2D,goal: Vector2,bounds: Rect2) -> PackedVector2Array:
	var pose: Transform2D=body.global_transform
	var velocity: Vector2=body.velocity
	var mask: int=body.collision_mask
	var layer: int=body.collision_layer
	var exceptions: Array=body.get_collision_exceptions()
	var path: PackedVector2Array=Route.plan(body,goal,bounds)
	var stats: Dictionary=Route.last_stats.duplicate(true)
	stats.case=name_
	cases.append(stats)
	check(body.global_transform==pose and body.velocity==velocity,"%s: planejamento não move corpo nem altera velocidade" % name_)
	check(body.collision_mask==mask and body.collision_layer==layer and body.get_collision_exceptions()==exceptions,"%s: planejamento preserva máscara/camada/exceções" % name_)
	check(int(stats.expanded)<=Route.MAX_EXPANSIONS and int(stats.queries)<=Route.MAX_QUERIES,"%s: limites explícitos respeitados" % name_)
	if negative:
		path=PackedVector2Array([body.global_position,goal])
	return path

func _traverse(name_: String,body: CharacterBody2D,path: PackedVector2Array,goal: Vector2,bounds: Rect2) -> void:
	check(not path.is_empty(),"%s: existe rota física" % name_)
	if path.is_empty():
		return
	check(path[0]==body.global_position and path[-1]==goal,"%s: início e destino exatos" % name_)
	var inside: bool=true
	for point in path:
		inside=inside and bounds.has_point(point)
	check(inside,"%s: pontos dentro da região de busca" % name_)
	var blocked: bool=false
	# Independent consumer: actually traverse the route with the physics body,
	# instead of trusting the planner's query/cache or counting its waypoints.
	for i in range(1,path.size()):
		if body.move_and_collide(path[i]-body.global_position,false,body.safe_margin,true)!=null:
			blocked=true
			break
	check(not blocked and body.global_position.distance_to(goal)<0.02,"%s: movimento real percorre todos os trechos sem colisão" % name_)

func _obstacle() -> void:
	var scene: Node2D=_scene()
	_box(scene,Vector2(80,60),Vector2(32,48))
	var bird: CharacterBody2D=_bird(scene,Vector2(17,57))
	var goal: Vector2=Vector2(143,63)
	var bounds: Rect2=Rect2(0,0,160,120)
	await _sync_physics()
	check(bird.move_and_collide(goal-bird.global_position,true)!=null,"controle: trajeto direto encontra o obstáculo")
	var path: PackedVector2Array=_plan("obstacle",bird,goal,bounds)
	check(path.size()>2,"obstáculo exige desvio, não salto para o destino")
	_traverse("obstacle",bird,path,goal,bounds)
	await _dispose(scene)

func _portal(angle: float,closed: bool,radius: float=2.0,exception: bool=false) -> void:
	var scene: Node2D=_scene()
	var wall: Node2D=Node2D.new()
	wall.position=Vector2(100,100)
	wall.rotation=angle
	scene.add_child(wall)
	_box(wall,Vector2(0,-103.5),Vector2(6,193))
	_box(wall,Vector2(0,103.5),Vector2(6,193))
	var seal: StaticBody2D=null
	if closed:
		seal=_box(wall,Vector2.ZERO,Vector2(6,14),4 if exception else 1)
	var bird: CharacterBody2D=_bird(scene,wall.to_global(Vector2(-70,-37)),radius)
	# Both endpoints are above the opening: a direct segment crosses the wall.
	# Reaching the 14 px portal therefore exercises A*, including when rotated.
	var goal: Vector2=wall.to_global(Vector2(70,-19))
	var bounds: Rect2=Rect2(0,0,200,200)
	await _sync_physics()
	check(bird.move_and_collide(goal-bird.global_position,true)!=null,"controle: rota direta atravessaria a parede fora do vão")
	var name_: String="portal_%.2f_closed_%s_radius_%.0f" % [angle,str(closed),radius]
	var path: PackedVector2Array=_plan(name_,bird,goal,bounds)
	if closed or radius>7.0:
		check(path.is_empty(),name_+": passagem física bloqueada não produz rota")
	else:
		check(path.size()>2,name_+": planejador precisa encontrar o vão, não seguir reto")
		_traverse(name_,bird,path,goal,bounds)
	if exception:
		bird.add_collision_exception_with(seal)
		await _sync_physics()
		path=_plan("portal_with_body_exception",bird,goal,bounds)
		_traverse("portal_with_body_exception",bird,path,goal,bounds)
		check(bird.get_collision_exceptions().has(seal),"exceção de corpo preservada depois da travessia")
	await _dispose(scene)

func _blocked_goal_and_bounds() -> void:
	var scene: Node2D=_scene()
	_box(scene,Vector2(90,50),Vector2(16,20))
	var bird: CharacterBody2D=_bird(scene,Vector2(20,50))
	await _sync_physics()
	var bounds: Rect2=Rect2(0,0,120,100)
	check(_plan("goal_inside_furniture",bird,Vector2(90,50),bounds).is_empty(),"destino dentro de móvel rejeitado sem aproximar/teleportar")
	check(_plan("goal_outside_bounds",bird,Vector2(121,50),bounds).is_empty(),"destino fora dos limites rejeitado")
	var start: Vector2=bird.global_position
	var path: PackedVector2Array=_plan("already_arrived",bird,start,bounds)
	check(not path.is_empty() and path[-1]==start,"já no destino mantém ponto exato")
	var nearby: Vector2=start+Vector2(0.00002,0)
	path=_plan("subpixel_goal",bird,nearby,bounds)
	check(path.size()>=2 and path[0]==start and path[-1]==nearby,"destino próximo preserva os dois endpoints exatos")
	await _dispose(scene)

func _bounded_search() -> void:
	var scene: Node2D=_scene()
	var goal: Vector2=Vector2(1000,400)
	_box(scene,goal+Vector2(0,-20),Vector2(44,4))
	_box(scene,goal+Vector2(0,20),Vector2(44,4))
	_box(scene,goal+Vector2(-20,0),Vector2(4,44))
	_box(scene,goal+Vector2(20,0),Vector2(4,44))
	var bird: CharacterBody2D=_bird(scene,Vector2(100,400))
	await _sync_physics()
	var path: PackedVector2Array=_plan("bounded_unreachable",bird,goal,Rect2(0,0,1200,800))
	check(path.is_empty(),"destino cercado não atravessa paredes para cumprir orçamento")
	check(str(Route.last_stats.status) in ["expansion_limit","query_limit"],"busca impossível em região grande termina no limite explícito")
	await _dispose(scene)

func _recovered_contact() -> void:
	var scene: Node2D=_scene()
	# A legacy position can begin on the bottom edge of a delivery crate. Let
	# the real CharacterBody recover, without repositioning it in the planner.
	_box(scene,Vector2(80,57),Vector2(12,6))
	var bird: CharacterBody2D=_bird(scene,Vector2(80,60))
	var bounds: Rect2=Rect2(0,0,160,120)
	await _sync_physics()
	check(_plan("start_inside_furniture",bird,Vector2(100,90),bounds).is_empty(),"origem ainda sobreposta ao móvel continua bloqueada, mesmo para sair")
	for i in range(12):
		bird.velocity=Vector2.ZERO
		bird.move_and_slide()
		await physics_frame
	var gap: float=bird.global_position.y-62.0
	check(gap>0.0 and gap<bird.safe_margin,"corpo se recupera fisicamente para contato dentro da margem, fora do sólido")
	check(bird.test_move(bird.global_transform,Vector2.ZERO,null,bird.safe_margin,true),"controle: recuperação pontual com margem reporta contato residual")
	check(not bird.test_move(bird.global_transform,Vector2.ZERO,null,0.0,true),"controle: contato recuperado não sobrepõe geometria sólida")
	var goal: Vector2=Vector2(80,30)
	check(bird.test_move(bird.global_transform,goal-bird.global_position,null,bird.safe_margin,true),"controle: cruzar o móvel desde o contato continua bloqueado")
	var path: PackedVector2Array=_plan("recovered_contact_detour",bird,goal,bounds)
	check(path.size()>2,"contato recuperado consegue sair e contornar o móvel")
	_traverse("recovered_contact_detour",bird,path,goal,bounds)
	await _dispose(scene)

func _virtual_origin_and_probe() -> void:
	var scene: Node2D=_scene()
	_box(scene,Vector2(80,60),Vector2(32,48))
	var bird: CharacterBody2D=_bird(scene,Vector2(20,90))
	var origin: Vector2=Vector2(17,57)
	var goal: Vector2=Vector2(143,63)
	var bounds: Rect2=Rect2(0,0,160,120)
	await _sync_physics()
	var pose: Transform2D=bird.global_transform
	var velocity: Vector2=bird.velocity
	var physical: PackedVector2Array=Route.plan(bird,goal,bounds,origin)
	var physical_stats: Dictionary=Route.last_stats.duplicate(true)
	physical_stats.case="virtual_origin"
	cases.append(physical_stats)
	check(bird.global_transform==pose and bird.velocity==velocity,"origem virtual não desloca o corpo de apresentação")
	check(not physical.is_empty() and physical[0]==origin and physical[-1]==goal,"origem do modelo e destino preservados exatamente")
	var probe: Callable=func(a: Vector2,b: Vector2) -> bool:
		var virtual_pose: Transform2D=pose
		virtual_pose.origin=a
		return not bird.test_move(virtual_pose,b-a,null,bird.safe_margin,true)
	var probed: PackedVector2Array=Route.plan_with_probe(origin,goal,bounds,probe)
	var probe_stats: Dictionary=Route.last_stats.duplicate(true)
	probe_stats.case="same_physics_through_probe"
	cases.append(probe_stats)
	check(probed==physical,"API de modelo usa o mesmo A* e produz a mesma rota com o mesmo oráculo físico")
	check(probe_stats.expanded==physical_stats.expanded and probe_stats.queries==physical_stats.queries,"duas entradas compartilham busca e limite de consultas")
	check(bird.global_transform==pose and bird.velocity==velocity,"API por callback também preserva o corpo")
	var follower: CharacterBody2D=_bird(scene,origin)
	await _sync_physics()
	_traverse("virtual_origin",follower,physical,goal,bounds)
	check(Route.plan_with_probe(origin,goal,bounds,Callable()).is_empty(),"callback inválido rejeitado")
	await _dispose(scene)

func _run() -> void:
	await _obstacle()
	await _portal(0.0,false)
	await _portal(0.31,false)
	await _portal(0.31,true)
	await _portal(0.0,false,8.0)
	await _portal(0.0,true,2.0,true)
	await _blocked_goal_and_bounds()
	await _bounded_search()
	await _recovered_contact()
	await _virtual_origin_and_probe()
	print("PF38_ANIMAL_ROUTE ",JSON.stringify({"checks":checks,"failures":failures.size(),"negative_direct":negative,"cases":cases}))
	if failures.is_empty():
		print("PF38_ANIMAL_ROUTE_OK")
	quit(0 if failures.is_empty() else 1)
