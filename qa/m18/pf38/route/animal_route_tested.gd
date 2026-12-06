extends RefCounted
## PF38: bounded, lazy physical route planning. Points are GLOBAL coordinates,
## including the exact start and goal. Empty means no route within the limits.
## The caller owns species/access policy and replans after a goal/door change or
## a stall, never every frame. This helper does not move or reconfigure the body.
## Godot 4.6 PhysicsBody2D.test_move uses the body's shapes, mask and exceptions:
## https://docs.godotengine.org/en/4.6/classes/class_physicsbody2d.html#class-physicsbody2d-method-test-move

const GRID_PX: float=6.0
const MAX_EXPANSIONS: int=4096
const MAX_QUERIES: int=40000
const DIRECTIONS: Array[Vector2i]=[
	Vector2i(1,0),Vector2i(0,1),Vector2i(-1,0),Vector2i(0,-1),
	Vector2i(1,1),Vector2i(-1,1),Vector2i(-1,-1),Vector2i(1,-1)
]
## Diagnostics only; no body or physics resource is retained between searches.
static var last_stats: Dictionary={}

## origin lets the scene query from an authoritative model position while the
## presentation body is elsewhere. It changes only virtual query transforms.
static func plan(body: CharacterBody2D,goal: Vector2,bounds: Rect2,origin: Vector2=Vector2.INF) -> PackedVector2Array:
	var started: int=Time.get_ticks_usec()
	var ctx: Dictionary=_context("physics")
	if not is_instance_valid(body) or not body.is_inside_tree():
		return _finish(ctx,"invalid_input",PackedVector2Array(),started)
	ctx.body=body
	ctx.basis=body.global_transform
	ctx.margin=body.safe_margin
	var start: Vector2=body.global_position if origin==Vector2.INF else origin
	return _search(ctx,start,goal,bounds,started)

## Model/LOD entry point using the SAME search. The caller provides a pure,
## synchronous probe (a,b)->bool that checks the full swept body and endpoints,
## including zero-length probes. Geometry and access policy stay with caller.
static func plan_with_probe(origin: Vector2,goal: Vector2,bounds: Rect2,segment_clear: Callable) -> PackedVector2Array:
	var started: int=Time.get_ticks_usec()
	var ctx: Dictionary=_context("probe")
	if not segment_clear.is_valid():
		return _finish(ctx,"invalid_input",PackedVector2Array(),started)
	ctx.probe=segment_clear
	return _search(ctx,origin,goal,bounds,started)

static func _context(backend: String) -> Dictionary:
	return {"backend":backend,"queries":0,"cache_hits":0,"expanded":0,"query_limit":false,"cache":{}}

static func _search(ctx: Dictionary,start: Vector2,goal: Vector2,bounds: Rect2,started: int) -> PackedVector2Array:
	if not start.is_finite() or not goal.is_finite() or not bounds.position.is_finite() or not bounds.size.is_finite() or bounds.size.x<=0.0 or bounds.size.y<=0.0:
		return _finish(ctx,"invalid_input",PackedVector2Array(),started)
	if not bounds.has_point(start) or not bounds.has_point(goal):
		return _finish(ctx,"outside_bounds",PackedVector2Array(),started)
	ctx.origin=start
	ctx.bounds=bounds
	if not _clear(ctx,start,start):
		return _finish(ctx,"start_blocked",PackedVector2Array(),started)
	if not _clear(ctx,goal,goal):
		return _finish(ctx,"goal_blocked",PackedVector2Array(),started)
	if start==goal:
		return _finish(ctx,"found",PackedVector2Array([goal]),started)
	if _clear(ctx,start,goal):
		return _finish(ctx,"found_direct",PackedVector2Array([start,goal]),started)
	var first: Vector2i=Vector2i.ZERO
	var heap: Array=[]
	var costs: Dictionary={first:0.0}
	var parents: Dictionary={}
	var closed: Dictionary={}
	_heap_push(heap,[first,start.distance_to(goal),start.distance_to(goal),0.0])
	while not heap.is_empty() and int(ctx.expanded)<MAX_EXPANSIONS and not bool(ctx.query_limit):
		var entry: Array=_heap_pop(heap)
		var cell: Vector2i=entry[0]
		if closed.has(cell) or float(entry[3])>float(costs.get(cell,INF))+1e-6:
			continue
		closed[cell]=true
		ctx.expanded=int(ctx.expanded)+1
		var at: Vector2=_point(ctx,cell)
		# Connect the exact goal to nearby lattice nodes. A 6 px lattice resolves
		# the 14 px coop portal with a 2 px body without snapping either endpoint.
		if at.distance_to(goal)<=GRID_PX*1.5 and _clear(ctx,at,goal):
			var route: PackedVector2Array=_reconstruct(ctx,parents,cell,goal)
			return _finish(ctx,"found",_compact(ctx,route),started)
		for dir in DIRECTIONS:
			var next: Vector2i=cell+dir
			if closed.has(next):
				continue
			var to: Vector2=_point(ctx,next)
			if not bounds.has_point(to):
				continue
			var cost: float=float(costs[cell])+Vector2(dir).length()*GRID_PX
			if cost>=float(costs.get(next,INF))-1e-6:
				continue
			# No diagonal corner cutting: both orthogonal exits and the whole
			# diagonal must be physically clear for this same body.
			if dir.x!=0 and dir.y!=0:
				if not _clear(ctx,at,_point(ctx,cell+Vector2i(dir.x,0))) or not _clear(ctx,at,_point(ctx,cell+Vector2i(0,dir.y))):
					continue
			if not _clear(ctx,at,to):
				continue
			costs[next]=cost
			parents[next]=cell
			var h: float=to.distance_to(goal)
			_heap_push(heap,[next,cost+h,h,cost])
	var reason: String="query_limit" if bool(ctx.query_limit) else "expansion_limit" if int(ctx.expanded)>=MAX_EXPANSIONS else "unreachable"
	return _finish(ctx,reason,PackedVector2Array(),started)

static func _point(ctx: Dictionary,cell: Vector2i) -> Vector2:
	return Vector2(ctx.origin)+Vector2(cell)*GRID_PX

static func _clear(ctx: Dictionary,a: Vector2,b: Vector2) -> bool:
	# Directional key preserves one-way physics semantics. Cache lasts one plan.
	var key: Vector4=Vector4(a.x,a.y,b.x,b.y)
	var cache: Dictionary=ctx.cache
	if cache.has(key):
		ctx.cache_hits=int(ctx.cache_hits)+1
		return bool(cache[key])
	if int(ctx.queries)>=MAX_QUERIES:
		ctx.query_limit=true
		return false
	ctx.queries=int(ctx.queries)+1
	var clear: bool
	if ctx.has("probe"):
		var probe: Callable=ctx.probe
		clear=bool(probe.call(a,b))
	else:
		var pose: Transform2D=ctx.basis
		pose.origin=a
		var body: CharacterBody2D=ctx.body
		# A recovered body can rest just inside safe_margin without overlapping
		# the solid. Point checks reject actual penetration at margin 0; treating
		# the recovery shell as a blocked start would trap an otherwise free body.
		# Every moving segment still uses the real margin and reports recovery,
		# so leaving contact never grants permission to cross furniture or walls.
		var margin: float=0.0 if a==b else float(ctx.margin)
		clear=not body.test_move(pose,b-a,null,margin,true)
	cache[key]=clear
	return clear

static func _reconstruct(ctx: Dictionary,parents: Dictionary,cell: Vector2i,goal: Vector2) -> PackedVector2Array:
	var points: Array[Vector2]=[_point(ctx,cell)]
	var cursor: Vector2i=cell
	while parents.has(cursor):
		cursor=parents[cursor]
		points.append(_point(ctx,cursor))
	points.reverse()
	var result: PackedVector2Array=PackedVector2Array(points)
	if result[-1]!=goal:
		result.append(goal)
	else:
		result[-1]=goal
	return result

static func _compact(ctx: Dictionary,route: PackedVector2Array) -> PackedVector2Array:
	var out: PackedVector2Array=PackedVector2Array([route[0]])
	var at: int=0
	while at<route.size()-1:
		var next: int=at+1
		for candidate in range(route.size()-1,at+1,-1):
			if bool(ctx.query_limit):
				# The original adjacent segments were already swept and are safe.
				return route
			if _clear(ctx,route[at],route[candidate]):
				next=candidate
				break
		out.append(route[next])
		at=next
	return out

static func _before(a: Array,b: Array) -> bool:
	if float(a[1])!=float(b[1]):
		return float(a[1])<float(b[1])
	if float(a[2])!=float(b[2]):
		return float(a[2])<float(b[2])
	var ca: Vector2i=a[0]
	var cb: Vector2i=b[0]
	return ca.y<cb.y or (ca.y==cb.y and ca.x<cb.x)

static func _heap_push(heap: Array,entry: Array) -> void:
	heap.append(entry)
	var index: int=heap.size()-1
	while index>0:
		var parent: int=floori(float(index-1)*0.5)
		if not _before(heap[index],heap[parent]):
			break
		var tmp: Array=heap[parent]
		heap[parent]=heap[index]
		heap[index]=tmp
		index=parent

static func _heap_pop(heap: Array) -> Array:
	var first: Array=heap[0]
	var tail: Array=heap.pop_back()
	if heap.is_empty():
		return first
	heap[0]=tail
	var index: int=0
	while index*2+1<heap.size():
		var child: int=index*2+1
		if child+1<heap.size() and _before(heap[child+1],heap[child]):
			child+=1
		if not _before(heap[child],heap[index]):
			break
		var tmp: Array=heap[index]
		heap[index]=heap[child]
		heap[child]=tmp
		index=child
	return first

static func _finish(ctx: Dictionary,status: String,route: PackedVector2Array,started: int) -> PackedVector2Array:
	var length: float=0.0
	for i in range(1,route.size()):
		length+=route[i-1].distance_to(route[i])
	last_stats={"status":status,"backend":str(ctx.backend),"expanded":int(ctx.expanded),"queries":int(ctx.queries),"cache_hits":int(ctx.cache_hits),"path_points":route.size(),"path_length_px":length,"elapsed_us":Time.get_ticks_usec()-started,"grid_px":GRID_PX,"max_expansions":MAX_EXPANSIONS,"max_queries":MAX_QUERIES}
	return route
