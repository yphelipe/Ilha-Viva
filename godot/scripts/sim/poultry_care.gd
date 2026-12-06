extends RefCounted
## PF38: one spatial contract for owned poultry, used by scene and simulation.
## Destinations come from the current map. No positions, stocks or save fields
## are changed here; camp.coop in older saves is not a remote feeding radius.
const FIELD_PATH="res://data/field.json"
const INTERIOR_PATH="res://data/interior_layout.json"
const FEED_REACH: float=8.0
const FEED_APPROACH: Vector2=Vector2(0.0,6.0)
const DOOR_APPROACH: float=8.0
const DAY_START: float=6.0
const DAY_END: float=19.5
const BODY_RADIUS: float=2.0  # physical poultry foot, not the engine's recovery margin
const AnimalRoute=preload("res://scripts/animal_route.gd")
static var _geometry: Dictionary={}
static var _field: Dictionary={}
static var _rooms: Dictionary={}
static var _solids: Array=[]
static var _solids_ready: bool=false

static func _point(value) -> Vector2:
	if value is Array and value.size()>=2:
		return Vector2(float(value[0]),float(value[1]))
	return Vector2.INF

static func geometry() -> Dictionary:
	if not _geometry.is_empty():
		return _geometry
	var field=JSON.parse_string(FileAccess.get_file_as_string(FIELD_PATH))
	var layout=JSON.parse_string(FileAccess.get_file_as_string(INTERIOR_PATH))
	if not field is Dictionary or not layout is Dictionary:
		return {}
	var room: Dictionary=layout.get("rooms",{}).get("galinheiro",{})
	if room.is_empty():
		return {}
	var floor: PackedVector2Array=PackedVector2Array()
	for p in room.get("floor",[]):
		floor.append(_point(p))
	var shelter: Vector2=_point(room.get("wake",[]))
	var door_a: Vector2=_point(room.get("door",{}).get("a",[]))
	var door_b: Vector2=_point(room.get("door",{}).get("b",[]))
	var feeder: Vector2=Vector2.INF
	for prop in field.get("props",[]):
		if str(prop.get("kind",""))=="comedouro":
			feeder=Vector2(float(prop.x),float(prop.y))
			break
	if floor.size()<3 or not shelter.is_finite() or not door_a.is_finite() or not door_b.is_finite() or not feeder.is_finite():
		return {}
	var midpoint: Vector2=(door_a+door_b)*0.5
	var edge: Vector2=door_b-door_a
	var inward: Vector2=Vector2(-edge.y,edge.x).normalized()
	if inward.dot(shelter-midpoint)<0.0:
		inward=-inward
	_geometry={"floor":floor,"shelter":shelter,"feeder":feeder,"feeding_point":feeder+FEED_APPROACH,
		"door":{"a":door_a,"b":door_b,"inside":midpoint+inward*DOOR_APPROACH,"outside":midpoint-inward*DOOR_APPROACH}}
	_field=field
	_rooms=layout.get("rooms",{})
	return _geometry

static func is_owned(a: Dictionary) -> bool:
	return str(a.get("kind","")) in ["hen","rooster"] and str(a.get("owner",""))!=""

static func repaired(camp: Dictionary) -> bool:
	return str(camp.get("structures",{}).get("galinheiro",{}).get("state",""))=="reparado"

static func inside_coop(_camp: Dictionary,position: Vector2) -> bool:
	var g: Dictionary=geometry()
	return not g.is_empty() and position.is_finite() and Geometry2D.is_point_in_polygon(position,g.floor)

static func feeding_point(_camp: Dictionary) -> Vector2:
	return geometry().get("feeding_point",Vector2.INF)

static func shelter_point(_camp: Dictionary) -> Vector2:
	return geometry().get("shelter",Vector2.INF)

static func doorway(_camp: Dictionary) -> Dictionary:
	return geometry().get("door",{}).duplicate()

static func can_feed(farm: Dictionary,a: Dictionary) -> bool:
	var camp: Dictionary=farm.get("campaign",{})
	if not is_owned(a) or not bool(a.get("alive",false)) or bool(a.get("away",false)) or not repaired(camp) or float(camp.get("trough",{}).get("C",0.0))<=1e-7:
		return false
	var position: Vector2=Vector2(float(a.x),float(a.y))
	var target: Vector2=feeding_point(camp)
	# The real trough is outside. A bird inside cannot eat through a wall,
	# while a bird outside can eat with the coop door either open or closed.
	return target.is_finite() and not inside_coop(camp,position) and position.distance_to(target)<=FEED_REACH

static func sheltered(farm: Dictionary,a: Dictionary) -> bool:
	var camp: Dictionary=farm.get("campaign",{})
	return is_owned(a) and bool(a.get("alive",false)) and not bool(a.get("away",false)) and repaired(camp) and inside_coop(camp,Vector2(float(a.x),float(a.y)))

static func protected(farm: Dictionary,a: Dictionary) -> bool:
	return sheltered(farm,a) and not bool(farm.campaign.get("doors",{}).get("galinheiro",false))

static func desired_target(farm: Dictionary,a: Dictionary,hour: float,wants_food: bool=true) -> Vector2:
	var camp: Dictionary=farm.get("campaign",{})
	if not is_owned(a) or not bool(a.get("alive",false)) or bool(a.get("away",false)) or not repaired(camp):
		return Vector2.INF
	var target: Vector2=Vector2.INF
	if hour<DAY_START or hour>=DAY_END:
		target=shelter_point(camp)
	elif wants_food and float(camp.get("trough",{}).get("C",0.0))>1e-7:
		target=feeding_point(camp)
	if target.is_finite() and not bool(camp.get("doors",{}).get("galinheiro",false)):
		var inside: bool=inside_coop(camp,Vector2(float(a.x),float(a.y)))
		if inside!=inside_coop(camp,target):
			var door: Dictionary=doorway(camp)
			return door.get("inside" if inside else "outside",Vector2.INF)
	return target

static func _polygon(raw: Array) -> PackedVector2Array:
	var out: PackedVector2Array=PackedVector2Array()
	for p in raw:
		out.append(_point(p))
	return out

static func _box(center: Vector2,size: Vector2) -> PackedVector2Array:
	var h: Vector2=size*0.5
	return PackedVector2Array([center-h,center+Vector2(h.x,-h.y),center+h,center+Vector2(-h.x,h.y)])

static func _obstacle(points: PackedVector2Array,filled: bool) -> Dictionary:
	var bounds: Rect2=Rect2(points[0],Vector2.ZERO)
	for p in points:
		bounds=bounds.expand(p)
	return {"points":points,"filled":filled,"bounds":bounds}

## Canonical, conservative fallback for model-only/offline simulations. The
## running scene supplies its physical planner to WorldSim, because additional
## procedural decoration and facade silhouettes are not described by field.json.
## This callback never substitutes for test_move validation of the actual scene.
static func _canonical_solids() -> Array:
	if _solids_ready:
		return _solids
	if geometry().is_empty():
		return []
	for building in _field.get("buildings",[]):
		if str(building.id)!="galinheiro":
			_solids.append(_obstacle(_polygon(building.corners),true))
		else:
			for wall in building.walls:
				_solids.append(_obstacle(_polygon(wall),false))
			_geometry["gate"]=_polygon([building.walls[0][1],building.walls[1][0]])
	for id in _rooms:
		var room: Dictionary=_rooms[id]
		if id!="galinheiro":
			if bool(room.get("povoado",false)):
				_solids.append(_obstacle(_polygon(room.floor),true))
			continue
		for item in room.get("items",[]):
			if item.get("polygon",[]).size()>=3:
				_solids.append(_obstacle(_polygon(item.polygon),true))
	for solid in _field.get("solid",[]):
		var center: Vector2=Vector2(float(solid.x),float(solid.y)-float(solid.depth)*0.5)
		var size: Vector2=Vector2(float(solid.hw)*2.0+6.0,float(solid.depth)+6.0)
		_solids.append(_obstacle(_box(center,size),true))
	for prop in _field.get("props",[]):
		var frame: Array=prop.frames[int(prop.get("frame",0))]
		_solids.append(_obstacle(_box(Vector2(float(prop.x),float(prop.y)-3.0),Vector2(float(frame[1])-2.0,6.0)),true))
	_solids_ready=true
	return _solids

static func route_bounds(origin: Vector2,goal: Vector2) -> Rect2:
	var size: Array=_field.get("size",[1536.0,784.0])
	var map_bounds: Rect2=Rect2(Vector2(4.0,4.0),Vector2(float(size[0])-8.0,float(size[1])-8.0))
	return Rect2(origin,Vector2.ZERO).expand(goal).grow(80.0).intersection(map_bounds)

static func _route_solids(camp: Dictionary,bounds: Rect2) -> Array:
	var solids: Array=[]
	for obstacle in _canonical_solids():
		if bounds.intersects(Rect2(obstacle.bounds).grow(BODY_RADIUS)):
			solids.append(obstacle)
	if not bool(camp.get("doors",{}).get("galinheiro",false)) and repaired(camp):
		var gate: PackedVector2Array=geometry().get("gate",PackedVector2Array())
		if gate.size()==2:
			solids.append(_obstacle(gate,false))
	var delivery: Dictionary=camp.get("delivery",{})
	if delivery.has("x") and delivery.has("y"):
		# The delivery box uses this same foot in CampaignScene. Old overlapping
		# positions remain untouched; only the physical scene can depenetrate them.
		solids.append(_obstacle(_box(Vector2(float(delivery.x),float(delivery.y)-3.0),Vector2(12.0,6.0)),true))
	return solids

static func _edge_clear(a: Vector2,b: Vector2,c: Vector2,d: Vector2) -> bool:
	if Geometry2D.segment_intersects_segment(a,b,c,d)!=null:
		return false
	var distance: float=minf(a.distance_to(Geometry2D.get_closest_point_to_segment(a,c,d)),b.distance_to(Geometry2D.get_closest_point_to_segment(b,c,d)))
	distance=minf(distance,c.distance_to(Geometry2D.get_closest_point_to_segment(c,a,b)))
	distance=minf(distance,d.distance_to(Geometry2D.get_closest_point_to_segment(d,a,b)))
	return distance>BODY_RADIUS

static func _clear(solids: Array,a: Vector2,b: Vector2) -> bool:
	if not a.is_finite() or not b.is_finite():
		return false
	var sweep: Rect2=Rect2(a,Vector2.ZERO).expand(b).grow(BODY_RADIUS)
	for obstacle in solids:
		if not sweep.intersects(Rect2(obstacle.bounds).grow(BODY_RADIUS)):
			continue
		var points: PackedVector2Array=obstacle.points
		if bool(obstacle.filled) and (Geometry2D.is_point_in_polygon(a,points) or Geometry2D.is_point_in_polygon(b,points)):
			return false
		var edges: int=points.size() if bool(obstacle.filled) else points.size()-1
		for i in range(edges):
			if not _edge_clear(a,b,points[i],points[(i+1)%points.size()]):
				return false
	return true

static func segment_clear(camp: Dictionary,a: Vector2,b: Vector2) -> bool:
	if geometry().is_empty():
		return false
	return _clear(_route_solids(camp,Rect2(a,Vector2.ZERO).expand(b).grow(BODY_RADIUS*2.0)),a,b)

static func route(camp: Dictionary,origin: Vector2,goal: Vector2) -> PackedVector2Array:
	if geometry().is_empty() or not origin.is_finite() or not goal.is_finite():
		return PackedVector2Array()
	var bounds: Rect2=route_bounds(origin,goal)
	var solids: Array=_route_solids(camp,bounds)
	return AnimalRoute.plan_with_probe(origin,goal,bounds,func(a: Vector2,b: Vector2) -> bool: return _clear(solids,a,b))
