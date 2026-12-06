extends SceneTree
const Fade=preload("res://scripts/sim/oclusao_fade.gd")

class ProbeVale extends "res://scripts/vale.gd":
	func _capture(folder: String) -> void:
		await get_tree().probe(self,folder)

var imgs: Dictionary={}

func _initialize() -> void:
	root.add_child.call_deferred(ProbeVale.new())

func alpha(sp: Sprite2D,p: Vector2) -> float:
	var key: int=sp.texture.get_instance_id()
	if not imgs.has(key): imgs[key]=sp.texture.get_image()
	var im: Image=imgs[key]
	var r: Rect2=sp.get_rect()
	var uv: Vector2=(sp.to_local(p)-r.position)/r.size
	if uv.x<0 or uv.y<0 or uv.x>=1 or uv.y>=1: return 0.0
	var xy: Vector2i=Vector2i(uv*Vector2(im.get_size()))
	return im.get_pixelv(xy).a

func probe(v: Node2D,folder: String) -> void:
	v.set_process(false)
	v.hero.set_physics_process(false)
	for n in v.npcs.values(): n.set_process(false)
	for a in v.fauna: a.paused=true
	await physics_frame
	var records: Array=[]
	var seen: Dictionary={}
	var tested: int=0
	for tree in v.trees:
		for dy in [-20,-35,-50,-65]:
			for dx in [-15,0,15]:
				var p: Vector2=(tree.node.position+Vector2(dx,dy)).round()
				if seen.has(p): continue
				seen[p]=true
				if v.hero.test_move(Transform2D(0,p),Vector2.ZERO,null,0.08,true): continue
				var cs: Array=[]
				for t in v.trees:
					if t.node.visible and Fade.deve_esmaecer(p,t.node.position.y,Fade.rect_do_sprite(t.node.get_child(0))): cs.append(t.node)
				if cs.size()<2: continue
				var entry: Vector2=Vector2.INF
				for off in [Vector2(-24,0),Vector2(24,0),Vector2(0,-24),Vector2(0,24)]:
					if not v.hero.test_move(Transform2D(0,p+off),Vector2.ZERO,null,0.08,true) and not v.hero.test_move(Transform2D(0,p+off),-off,null,0.08,true):
						entry=p+off
						break
				if entry==Vector2.INF: continue
				tested+=1
				var sum: float=0.0
				var pixels: int=0
				var stack: int=0
				var old: Vector2=v.hero.position
				v.hero.position=p
				for y in range(-36,0):
					for x in range(-12,12):
						var pt: Vector2=p+Vector2(x+0.5,y+0.5)
						if alpha(v.hero.sprite,pt)<=0.2: continue
						var tr: float=1.0
						var layers: int=0
						for n in cs:
							var a: float=alpha(n.get_child(0),pt)
							tr*=1.0-Fade.ALFA_ATRAS*a
							if a>0.8: layers+=1
						stack=maxi(stack,layers)
						sum+=tr
						pixels+=1
				v.hero.position=old
				var record: Dictionary={"position":[p.x,p.y],"approach":[entry.x,entry.y],"candidates":cs.size(),"max_opaque_layers":stack,"hero_pixels":pixels,"legacy_transmittance":sum/maxi(pixels,1),"trees":[]}
				for n in cs:
					record.trees.append({"position":[n.position.x,n.position.y],"trunk_blocked":v.hero.test_move(Transform2D(0,n.position+Vector2(0,-2)),Vector2.ZERO,null,0.08,true),"sprite_rect":str(Fade.rect_do_sprite(n.get_child(0))),"texture":n.get_child(0).texture.resource_path})
				records.append(record)
	records.sort_custom(func(a,b): return a.legacy_transmittance<b.legacy_transmittance)
	DirAccess.make_dir_recursive_absolute(folder)
	var f=FileAccess.open(folder+"/probe.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"engine":Engine.get_version_info().string,"rendered":false,"source":"real_loaded_world_and_texture_alpha","tree_count":v.trees.size(),"tested":tested,"worst":records.slice(0,12)},"\t"))
	f.close()
	print("PF41_CANOPY_PROBE ",JSON.stringify({"tree_count":v.trees.size(),"tested":tested,"worst":records.slice(0,3)}))
	quit()
