extends RefCounted
## M18 P0: oclusão do protagonista contra a arquitetura. Para cada ponto ao redor de cada construção, o herói é desenhado duas vezes (ordem normal do jogo e
## elevado acima de tudo) e as imagens são comparadas na caixa do herói. Pixels do herói perdidos com os pés À FRENTE da base da construção são defeito;
## atrás da construção a oclusão é legítima. Uso: -- --campaign --oclusao --capture-dir=<dir>  (gera oclusao.json e recortes dos casos ruins)
const Capture=preload("res://scripts/field_capture.gd")
const Pred=preload("res://scripts/sim/predio_geom.gd")

static func _image(world: Node2D) -> Image:
	await world.get_tree().process_frame
	await world.get_tree().process_frame
	await RenderingServer.frame_post_draw
	return world.get_viewport().get_texture().get_image()

static func run(world: Node2D,folder: String,only: String="") -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--oclusao-id="):
			only=a.substr(13)
	DirAccess.make_dir_recursive_absolute(folder)
	Capture._pause(world,true)
	Capture._set_time(world,11.0*60.0)
	world.hero.set_physics_process(false)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	cam.zoom=Vector2(3.0,3.0)
	var ocultos: Array=[]
	var predios: Array=[]
	for id in world.rooms:
		predios.append_array(world.rooms[id].closed)
	for n in world.actors.get_children():
		if n!=world.hero and n is CanvasItem and n.visible and not (n in predios):
			n.visible=false
			ocultos.append(n)
	var report: Array=[]
	var bad_total: int=0
	var fotos: int=0
	for b in world.data["buildings"]:
		if only!="" and str(b.id)!=only:
			continue
		var poly: PackedVector2Array=world.rooms[b.id].polygon
		var bb: Rect2=Rect2(poly[0],Vector2.ZERO)
		for p in poly:
			bb=bb.expand(p)
		var pts: Array=[]
		var y: float=bb.position.y-26.0
		while y<=bb.end.y+30.0:
			var x: float=bb.position.x-26.0
			while x<=bb.end.x+26.0:
				var p: Vector2=Vector2(x,y)
				if not Geometry2D.is_point_in_polygon(p,poly):
					var dmin: float=1e9
					for i in range(poly.size()):
						var c: Vector2=Geometry2D.get_closest_point_to_segment(p,poly[i],poly[(i+1)%poly.size()])
						dmin=minf(dmin,c.distance_to(p))
					if dmin<22.0:
						pts.append(p)
				x+=10.0
			y+=10.0
		var bad: int=0
		fotos=0
		for p in pts:
			if world.hero.test_move(Transform2D(0.0,p),Vector2.ZERO):
				continue                                  # ponto dentro de colisor: o herói nunca chega aqui
			Capture._place(world,p)
			world._update_oclusao(1.0)
			world._update_oclusao(1.0)
			world.hero.z_index=0
			var a: Image=await _image(world)
			world.hero.z_index=1000
			var c: Image=await _image(world)
			world.hero.z_index=0
			world.hero.visible=false
			var h: Image=await _image(world)
			world.hero.visible=true
			var vp: Vector2=world.get_viewport().get_visible_rect().size
			var ctr: Vector2=cam.get_screen_center_position()
			var k: float=3.0*float(a.get_height())/vp.y            # pixels de imagem por px de mundo (zoom 3 x escala da janela)
			var isz: Vector2=Vector2(a.get_width(),a.get_height())
			var s: Vector2=(Vector2(p.x-14.0,p.y-46.0)-ctr)*k+isz*0.5
			var e: Vector2=(Vector2(p.x+14.0,p.y+4.0)-ctr)*k+isz*0.5
			var soma: float=0.0
			var total: int=0
			for yy in range(maxi(0,int(s.y)),mini(a.get_height(),int(e.y))):
				for xx in range(maxi(0,int(s.x)),mini(a.get_width(),int(e.x))):
					var pc: Color=c.get_pixel(xx,yy)
					var ph: Color=h.get_pixel(xx,yy)
					var dch: float=absf(ph.r-pc.r)+absf(ph.g-pc.g)+absf(ph.b-pc.b)
					if dch<=0.06:
						continue                              # não é pixel do herói
					total+=1
					var pa: Color=a.get_pixel(xx,yy)
					soma+=minf(1.0,(absf(pa.r-ph.r)+absf(pa.g-ph.g)+absf(pa.b-ph.b))/dch)
			var vis: float=soma/float(maxi(1,total))
			var behind: bool=false                      # atrás = alguma fatia da arte ao alcance do corpo (x ± 14) tem o pé mais ao sul que os pés do herói
			for fs in world.rooms[b.id].closed:
				if fs is Sprite2D and absf(fs.position.x-p.x)<=14.0 and fs.position.y>p.y+0.5:
					behind=true
					break
			var defect: bool=vis<0.5
			if defect:
				bad+=1
				if fotos<6:
					fotos+=1
					var rect: Rect2i=Rect2i(maxi(0,int(s.x)-60),maxi(0,int(s.y)-40),mini(a.get_width()-maxi(0,int(s.x)-60),int(e.x-s.x)+120),mini(a.get_height()-maxi(0,int(s.y)-40),int(e.y-s.y)+80))
					a.get_region(rect).save_png("%s/oclusao_%s_%d_%d.png" % [folder,b.id,int(p.x),int(p.y)])
			report.append({"id":b.id,"x":snappedf(p.x,0.1),"y":snappedf(p.y,0.1),"visibilidade":snappedf(vis,0.01),"caixa":total,"atras":behind,"defeito":defect})
		bad_total+=bad
		print("M18_OCLUSAO ",b.id," pontos=",pts.size()," defeitos=",bad)
	for n in ocultos:
		if is_instance_valid(n):
			n.visible=true
	world.hero.set_physics_process(true)
	cam.zoom=z0
	var f: FileAccess=FileAccess.open(folder+"/oclusao.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"defeitos":bad_total,"pontos":report},"\t"))
	f.close()
	print("M18_OCLUSAO_TOTAL defeitos=",bad_total)
	return true

## Nós do mundo ordenado cujo desenho cobre a caixa do herói e que são desenhados DEPOIS dele (y maior): candidatos à oclusão.
static func _oclusores(world: Node2D,p: Vector2) -> Array:
	var box: Rect2=Rect2(p+Vector2(-14,-46),Vector2(28,50))
	var out: Array=[]
	for n in world.actors.get_children():
		if n==world.hero or not (n is Node2D) or n.position.y<=p.y or not n.is_visible_in_tree():
			continue
		for ch in n.get_children():
			if ch is Sprite2D and ch.texture!=null:
				var sz: Vector2=ch.texture.get_size()*ch.scale.abs()
				var r: Rect2=Rect2(n.position+ch.position,sz)
				if ch.centered:
					r.position-=sz*0.5
				if r.intersects(box):
					var tp: String=ch.texture.resource_path if not ch.texture is AtlasTexture else str(ch.texture.atlas.resource_path)+str(ch.texture.region)
					out.append({"y":snappedf(n.position.y,0.1),"base":snappedf(r.end.y,0.1),"tex":tp.get_file()})
	return out.slice(0,4)

static var CENTROS_VISAO: Array=[]
## Vista geral da propriedade (zoom 1,0, 3 centros) para planejamento e antes/depois: -- --campaign --visaogeral --capture-dir=<dir>
static func visao_geral(world: Node2D,folder: String,prefixo: String="geral") -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	Capture._pause(world,true)
	Capture._set_time(world,11.0*60.0)
	world.hero.set_physics_process(false)
	var cam: Camera2D=world.get_viewport().get_camera_2d()
	var z0: Vector2=cam.zoom
	cam.zoom=Vector2(1.0,1.0)
	var k: int=0
	for c in (CENTROS_VISAO if CENTROS_VISAO.size()>0 else [Vector2(780,330),Vector2(1180,330),Vector2(1000,560)]):
		Capture._place(world,c)
		for i in range(6):
			await world.get_tree().process_frame
		if not await Capture.save_view(world,"%s/%s_%d.png" % [folder,prefixo,k]):
			return false
		k+=1
	world.hero.set_physics_process(true)
	cam.zoom=z0
	return true
