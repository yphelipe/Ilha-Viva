extends Node2D
## M04 Vale do Amieiro: one global clock (WorldSim) drives climate, soil,
## garden, freshwater and fauna; this scene only presents and forwards input.
const DATA = "res://data/field.json"
const SAVE_PATH = "user://ilha_viva.save"
const PlayerScript = preload("res://scripts/player.gd")
const TouchScript = preload("res://scripts/touch.gd")
const AnimalScript = preload("res://scripts/animal.gd")
const Estacoes = preload("res://scripts/estacoes.gd")
const Prefs = preload("res://scripts/prefs.gd")
const AguaViva = preload("res://scripts/agua_viva.gd")
const OclusaoFade = preload("res://scripts/sim/oclusao_fade.gd")
const OclusaoPred = preload("res://scripts/sim/predio_geom.gd")
const Previsao = preload("res://scripts/sim/previsao.gd")
const Layout = preload("res://scripts/sim/layout_m15.gd")
const UiLayout = preload("res://scripts/ui_layout.gd")
const UiClock = preload("res://scripts/ui_clock.gd")
const FaunaRegional = preload("res://scripts/sim/fauna_regional.gd")
const Visitante = preload("res://scripts/visitante.gd")
const Aquatic = preload("res://scripts/aquatic.gd")
const Capture = preload("res://scripts/field_capture.gd")
const WorldSim = preload("res://scripts/sim/world_sim.gd")
const WorldTime = preload("res://scripts/sim/world_time.gd")
const Fauna = preload("res://scripts/sim/fauna_eco.gd")
const PoultryCare = preload("res://scripts/sim/poultry_care.gd")
const AnimalRoute = preload("res://scripts/animal_route.gd")
const Farm = preload("res://scripts/sim/farm.gd")
const Climate = preload("res://scripts/sim/climate.gd")
const Save = preload("res://scripts/sim/save_store.gd")
const Decor = preload("res://scripts/world_decor.gd")
const RigDb = preload("res://scripts/sim/rig_db.gd")
const Appearance = preload("res://scripts/sim/appearance.gd")
const CampScene = preload("res://scripts/campaign_scene.gd")
const CampMenu = preload("res://scripts/campaign_menu.gd")
const SPEEDS = [1.0,10.0,60.0]
const CROP = ["#41583b","#66854e","#abb572"]

var fixture: Dictionary = {}
var fauna: Array = []
var data: Dictionary = {}
var textures: Dictionary = {}
var actors: Node2D
var ground: Node2D
var water_polys: Array=[]
var shallow_fords: Array=[]
var water_state: String="terra"
var water_block_t: float=-99.0        # ultimo aviso de agua funda bloqueada (exausto)
var water_hint_t: float=0.0
const AguaHero=preload("res://scripts/sim/agua_hero.gd")
const Atlas=preload("res://scripts/sim/atlas.gd")
const SoloVivo=preload("res://scripts/sim/solo_vivo.gd")
var ambiente
var hint_label: Label
var solo_mat: ShaderMaterial
var solo_timer: float=0.0
var solo_last_pos: Vector2=Vector2.ZERO
var solo_wear_tex: ImageTexture
var solo_coarse_tex: ImageTexture
var solo_reg_tex: ImageTexture
var solo_reg_wear: ImageTexture
var solo_reg_mat: ShaderMaterial
var ground_sprite: Sprite2D
var ground2_sprite: Sprite2D
var ground_extra: Dictionary={}      # M17: id da região (2..4) -> Sprite2D do piso
var village_doors: Dictionary={}      # M16: porta (ponto de chegada) de cada lote do povoado, em coordenadas do mundo
var hero: CharacterBody2D
var rooms: Dictionary = {}
var interior: Dictionary = {}     # M06 interior layout (furniture on the real scale; footprint colliders); empty = legacy interiors
var active_room: String = ""
var status: Label
var info: Label
var stock_label: Label
var message: Label
var speed_button: Button
var smoke: bool = false
var failed: bool = false
var sim = null
var speed_index: int = 0
var season_shown: int = -1
var trees: Array = []
var props: Dictionary = {}
var beds: Node2D
var shade: CanvasModulate
var rain: CPUParticles2D
var nodes_by_eco: Dictionary = {}
var message_time: float = 0.0
var selected_plot: int = -1
var discovery_t: float=0.0
const RuralProgress=preload("res://scripts/sim/progress.gd")
var autosave_day: int = -1
var touch: Control
var hud_labels: Array=[]
var hud_bar: Control
var world_hud: Control
var _modal_blocked: bool=false
var agua_viva: Node2D
var visit_day: int=-1
var visit_plan: Array=[]
var visit_nodes: Array=[]
var visit_seen_t: float=0.0
var sync_timer: float = 0.0
var decor = null
var camps = null
var menu = null
var fences: Array = []
var ui_layer: CanvasLayer
var money_label: Label
var menu_button: Button

class CropBeds extends Node2D:
	## Tilled beds and crop plants from the world-art lot; stage follows the real
	## legume pool / growth progress of each scientific cell.
	var vale
	const CropModel=preload("res://scripts/sim/campaign.gd")
	func _draw() -> void:
		if vale==null or vale.sim==null or vale.decor==null:
			return
		var farm: Dictionary=vale.sim.state.farm
		for p in farm.garden.plots:
			var index: int=int(p.index)
			var pt: Array=vale.data.garden[str(index)]
			var x: float=pt[0]
			var y: float=pt[1]
			var soil: Dictionary=farm.world.cells[index].soil
			var kind: int=2 if soil.snow>1.0 else (1 if soil.water>65 else 0)
			var bt: Texture2D=vale.decor.tex("bed_%d" % kind)
			draw_texture(bt,Vector2(roundf(x-bt.get_width()*0.5),roundf(y-3)))
			if p.plantedDay!=null:
				var st=CropModel.crop_progress(vale.sim.state,index) if farm.has("campaign") else Farm.crop_status(farm,index)
				var cinfo=farm.get("campaign",{}).get("plots",{}).get(str(index),{}) if farm.has("campaign") else {}
				var cname: String={"lettuce":"alface","bean":"feijao","carrot":"cenoura","tomato":"tomate"}.get(str(cinfo.get("crop","")) if cinfo is Dictionary else "","")
				var stg: int=3 if st.kind=="ready" else (1 if st.progress<0.3 else 2 if st.progress<0.7 else 2)
				if st.kind=="frozen":
					stg=1
				var ct: Texture2D=vale.decor.tex_or_null("cult_%s_%d" % [cname,stg]) if cname!="" else null
				var dim: Color=Color(0.78,0.86,0.95) if st.kind=="frozen" else Color.WHITE
				if ct!=null:
					# M15: sprites PixelLab por espécie e estágio, em fileiras do canteiro (pé da planta ancorado no solo)
					for row in range(3):
						for j in range(5):
							var xx: float=roundf(x-22+j*10+(row%2)*4)
							var yy: float=roundf(y+row*7+4)
							draw_texture(ct,Vector2(xx-ct.get_width()*0.5,yy-ct.get_height()),dim)
				else:
					var stage: int=4 if st.kind=="frozen" else (3 if st.kind=="ready" else (0 if st.progress<0.3 else 1 if st.progress<0.7 else 2))
					var ct2: Texture2D=vale.decor.tex("crop_%d" % stage)
					for row in range(4):
						var start: float=roundf(x-21+row*2)
						var yy2: float=roundf(y+row*5+2)
						for j in range(6):
							var xx2: float=start+3+j*7
							draw_texture(ct2,Vector2(xx2-7,yy2-12))
			if index==vale.selected_plot:
				var cs=CropModel.crop_progress(vale.sim.state,index) if farm.has("campaign") else Farm.crop_status(farm,index)
				var col: Color=Color("#e4ce78") if cs.kind=="ready" else Color("#a6d5e4") if cs.kind=="frozen" else Color("#faf1c3")
				var rect: Rect2=Rect2(roundf(x-30),roundf(y-8),60,32)
				for corner in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(1,1)]:
					var q: Vector2=rect.position+rect.size*corner
					var inward: Vector2=Vector2.ONE-corner*2.0
					draw_line(q,q+Vector2(inward.x*7,0),col,1.0)
					draw_line(q,q+Vector2(0,inward.y*7),col,1.0)

## M17 marcos de boot (P0 APK): duração acumulada e memória em cada etapa; vai ao console/logcat e a user://boot_log.txt (recuperável pelo aparelho).
var boot_t0: int=0
var boot_marks: Array=[]
var boot_layer: CanvasLayer
var boot_text: Label
const BOOT_ROTULOS={"inicio":"Abrindo o vale…","json_field":"Lendo o mapa…","layout_atlas":"Planejando o território…","chao_4_regioes":"Pintando o chão das quatro regiões…","predios_paredes":"Erguendo as construções…","sprites_interiores":"Arrumando os interiores…","agua_polis":"Guiando o córrego…","heroi_camera":"Chamando o fazendeiro…","decor_setup":"Plantando árvores e flores…","ui":"Montando a interface…","start_world":"Despertando os animais…","audio_titulo":"Quase pronto…"}
var boot_ready_ms: int=-1          ## M17: ms do início ao "pronto" (orçamento de arranque verificado no smoke)
## M17 P0: tela de carregamento com progresso REAL (a splash do Godot ficava parada enquanto o mundo era montado). Desenha um quadro a cada etapa; some em "pronto".
func _boot_overlay(label: String) -> void:
	if DisplayServer.get_name()=="headless" or smoke or _capture_mode():
		return
	if label=="pronto":
		if boot_layer!=null:
			boot_layer.queue_free()
			boot_layer=null
		return
	if boot_layer==null:
		boot_layer=CanvasLayer.new()
		boot_layer.layer=100
		var bg: ColorRect=ColorRect.new()
		bg.color=Color(0.08,0.13,0.09)
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		boot_layer.add_child(bg)
		boot_text=Label.new()
		boot_text.set_anchors_preset(Control.PRESET_FULL_RECT)
		boot_text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		boot_text.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		boot_text.add_theme_font_size_override("font_size",16)
		bg.add_child(boot_text)
		add_child(boot_layer)
	boot_text.text="Ilha Viva\n\n%s" % BOOT_ROTULOS.get(label,"Carregando…")
	RenderingServer.force_draw(false)
	for ua in OS.get_cmdline_user_args():                       # evidência: --boot-shot=<pasta> grava o quadro de cada etapa do carregamento
		if ua.begins_with("--boot-shot="):
			DirAccess.make_dir_recursive_absolute(ua.get_slice("=",1))
			get_viewport().get_texture().get_image().save_png("%s/boot_%s.png" % [ua.get_slice("=",1),label])

var booting: bool=false
func _boot_step(label: String) -> void:
	_boot_mark(label)
	if booting:
		await get_tree().process_frame

func _boot_mark(label: String) -> void:
	var now: int=Time.get_ticks_msec()
	if boot_t0==0:
		boot_t0=now
	if label=="pronto":
		boot_ready_ms=now-boot_t0
	_boot_overlay(label)
	var rec: String="M17_BOOT %-22s +%5d ms  mem=%.0f MB  nos=%d" % [label,now-boot_t0,OS.get_static_memory_usage()/1048576.0,int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))]
	boot_marks.append(rec)
	print(rec)
	var f=FileAccess.open("user://boot_log.txt",FileAccess.WRITE if boot_marks.size()==1 else FileAccess.READ_WRITE)
	if f!=null:
		f.seek_end()
		f.store_line(rec)
		f.close()

func _ready() -> void:
	smoke = "--smoke" in OS.get_cmdline_user_args()
	booting = DisplayServer.get_name()!="headless" and not smoke and not _capture_mode()      # M17 P0: carregamento em etapas (um quadro entre elas) com tela de progresso
	await _boot_step("inicio")
	title_pending = not smoke and not _capture_mode()
	var file = FileAccess.open(DATA, FileAccess.READ)
	if file == null:
		push_error("Execute tools/import_campo20_godot.py antes de abrir o projeto.")
		get_tree().quit(2)
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		get_tree().quit(2)
		return
	data = parsed
	await _boot_step("json_field")
	Layout.apply(data)        # M15: clareiras do pomar e do pasto (layout em dados versionados)
	await _boot_step("layout_atlas")
	ground = Node2D.new()
	ground.name = "Terrain"
	ground.z_index = -2
	add_child(ground)
	actors = Node2D.new()
	actors.name = "YSortedWorld"
	actors.y_sort_enabled = true
	add_child(actors)
	# M17: região 1 usa ground1_* (arte aprovada + trilhas de acesso novas) quando existe; regiões 2, 3 e 4 (povoado, campos baixos, mata alta) em 2x2, mesmo compositor e estações
	var g1: String="ground1_s0.png" if ResourceLoader.exists("res://data/ground1_s0.png") else "ground_s0.png"
	ground_sprite = _make_sprite(ground, {"file":g1,"x":0,"y":0,"left":0,"top":0}).get_child(0)
	for rid in [2,3,4]:
		var ox: int=1536 if (rid==2 or rid==4) else 0
		var oy: int=784 if rid>=3 else 0
		if float(data.size[0])>float(ox)+1.0 and float(data.size[1])>float(oy)+1.0 and ResourceLoader.exists("res://data/ground%d_s0.png" % rid):
			var gs: Sprite2D=_make_sprite(ground, {"file":"ground%d_s0.png" % rid,"x":ox,"y":oy,"left":ox,"top":oy}).get_child(0)
			ground_extra[rid]=gs
			if rid==2:
				ground2_sprite=gs
	await _boot_step("chao_4_regioes")
	beds = CropBeds.new()
	beds.vale = self
	beds.z_index = -1
	add_child(beds)
	if FileAccess.file_exists("res://data/interior_layout.json"):
		var il=JSON.parse_string(FileAccess.get_file_as_string("res://data/interior_layout.json"))
		if il is Dictionary:
			interior=il.rooms
	for room in data["buildings"]:
		var polygon = PackedVector2Array()
		for p in room["corners"]:
			polygon.append(_v(p))
		rooms[room["id"]] = {"polygon":polygon,"closed":[],"open":[],"label":room["label"]}
		for wall in room["walls"]:
			_segment(_v(wall[0]), _v(wall[1]))
		if not interior.has(room["id"]):
			for o in room["objects"]:
				_box(Vector2(o.x, o.y - o.h / 4.0), Vector2(o.w + 4, o.h / 2.0 + 4))
	for rid in interior:
		if bool(interior[rid].get("povoado",false)) and not rooms.has(rid):
			_sala_povoado(rid)
	_selar_portas_animais()
	await _boot_step("predios_paredes")
	for e in data["sprites"]:
		if e.has("room") and interior.has(e.room) and str(e.get("file","")).begins_with(str(e.room)+"_furniture"):
			continue     # replaced by the M06 interior layout
		var layer: Node2D = ground if e.get("floor",false) else actors
		var node = _make_sprite(layer,e)
		if e.has("room"):
			var group: String = "open" if e.get("open",false) else "closed"
			rooms[e.room][group].append(node)
			node.visible = group == "closed"
		if e.has("tree"):
			trees.append({"node":node,"e":e})
		if e.has("fence"):
			fences.append({"node":node,"body":null,"pos":Vector2(e.fence[0],e.fence[1]),"garden":false})
	for rid in interior:
		for it in interior[rid].items:
			var fnode=_make_sprite(actors,{"file":it.file,"x":it.x,"y":it.y,"left":it.left,"top":it.top})
			fnode.visible=false
			rooms[rid].open.append(fnode)
			if it.polygon.is_empty():
				continue                       # decoração de chão (tapete): sem colisão
			var fbody=StaticBody2D.new()
			var fshape=CollisionPolygon2D.new()
			var pts=PackedVector2Array()
			for pp in it.polygon:
				pts.append(Vector2(pp[0],pp[1]))
			fshape.polygon=pts
			fbody.add_child(fshape)
			add_child(fbody)
	for rid in interior:
		if not interior[rid].has("paredes"):
			continue
		# M18: paredes de corte do interior, em fatias ordenadas pelo pé de cada coluna (mesma regra das fachadas); só aparecem com o herói dentro
		var pw: Dictionary=interior[rid].paredes
		for camada in ["fundo","frente"]:
			var ptex: Texture2D=_texture(pw[camada])
			if ptex!=null:
				for psp in OclusaoPred.fatias(ptex,Vector2(float(pw.left),float(pw.top))):
					psp.visible=false
					actors.add_child(psp)
					rooms[rid].open.append(psp)
	await _boot_step("sprites_interiores")
	for e in data["solid"]:
		var sb=_box(Vector2(e.x,e.y-e.depth/2.0),Vector2(2*e.hw+6,e.depth+6))
		if e.get("name","")=="cerca":
			for f in fences:
				if f.body==null and f.pos.distance_to(Vector2(e.x,e.y))<1.0:
					f.body=sb
					break
	for prop in data["props"]:
		var f: Array=prop.frames[int(prop.get("frame",0))]
		var node=_make_sprite(actors,{"file":f[0],"x":prop.x,"y":prop.y,"left":prop.x-f[1]/2.0,"top":prop.y-f[2]+2})
		props[prop.kind]={"node":node,"prop":prop}
		_box(Vector2(prop.x,prop.y-3),Vector2(f[1]-2,6))
	# PF-30: máscaras profundas recortadas offline apenas nos vaus do atlas.
	var ford_data: Dictionary={}
	var start_reg: int=int(data.get("regional_water_start",-1))
	if start_reg>=0 and FileAccess.file_exists("res://design/vau_m18.json"):
		var fd=JSON.parse_string(FileAccess.get_file_as_string("res://design/vau_m18.json"))
		if fd is Dictionary and fd.get("atlas","") == Atlas.meta().get("hash_camadas","?") and fd.get("deep",[]).size()==data.river_polys.size()-start_reg:
			ford_data=fd
			for poly in fd.get("shallow",[]):
				var pts: PackedVector2Array=PackedVector2Array()
				for p in poly:
					pts.append(_v(p))
				shallow_fords.append(pts)
	for wi in range(data.river_polys.size()):
		var poly: Array=data.river_polys[wi]
		var points: PackedVector2Array=PackedVector2Array()
		for p in poly:
			points.append(_v(p))
		water_polys.append(points)
		var collision_polys: Array=[poly]
		if not ford_data.is_empty() and wi>=start_reg:
			var replacement=ford_data.deep[wi-start_reg]
			if replacement is Array:
				collision_polys=replacement
		for cp in collision_polys:
			var deep_pts: PackedVector2Array=PackedVector2Array()
			for pp in cp:
				deep_pts.append(_v(pp))
			if deep_pts.size()<3:
				continue
			var body=StaticBody2D.new()
			body.collision_layer=2
			var shape=CollisionPolygon2D.new()
			shape.polygon=deep_pts
			body.add_child(shape)
			add_child(body)
	await _boot_step("agua_polis")
	var size: Vector2 = _v(data["size"])
	_box(Vector2(size.x/2,2),Vector2(size.x,4))
	_box(Vector2(size.x/2,size.y-2),Vector2(size.x,4))
	_box(Vector2(2,size.y/2),Vector2(4,size.y))
	_box(Vector2(size.x-2,size.y/2),Vector2(4,size.y))
	hero = CharacterBody2D.new()
	hero.name = "Player"
	hero.set_script(PlayerScript)
	var art=_hero_art()
	hero.set("atlas",art[0])
	hero.set("images",art[1])
	hero.position = Vector2(data.player.x,data.player.y)
	actors.add_child(hero)
	shade = CanvasModulate.new()
	add_child(shade)
	var cam = Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(size.x)
	cam.limit_bottom = int(size.y)
	cam.zoom = Vector2(1.35,1.35)
	cam.zoom = Vector2.ONE*preload("res://scripts/title_menu.gd").snap_zoom(clampf(preload("res://scripts/title_menu.gd").load_zoom(),0.8,3.0))     # saved preference (settings > Aproximação), em razao inteira de pixels
	for ua in OS.get_cmdline_user_args():
		if ua.begins_with("--zoom="):
			# test/capture override: integer device-pixel ratios keep pixel art crisp (viewport 640x360 -> S23 scale 3.0; zoom 4/3, 5/3, 2 give 4x, 5x, 6x)
			cam.zoom = Vector2.ONE*clampf(float(ua.get_slice("=",1)),0.8,3.0)
	hero.add_child(cam)
	cam.make_current()
	var source=FileAccess.open("res://data/aquatic_fixture.json",FileAccess.READ)
	if source==null:
		push_error("Fixture aquática ausente")
		get_tree().quit(20)
		return
	fixture=JSON.parse_string(source.get_as_text())
	await _boot_step("heroi_camera")
	decor=Decor.new()
	decor.setup(self)
	await _boot_step("decor_setup")
	_setup_wind.call_deferred()
	_build_ui()
	await _boot_step("ui")
	_start_world()
	await _boot_step("start_world")
	ambiente=preload("res://scripts/ambiente_vivo.gd").new()
	add_child(ambiente)
	agua_viva=AguaViva.new()
	agua_viva.name="AguaViva"
	add_child(agua_viva)
	await _boot_step("agua_viva_nodes")
	agua_viva.setup(self)
	await _boot_step("agua_viva_setup")
	ambiente.setup(self)
	await _boot_step("ambiente_setup")
	if not smoke and not _capture_mode():
		_setup_audio()
		_open_title.call_deferred()
		if "--fluxo" in OS.get_cmdline_user_args():
			_fluxo_test.call_deferred()
	await _boot_step("audio_titulo")
	apply_appearance()
	_update_room()
	booting=false
	_boot_mark("pronto")
	if smoke:
		_smoke.call_deferred()
	else:
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--capture-dir="):
				_capture.call_deferred(arg.trim_prefix("--capture-dir="))
			elif arg=="--video":
				_video.call_deferred()
			elif arg=="--video-cutscene":
				_video_cutscene.call_deferred()
			elif arg=="--video-m08":
				_video_m08.call_deferred()
			elif arg=="--video-m12":
				_video_m12.call_deferred()
			elif arg=="--video-m13":
				_video_m13.call_deferred()
			elif arg=="--video-m14":
				_video_m14.call_deferred()
			elif arg=="--video-m15":
				_video_m15.call_deferred()
			elif arg=="--video-m16":
				_video_m16.call_deferred()
			elif arg=="--video-m17":
				_video_m17.call_deferred()
			elif arg=="--video-m18":
				_video_m18.call_deferred()

## Hero atlas/images: PixelLab candidate (walk/run/idle) merged over the old atlas, which stays as fallback
## for the actions not yet replaced (tools, swim). --art=approved or toggle_art() selects the old art only.
func hero_body_key() -> String:
	if hero_body_override!="":
		return hero_body_override
	var prof: Dictionary=Appearance.default_profile()
	if sim!=null:
		prof=Appearance.ensure(sim.state)
	return body_key_for(prof)

## Body pack key of a profile: its own body (M18: masc_robusto...) when art exists, else the sex-based base body.
func body_key_for(prof: Dictionary) -> String:
	var bid: String=str(prof.get("body_id",""))
	var ha: Dictionary=_hero_anim()
	if bid!="" and not ha.is_empty() and ha.bodies.has(bid):
		return bid
	return "fem" if str(prof.get("presentation_id","masc"))=="fem" else "masc"

## Sex/presentation family of a body pack key ("masc_robusto" -> "masc").
func body_sex(key: String) -> String:
	var ha: Dictionary=_hero_anim()
	if not ha.is_empty() and ha.bodies.has(key):
		return str(ha.bodies[key].get("sex",key))
	return key

var hero_anim_data: Dictionary={}

func _hero_anim() -> Dictionary:
	if hero_anim_data.is_empty() and FileAccess.file_exists("res://data/hero_anim.json"):
		var ha=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_anim.json"))
		if ha is Dictionary:
			hero_anim_data=ha
	return hero_anim_data

func hero_mode() -> String:
	var ex: String=RigDb.explicit_set()
	if ex=="approved":
		return "approved"
	if ex=="pixellab" or RigDb.promoted_set("hero")=="pixellab":
		return "v2"
	if ex=="bases" or RigDb.promoted_set("hero")=="bases":
		return "bases" if not _hero_anim().is_empty() else "approved"
	return "approved"

## Hero atlas/images. Approved bases (M06 round 4): masculine/feminine PixelLab bodies from the appearance profile;
## actions without art stay missing on purpose (the player shows feedback instead of mixing the old style in).
## The old atlas is the fallback (--art=approved or toggle_art()).
func _hero_art() -> Array:
	var hero_atlas: Dictionary=data["hero_atlas"]
	var hero_images: Dictionary=data["hero_images"]
	var mode: String=hero_mode()
	if mode=="bases":
		var body: Dictionary=_hero_anim().bodies[hero_body_key()]
		return [body.atlas.duplicate(true),body.images.duplicate(true)]
	if mode=="v2" and FileAccess.file_exists("res://data/hero_pixellab.json"):
		var hp=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_pixellab.json"))
		if hp is Dictionary:
			hero_atlas=hero_atlas.duplicate(true)
			hero_images=hero_images.duplicate(true)
			for action in hp.atlas:
				hero_atlas[action]=hp.atlas[action]
			hero_images.merge(hp.images,true)
	return [hero_atlas,hero_images]

var hero_pl: Dictionary={}

func _hero_pl() -> Dictionary:
	if hero_pl.is_empty() and FileAccess.file_exists("res://data/hero_pixellab.json"):
		var hp=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_pixellab.json"))
		if hp is Dictionary:
			hero_pl=hp
	return hero_pl

var fabric_imgs: Dictionary={}
var hero_layers_data: Dictionary={}
var hat_tex_cache: Dictionary={}

func _fabrics() -> Dictionary:
	if fabric_imgs.is_empty():
		for f in Appearance.catalog().get("tecidos",[]):
			var t=load("res://data/"+f.arquivo)
			if t is Texture2D:
				fabric_imgs[f.id]=t.get_image()
	return fabric_imgs

func _layers() -> Dictionary:
	if hero_layers_data.is_empty() and FileAccess.file_exists("res://data/hero_layers.json"):
		var hl=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_layers.json"))
		if hl is Dictionary:
			hero_layers_data=hl
	return hero_layers_data

## Recolored hero frames for a profile ({} when the art needs no recoloring or the old art is active).
func tint_frames_for(profile: Dictionary,only: Array=[],preview: bool=false) -> Dictionary:
	var out: Dictionary={}
	var mode: String=hero_mode()
	var pack: Dictionary={}
	if mode=="bases":
		pack=_hero_anim().bodies[hero_body_key()]
	elif mode=="v2":
		pack=_hero_pl()
	if pack.is_empty():
		return out
	var table: Dictionary=Appearance.recolor_table(profile)
	var hair: Dictionary=hair_pack_for(profile) if mode=="bases" else {}
	var identity: bool=Appearance.is_identity(table,pack.materials)
	if identity and hair.is_empty():
		return out
	var fabs: Dictionary=_fabrics()
	var meta: Dictionary=_frame_meta(pack) if not hair.is_empty() else {}
	for fid in pack.images:
		if not only.is_empty() and not only.has(fid):
			continue
		var t=load("res://data/"+pack.images[fid])
		var m=load("res://data/"+pack.masks[fid])
		if t is Texture2D and m is Texture2D:
			var img: Image=t.get_image() if identity else Appearance.recolor_image(t.get_image(),m.get_image(),pack.materials,table,fabs)
			if not hair.is_empty() and hair.pos.has(fid) and meta.has(fid):
				clear_head(img,m.get_image(),meta[fid],hair)
			out[fid]=ImageTexture.create_from_image(img)
	return out

var _meta_cache: Dictionary={}

func _frame_meta(pack: Dictionary,key: String="") -> Dictionary:
	if key=="":
		key=hero_body_key()
	if _meta_cache.has(key):
		return _meta_cache[key]
	var out: Dictionary={}
	for act in pack.atlas:
		for d in pack.atlas[act]:
			for f in pack.atlas[act][d]:
				out[f.id]={"id":str(f.id),"view":str({"down":"south","up":"north","left":"west","right":"east"}.get(d,"south")),"ax":float(f.ax),"ay":float(f.ay),"w":int(f.w),"mirror":bool(f.mirror)}
	_meta_cache[key]=out
	return out

## Head replacement: the hairstyle layer is the whole head, so the body's own head pixels (outline/skin/hair masks) under the layer
## rectangle are cleared in the recolored frame. Pixels of other materials (clothes, hands wearing none of those ids) are kept.
static func clear_head(img: Image,mask: Image,fm: Dictionary,hair: Dictionary) -> void:
	var tex: Texture2D=hair.tex.get(fm.view)
	if tex==null:
		return
	var lw: int=tex.get_width()
	var lh: int=tex.get_height()
	var pos: Vector2=hair.pos[fm.id]
	var x0: int
	if fm.mirror:
		x0=int(round(float(fm.w)-float(fm.ax)-pos.x))-lw
	else:
		x0=int(round(float(fm.ax)+pos.x))
	var y0: int=int(round(float(fm.ay)+pos.y))
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var id: int=int(round(mask.get_pixel(x,y).r*255.0/40.0))
			var inside: bool=x>=x0 and x<x0+lw and y>=y0 and y<y0+lh
			# inside the layer rectangle: outline, skin and hair go; outside it: only stray hair pixels (the style replaces the hair wholesale)
			if (inside and id<=2) or id==2:
				var c: Color=img.get_pixel(x,y)
				c.a=0.0
				img.set_pixel(x,y,c)

## Equipped hairstyle pack (recolored skin tone), or {} for the base art's own hair.
func hair_pack_for(profile: Dictionary) -> Dictionary:
	if hero_mode()!="bases":
		return {}
	var def: Dictionary=Appearance.hair_layer_def(profile)
	if def.is_empty() or body_sex(hero_body_key())!=str(profile.get("presentation_id","masc")):
		return {}
	var hl: Dictionary=_layers()
	var layer: String=str(def.camada)
	if hl.is_empty() or not hl.has("hair") or not hl.hair.has(layer):
		return {}
	var key: String=hero_body_key()
	var cache_key: String="%s/%s/%s" % [layer,key,str(profile.skin_palette_id)]
	if hat_tex_cache.has(cache_key):
		return hat_tex_cache[cache_key]
	var h: Dictionary=hl.hair[layer]
	if not h.pos.has(key):
		return {}
	var body: Dictionary=_hero_anim().bodies[key]
	var table: Dictionary=Appearance.recolor_table(profile)
	var tex: Dictionary={}
	for v in h.sprites:
		var s: Dictionary=h.sprites[v]
		var t=load("res://data/"+s.file)
		var m=load("res://data/"+s.mask)
		if t is Texture2D and m is Texture2D:
			tex[v]=ImageTexture.create_from_image(Appearance.recolor_image(t.get_image(),m.get_image(),body.materials,table,_fabrics()))
	var pos: Dictionary={}
	for fid in h.pos[key]:
		pos[fid]=Vector2(h.pos[key][fid][0],h.pos[key][fid][1])
	var pack={"tex":tex,"pos":pos}
	hat_tex_cache[cache_key]=pack
	return pack

## Equipped-hat pack for the current body: {tex:{view:Texture2D}, pos:{frame_id:Vector2}} or {} (no hat / old art).
func hat_pack_for(profile: Dictionary) -> Dictionary:
	if hero_mode()!="bases":
		return {}
	var hid: String=str(profile.get("hat_id","nenhum"))
	var def: Dictionary={}
	for h in Appearance.catalog().get("chapeus",[]):
		if h.id==hid:
			def=h
	if def.is_empty() or not def.has("camada") or def.get("status","")!="gerado":
		return {}
	var layer: String=str(def.camada)
	var hl: Dictionary=_layers()
	if hl.is_empty() or not hl.hats.has(layer):
		return {}
	var key: String=hero_body_key()
	var cache_key: String=layer+"/"+key
	if hat_tex_cache.has(cache_key):
		return hat_tex_cache[cache_key]
	var h: Dictionary=hl.hats[layer]
	var spr: Dictionary=h.sprites
	if h.has("sprites_corpo") and h.sprites_corpo.has(key):
		spr=h.sprites_corpo[key]                      # corpos novos: chapeu reescalado e ancorado a propria cabeca
	var tex: Dictionary={}
	for v in spr:
		var t=load("res://data/"+spr[v].file)
		if t is Texture2D:
			tex[v]=t
	var pos: Dictionary={}
	for fid in h.pos[key]:
		pos[fid]=Vector2(h.pos[key][fid][0],h.pos[key][fid][1])
	var pack={"tex":tex,"pos":pos}
	hat_tex_cache[cache_key]=pack
	return pack

## Four preview textures (south, east, north, west idle frames) with recolor and hat, for the editor.
func preview_textures(profile: Dictionary) -> Array:
	var out: Array=[]
	var key: String=body_key_for(profile)
	var ha: Dictionary=_hero_anim()
	if ha.is_empty():
		return out
	var body: Dictionary=ha.bodies[key]
	var table: Dictionary=Appearance.recolor_table(profile)
	var fabs: Dictionary=_fabrics()
	var hat: Dictionary=hat_pack_for_body(profile,key)
	var hair: Dictionary=hair_pack_for_body(profile,key)
	var meta: Dictionary=_frame_meta(body,key) if not hair.is_empty() else {}
	for d in ["down","right","up","left"]:
		var f: Dictionary=body.atlas.idle[d][0]
		var t=load("res://data/"+body.images[f.id])
		var m=load("res://data/"+body.masks[f.id])
		var img: Image=Appearance.recolor_image(t.get_image(),m.get_image(),body.materials,table,fabs) if (t is Texture2D and m is Texture2D) else t.get_image()
		var vk: String={"down":"south","right":"east","up":"north","left":"west"}[d]
		if not hair.is_empty() and hair.pos.has(f.id) and meta.has(f.id) and t is Texture2D and m is Texture2D:
			if Appearance.is_identity(table,body.materials):
				img=t.get_image()
			clear_head(img,m.get_image(),meta[f.id],hair)
		var canvas: Image=Image.create(img.get_width()+24,img.get_height()+24,false,Image.FORMAT_RGBA8)
		canvas.blit_rect(img,Rect2i(0,0,img.get_width(),img.get_height()),Vector2i(12,12))
		if not hair.is_empty() and hair.tex.has(vk) and hair.pos.has(f.id):
			var li: Image=hair.tex[vk].get_image()
			var lp: Vector2=hair.pos[f.id]
			canvas.blend_rect(li,Rect2i(0,0,li.get_width(),li.get_height()),Vector2i(12+int(round(float(f.ax)+lp.x)),12+int(round(float(f.ay)+lp.y))))
		if not hat.is_empty() and hat.tex.has(vk) and hat.pos.has(f.id):
			var hi: Image=hat.tex[vk].get_image()
			var hp: Vector2=hat.pos[f.id]
			var px: int=12+int(round(float(f.ax)+hp.x))
			var py: int=12+int(round(float(f.ay)+hp.y))
			canvas.blend_rect(hi,Rect2i(0,0,hi.get_width(),hi.get_height()),Vector2i(px,py))
		out.append(ImageTexture.create_from_image(canvas))
	return out

func hair_pack_for_body(profile: Dictionary,key: String) -> Dictionary:
	var saved: String=hero_body_override
	hero_body_override=key
	var r: Dictionary=hair_pack_for(profile)
	hero_body_override=saved
	return r

func hat_pack_for_body(profile: Dictionary,key: String) -> Dictionary:
	var saved: String=hero_body_override
	hero_body_override=key
	var r: Dictionary=hat_pack_for(profile)
	hero_body_override=saved
	return r

var hero_body_override: String=""

## Recolored frames of a given body for a profile (used by residents: they reuse the protagonist bodies with their own look).
func tint_frames_for_body(profile: Dictionary,key: String) -> Dictionary:
	var saved: String=hero_body_override
	hero_body_override=key
	var prof: Dictionary=profile.duplicate(true)
	prof["presentation_id"]=key
	var r: Dictionary=tint_frames_for(prof)
	hero_body_override=saved
	return r

func _texture_res(path: String) -> Texture2D:
	var t=load(path)
	return t if t is Texture2D else null

func apply_appearance() -> void:
	var prof: Dictionary=Appearance.ensure(sim.state)
	var art=_hero_art()
	hero.tint_frames={}
	hero.call("reload_art",art[0],art[1])
	hero.call("set_tint",tint_frames_for(prof))
	hero.call("set_hair",hair_pack_for(prof))
	hero.call("set_hat",hat_pack_for(prof))

## Reversible A/B of the art (candidates x old art) without restarting: hero + animals are rebuilt.
func toggle_art() -> String:
	RigDb.override_set="" if RigDb.override_set=="approved" else "approved"
	var art=_hero_art()
	apply_appearance()
	_rebuild_fauna()
	var label: String="arte antiga" if RigDb.override_set=="approved" else "candidatas PixelLab"
	_say("Arte ativa: "+label+".")
	return label

func _unhandled_key_input(event: InputEvent) -> void:
	if booting:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F8:
		toggle_art()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F9:
		toggle_inspector()

func garden_cells() -> Array:
	var out: Array=[]
	for k in data.garden:
		out.append(int(k))
	out.sort()
	return out

func _start_world() -> void:
	sim=WorldSim.new()
	sim.observed=true
	var loaded=false
	if not smoke and not _capture_mode() and FileAccess.file_exists(SAVE_PATH):
		var r=Save.read(SAVE_PATH)
		if r.has("state"):
			sim.setup(r.state)
			loaded=true
			_say("Partida carregada (%s)." % r.source.get_file())
		else:
			_say(r.error)
	if not loaded:
		sim.setup(WorldSim.create(data.animals,fixture.initial,garden_cells(),_world_opts()))
	sim.poultry_route_provider=Callable(self,"_poultry_lod_route")
	_sync_regional_layout()
	_rebuild_fauna()
	_refresh_world_visuals(true)
	if camps==null and sim.is_campaign():
		_enter_campaign()

func _wants_campaign() -> bool:
	for arg in OS.get_cmdline_user_args():
		if arg=="--campaign":
			return true
		if arg=="--qa":
			return false
	return not smoke and not _capture_mode()

func _world_opts() -> Dictionary:
	var o={"trees":WorldSim.tree_positions(data.sprites),"regional_atlas":float(data.size[0])>1536.0}
	if _wants_campaign():
		o.profile="campaign"
		var poly: PackedVector2Array=rooms.galinheiro.polygon
		var c=Vector2.ZERO
		for p in poly:
			c+=p
		c/=poly.size()
		o.coop={"x":c.x,"y":c.y}
		var d=decor._spot(Vector2(735,438),6.0) if decor!=null else Vector2(735,438)
		if d==Vector2.INF:
			d=Vector2(735,438)
		o.delivery={"x":d.x,"y":d.y}
	return o

func _enter_campaign() -> void:
	camps=CampScene.new()
	camps.fences=fences
	camps.setup(self)
	menu=CampMenu.new()
	ui_layer.add_child(menu)
	menu.setup(self,camps)
	menu.visibility_changed.connect(_sync_world_modal)
	menu_button.visible=true
	money_label.visible=true
	for hb in hud_bar.get_children():
		if hb is Button and hb.text in ["Salvar","Carregar"]:
			hb.visible=false                # M18 lote 3: Salvar/Carregar passaram para a aba Você do menu (barra superior limpa: 1× e Menu)
	_setup_residents.call_deferred()
	# character creation before a NEW game (never in tests/captures; loaded saves are already confirmed); with a title screen it starts when the title closes
	if not title_pending:
		after_title()

func after_title() -> void:
	if smoke or _capture_mode() or menu==null:
		return
	if not Appearance.ensure(sim.state).confirmed:
		menu.draft={}
		menu.toggle(true)
		menu._tab("look")
		_say("Crie seu personagem: escolha corpo, conjunto, chapéu e cores. O fazendeiro tradicional é o padrão.")
	else:
		check_auto_cutscene.call_deferred()

## New game from the title screen: the previous save is copied to .bak first (never lost), then the world is rebuilt from scratch.
func new_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.copy_absolute(SAVE_PATH,SAVE_PATH+".bak")
	sim.setup(WorldSim.create(data.animals,fixture.initial,garden_cells(),_world_opts()))
	_sync_regional_layout()
	sim.observed=true
	sim.state.erase("cutscenes")
	sim.state.erase("moradores")
	hero.position=Vector2(data.player.x,data.player.y)
	_rebuild_fauna()
	_refresh_world_visuals(true)
	autosave_day=sim.day()
	if camps!=null:
		camps.refresh()
	apply_appearance()
	_restore_resident_runtime()

var title_node: Node=null

func _open_title() -> void:
	var ts: Node=TitleMenu.new()
	add_child(ts)
	title_node=ts
	ts.call("setup",self,FileAccess.file_exists(SAVE_PATH))

## M18: construções e copas esmaecem quando o herói está atrás delas (sim/oclusao_fade.gd); candidatos reunidos uma vez, avaliados só perto do herói.
var oclusao_cands: Array=[]
var oclusao_n: int=-1
func _update_oclusao(delta: float) -> void:
	if hero==null:
		return
	var tot: int=trees.size()
	for id in rooms:
		tot+=rooms[id].closed.size()
	# Uma reforma pode trocar as fatias sem alterar a quantidade de nós.
	# A invalidação explícita em CampaignScene evita cache com sprites removidos.
	if tot!=oclusao_n:
		oclusao_n=tot
		oclusao_cands.clear()
		for id in rooms:
			oclusao_cands.append_array(rooms[id].closed)
		for t in trees:
			oclusao_cands.append(t.node)
	OclusaoFade.atualizar(hero.position,oclusao_cands,delta)

func _capture_mode() -> bool:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--capture-dir=") or arg=="--video" or arg=="--video-cutscene" or arg=="--video-m08" or arg=="--video-m12" or arg=="--video-m13" or arg=="--video-m14" or arg=="--video-m15" or arg=="--video-m16" or arg=="--video-m17":
			return true
	return false

func _rebuild_fauna() -> void:
	for n in fauna:
		if is_instance_valid(n):
			n.queue_free()
	fauna.clear()
	nodes_by_eco.clear()
	for a in sim.state.fauna.animals:
		if a.alive:
			_spawn_animal(a)
	for animal in fauna:
		animal.set("peers",fauna)

## Lacres da camada 4 impedem fauna de entrar nas casas. Aves próprias recebem
## uma exceção apenas para o galinheiro reparado; sua porta física continua na camada 1.
const CAMADA_LACRE_ANIMAL=4
var lacres_animais: Array=[]
func _selar_portas_animais() -> void:
	for rid in interior:
		var lay: Dictionary=interior[rid]
		var da: Vector2=Vector2(lay.door.a[0],lay.door.a[1])
		var db: Vector2=Vector2(lay.door.b[0],lay.door.b[1])
		var body: StaticBody2D=StaticBody2D.new()
		body.name="lacre_animal_%s" % rid
		body.collision_layer=CAMADA_LACRE_ANIMAL
		body.collision_mask=0
		body.position=(da+db)*0.5
		body.rotation=(db-da).angle()
		var shape: CollisionShape2D=CollisionShape2D.new()
		var rect: RectangleShape2D=RectangleShape2D.new()
		rect.size=Vector2(da.distance_to(db)+4.0,8.0)
		shape.shape=rect
		body.add_child(shape)
		add_child(body)
		lacres_animais.append(body)

## Projeção de segurança para animais sem autorização de acesso ao prédio.
func fora_do_predio(p: Vector2) -> Vector2:
	var rid: String=room_at(p)
	if rid=="" or not interior.has(rid):
		return p
	var lay: Dictionary=interior[rid]
	var da: Vector2=Vector2(lay.door.a[0],lay.door.a[1])
	var db: Vector2=Vector2(lay.door.b[0],lay.door.b[1])
	var poly: PackedVector2Array=rooms[rid].polygon
	var c: Vector2=Vector2.ZERO
	for q in poly:
		c+=q
	c/=float(poly.size())
	var mid: Vector2=(da+db)*0.5
	var fora: Vector2=(mid-c).normalized()
	return mid+fora*14.0

func _spawn_animal(a: Dictionary) -> Node:
	var animal=CharacterBody2D.new()
	animal.name="%s_%d" % [a.kind,int(a.id)]
	animal.set_script(AnimalScript)
	animal.set("kind",a.kind)
	animal.set("skin",_skin_for(a))
	animal.set("animal_id",int(a.id))
	animal.set("eco_id",int(a.id))
	animal.set("clips",data["animal_clips"][a.kind])
	animal.set("player",hero)
	animal.set("world",self)
	animal.collision_mask=5            # Terreno + lacres; autorização do galinheiro é uma exceção por corpo.
	animal.position=_animal_safe_position(a,Vector2(a.x,a.y))
	a.x=animal.position.x
	a.y=animal.position.y
	actors.add_child(animal)
	animal.home=Vector2(a.home[0],a.home[1])
	fauna.append(animal)
	nodes_by_eco[int(a.id)]=animal
	_sync_animal(animal,a)
	return animal

func _sync_animal(node: Node,a: Dictionary) -> void:
	if int(a.id)<9000 and room_at(node.position)!="":
		node.position=_animal_safe_position(a,node.position)
		animal_moved(int(a.id),node.position)
	_configure_poultry(node,a)
	if a.kind in ["hen","rooster"] and bool(a.get("chick",false)):
		var ag: float=float(a.age)
		node.age_scale=1.0+0.5*ag/45.0 if ag<45.0 else 0.55+0.45*(ag-45.0)/95.0     # chick art 1.0-1.5x, then the young hen/rooster 0.55-1.0x (matches the simulated body)
	if a.kind in ["hen","rooster"] and bool(a.get("chick",false)) and int(a.age)<45 and int(a.get("motherId",-1))>=0:
		# M14: pintinhos acompanham a mãe (o ponto de pouso do passeio é a posição dela), sem se afastar do cuidado dela
		var hen=nodes_by_eco.get(int(a.motherId))
		if hen!=null and is_instance_valid(hen):
			node.home=hen.position
	if a.kind=="rabbit":
		var age: int=int(a.age)
		node.age_scale=0.6 if age<30 else 0.8 if age<70 else 1.0
		if age<18:
			var mother=nodes_by_eco.get(int(a.motherId))
			if mother!=null and is_instance_valid(mother):
				node.home=mother.home
	if a.kind=="fox":
		var away: bool=a.away
		if away and node.visible and node.position.x<1490:
			pass
		elif away:
			node.visible=false
		elif not node.visible:
			node.visible=true
			node.position=Vector2(1500,clampf(node.position.y,120,700))
			node.home=Vector2(1180,node.position.y)
	if a.get("seekMate")!=null:
		node.home=Vector2(a.seekMate[0],a.seekMate[1])

## Art key for an eco individual: chicks wear the chick art for 45 days, then the hen/rooster art grows up to the adult size at 140 days.
func _skin_for(a: Dictionary) -> String:
	if a.kind in ["hen","rooster"] and bool(a.get("chick",false)) and int(a.age)<45:
		return "chick"
	return ""

func _sync_fauna() -> void:
	# Sleeping/large time steps advance along a validated route in the model.
	# Apply only those completed LOD positions; observed bodies remain authoritative.
	var lod_positions: Dictionary=sim.take_poultry_positions()
	for id in lod_positions:
		var body=nodes_by_eco.get(int(id))
		if body!=null and is_instance_valid(body):
			body.position=lod_positions[id]
			body.velocity=Vector2.ZERO
			body.speed=0.0
			body.care_route=PackedVector2Array()
			body.care_goal=Vector2.INF
			body.care_retry=0.0
	var alive_ids={}
	for a in sim.state.fauna.animals:
		if not a.alive:
			continue
		alive_ids[int(a.id)]=true
		var node=nodes_by_eco.get(int(a.id))
		if node==null or not is_instance_valid(node):
			node=_spawn_animal(a)
			for n in fauna:
				n.set("peers",fauna)
		elif str(node.get("skin"))!=_skin_for(a):
			nodes_by_eco.erase(int(a.id))             # the chick grew out of the chick art: rebuild the node with the hen art
			fauna.erase(node)
			node.queue_free()
			node=_spawn_animal(a)
			for n in fauna:
				n.set("peers",fauna)
		else:
			_sync_animal(node,a)
	for id in nodes_by_eco.keys():
		if int(id)>=9000 and int(id)<10000:
			continue                      # ids de QA (sonda de colisão da fauna): não existem na simulação e não devem ser podados
		if not alive_ids.has(id):
			var n=nodes_by_eco[id]
			nodes_by_eco.erase(id)
			fauna.erase(n)
			if is_instance_valid(n):
				n.queue_free()
	_update_trough_visual()

# ---- API used by animals (all consumption goes through the stocks) ----
func _poultry_access(a: Dictionary) -> bool:
	return sim!=null and sim.is_campaign() and PoultryCare.is_owned(a) and str(sim.camp().structures.galinheiro.state)=="reparado"

func _animal_safe_position(a: Dictionary,pos: Vector2) -> Vector2:
	if room_at(pos)=="galinheiro" and _poultry_access(a):
		return pos
	return fora_do_predio(pos)

func _configure_poultry(node: Node,a: Dictionary) -> void:
	var allowed: bool=_poultry_access(a)
	for seal in lacres_animais:
		if is_instance_valid(seal) and str(seal.name)=="lacre_animal_galinheiro":
			if allowed:
				node.add_collision_exception_with(seal)
			else:
				node.remove_collision_exception_with(seal)
	if allowed:
		node.home=PoultryCare.shelter_point(sim.camp())

func poultry_intent(id: int) -> Dictionary:
	var a=fauna_individual(id)
	if a==null or not _poultry_access(a):
		return {}
	var hour: float=game_hour()
	var night: bool=hour<6.0 or hour>=19.5
	if night and PoultryCare.sheltered(sim.state.farm,a) and Vector2(float(a.x),float(a.y)).distance_to(PoultryCare.shelter_point(sim.camp()))<=4.0:
		return {"rest":true}
	var hungry: bool=Fauna.poultry_needs_food(a)
	if not night and hungry and float(sim.camp().trough.C)>1e-7 and PoultryCare.can_feed(sim.state.farm,a):
		return {"eat":true}
	var goal: Vector2=PoultryCare.desired_target(sim.state.farm,a,hour,hungry)
	if goal==Vector2.INF:
		return {}
	return {"target":goal,"state":"home" if night else "forage"}

func poultry_route_revision() -> int:
	if sim==null or not sim.is_campaign():
		return 0
	return int(bool(sim.camp().doors.galinheiro))+2*int(str(sim.camp().structures.galinheiro.state)=="reparado")

func poultry_route_bounds(from: Vector2,goal: Vector2) -> Rect2:
	var bounds: Rect2=Rect2(from,Vector2.ZERO).expand(goal).grow(160.0)
	return bounds.intersection(Rect2(Vector2.ZERO,Vector2(data.size[0],data.size[1])))

func _poultry_lod_route(a: Dictionary,from: Vector2,goal: Vector2) -> PackedVector2Array:
	var body=nodes_by_eco.get(int(a.id))
	if body==null or not is_instance_valid(body):
		body=_spawn_animal(a)
	_configure_poultry(body,a)
	return AnimalRoute.plan(body,goal,poultry_route_bounds(from,goal),from)

## An owned cow close to `p` (her node), or null: enables milking and feeding actions only next to her.
func owned_cow_near(p: Vector2,radius: float):
	for a in fauna:
		if a.kind=="cow" and a.position.distance_to(p)<radius:
			var ind=fauna_individual(int(a.eco_id))
			if ind!=null and str(ind.get("owner",""))!="":
				return a
	return null

func fauna_individual(id: int):
	for a in sim.state.fauna.animals:
		if int(a.id)==id:
			return a
	return null

func time_scale() -> float:
	return SPEEDS[speed_index]

## One clock conversion for simulation and autonomous actors. Input, camera,
## dialogue and audio keep real seconds. Capture/smoke scripts drive the world
## clock explicitly and still need actor motion at the selected multiplier.
func world_minutes(real_seconds: float) -> float:
	return WorldTime.minutes(real_seconds,time_scale(),booting or title_open)

func game_hour() -> float:
	return sim.state.minute/60.0 if sim!=null else 12.0

func animal_moved(id: int,pos: Vector2) -> void:
	var a=fauna_individual(id)
	if a!=null:
		a.x=pos.x
		a.y=pos.y

func food_here(id: int) -> float:
	var a=fauna_individual(id)
	if a==null:
		return 0.0
	var available: float=Fauna.food_available(sim.state.farm,a.kind,a.x,a.y)
	if sim.is_campaign() and PoultryCare.can_feed(sim.state.farm,a):
		available+=float(sim.camp().trough.C)
	return available

func animal_feed(id: int,minutes: float) -> float:
	var a=fauna_individual(id)
	if a==null:
		return 0.0
	var consumed: float=Fauna.feed(sim.state.fauna,sim.state.farm,a,minutes)
	if consumed>0.0:
		_update_trough_visual()
	return consumed

func fox_attempt(id: int,prey: Node) -> bool:
	var fox=fauna_individual(id)
	var victim=fauna_individual(int(prey.eco_id))
	if fox==null or victim==null:
		return false
	var ok=Fauna.attempt_kill(sim.state.fauna,sim.state.farm,fox,victim,sim.day())
	if ok:
		_say("A raposa capturou um coelho.")
		_sync_fauna()
	return ok

## Perception of food: richest diet cell within `radius` px (cell centres), by what the
## species actually eats. Returns Vector2.INF when nothing is worth the walk.
func food_site_near(id: int,radius: float) -> Vector2:
	var a=fauna_individual(id)
	if a==null:
		return Vector2.INF
	var here=Vector2(a.x,a.y)
	var best=Vector2.INF
	var best_food: float=0.02
	var c0: int=Fauna.cell_at(here.x,here.y)
	for dy in range(-2,3):
		for dx in range(-2,3):
			var cx: int=c0%8+dx
			var cy: int=c0/8+dy
			if cx<0 or cy<0 or cx>=8 or cy>=7:
				continue
			var p=Vector2((cx+0.5)*192.0,(cy+0.5)*112.0)
			if p.distance_to(here)>radius:
				continue
			var f: float=Fauna.food_available(sim.state.farm,a.kind,p.x,p.y)
			if f>best_food:
				best_food=f
				best=p
	return best

func carcass_near(pos: Vector2,radius: float) -> Vector2:
	var best=Vector2.INF
	for d in sim.state.fauna.carcasses:
		var p=Vector2(d.x,d.y)
		if d.C>0.005 and p.distance_to(pos)<radius and (best==Vector2.INF or p.distance_to(pos)<best.distance_to(pos)):
			best=p
	return best

func fox_eat(id: int,minutes: float) -> float:
	var fox=fauna_individual(id)
	if fox==null:
		return 0.0
	for d in sim.state.fauna.carcasses:
		if Vector2(d.x,d.y).distance_to(Vector2(fox.x,fox.y))<12 and d.C>1e-6:
			return Fauna.eat_carcass(sim.state.fauna,sim.state.farm,fox,d,minutes)
	return 0.0

# ---- clock, presentation ----
func _process(delta: float) -> void:
	if booting:
		return
	if sim==null:
		return
	if camps!=null:
		camps.process_work(delta)
	_sync_world_modal()
	if not smoke and not _capture_mode() and not title_open:
		var events: Array=sim.advance(world_minutes(delta))
		if not events.is_empty() or int(sim.day())!=autosave_day:
			_on_new_day(events)
	sync_timer-=delta
	if sync_timer<=0:
		sync_timer=1.0
		_sync_fauna()
	_update_room()
	_update_oclusao(delta)
	_update_water(delta)
	_update_solo(delta)
	_update_light()
	_update_hud()
	if not smoke and not _capture_mode() and not title_open:
		_step_residents(delta)
		_visitors_tick(delta)
		_discover_landmarks(delta)
		auto_cut_t-=delta
		if auto_cut_t<=0.0:
			auto_cut_t=4.0
			check_auto_cutscene()
	_update_inspector()
	_update_audio_ctx(delta)
	wind_t-=delta
	if wind_t<=0.0:
		wind_t=0.5
		_update_wind()
	if message_time>0:
		message_time-=delta
		if message_time<=0:
			message.text=""

func _discover_landmarks(delta: float) -> void:
	discovery_t-=delta
	if discovery_t>0.0:
		return
	discovery_t=0.4
	if hero==null or camps==null or _world_input_blocked():
		return
	var events: Array=RuralProgress.discover(sim.state,hero.position,active_room=="")
	if events.is_empty():
		return
	for e in events:
		sim.state.journal.append("D%d %s" % [sim.day(),e])
	_say(" | ".join(events))

func _on_new_day(events: Array) -> void:
	_refresh_world_visuals(false)
	_sync_fauna()
	for e in events:
		_say(e)
	if autosave_day!=-1 and not smoke:
		var err=Save.write(SAVE_PATH,sim.state)
		if err!="":
			_say(err)
	autosave_day=sim.day()

func _refresh_world_visuals(force: bool) -> void:
	var cal=sim.calendar()
	if force or cal.season!=season_shown:
		season_shown=cal.season
		var tex=_texture(("ground1_s%d.png" if ResourceLoader.exists("res://data/ground1_s0.png") else "ground_s%d.png") % season_shown)
		if tex!=null:
			ground_sprite.texture=tex
		for rid in ground_extra:
			var tex2=_texture("ground%d_s%d.png" % [rid,season_shown])
			if tex2!=null:
				(ground_extra[rid] as Sprite2D).texture=tex2
		if decor!=null:
			decor.set_season(season_shown)
		_load_tree_art()
		for t in trees:
			var key="copa%d_%d" % [season_shown,int(t.e.tree)]
			var r: Array=data.canopies[key]
			var sp: Sprite2D=t.node.get_child(0)
			var tk: String="%d_%d" % [int(t.e.tree),season_shown]
			if tree_art.has(tk):
				var tx: Texture2D=tree_art[tk]       # PixelLab tree art (M08 lote 2): bottom-centre anchored like the original crown
				sp.texture=tx
				sp.position=Vector2(roundf(-tx.get_width()/2.0),-tx.get_height()+3)
				continue
			var atlas: AtlasTexture=sp.texture
			atlas.region=Rect2(r[0],r[1],r[2],r[3])
			sp.position=Vector2(roundf(-r[2]/2.0),-r[3]+3)
	var farm: Dictionary=sim.state.farm
	_update_trough_visual()
	var tank: float=farm.world.steward.tankMm if farm.world.get("steward") is Dictionary else 0.0
	_set_prop("bebedouro",0 if tank<0.3 else 1 if tank<2.0 else 2)
	beds.queue_redraw()

var tree_art: Dictionary={}
var tree_art_loaded: bool=false

func _load_tree_art() -> void:
	if tree_art_loaded:
		return
	tree_art_loaded=true
	if not FileAccess.file_exists("res://data/tree_art.json"):
		return
	var j=JSON.parse_string(FileAccess.get_file_as_string("res://data/tree_art.json"))
	if j is Dictionary:
		for k in j:
			var tx=load("res://data/"+str(j[k].file))
			if tx is Texture2D:
				tree_art[k]=tx

func _update_trough_visual() -> void:
	if sim==null or not props.has("comedouro"):
		return
	var feed: float=float(sim.camp().trough.C) if sim.is_campaign() else float(sim.state.farm.garden.stock.cropC)
	var frame: int=0 if feed<=1e-6 else 1 if feed<1.0 else 2
	if int(props.comedouro.get("shown_frame",-1))!=frame:
		_set_prop("comedouro",frame)
		props.comedouro.shown_frame=frame

func _set_prop(kind: String,frame: int) -> void:
	if not props.has(kind):
		return
	var f: Array=props[kind].prop.frames[frame]
	var sp: Sprite2D=props[kind].node.get_child(0)
	sp.texture=_texture(f[0])
	if sp.texture!=null:
		sp.position=Vector2(roundf(-sp.texture.get_width()/2.0),float(-sp.texture.get_height()+2))   # frames of different size (PixelLab trough) stay anchored at the base

func _update_light() -> void:
	var cal=sim.calendar()
	var sun: float=cal.sun
	var c: Color=Estacoes.light(int(cal.season),sun)   # M14: iluminação sazonal vinda dos tokens
	var raining: bool=_precip_now(cal)
	if raining:
		c=c*Color(0.82,0.84,0.9)
	if active_room!="" and sun<0.25:
		c=c.lerp(Color(0.92,0.80,0.62),0.75)
	shade.color=c
	if decor!=null:
		decor.update(sun,cal.hour+cal.min/60.0,sim.state.farm.world.steward.tankMm if sim.state.farm.world.get("steward") is Dictionary else 0.0)
	rain.emitting=raining and active_room==""
	if raining:
		var snow: bool=cal.weather.tempC<=0.5
		rain.direction=Vento.fall_dir(ambiente.wind,snow) if ambiente!=null else (Vector2(0.15,1) if not snow else Vector2(0.3,1))
		rain.initial_velocity_min=420.0 if not snow else 40.0
		rain.initial_velocity_max=520.0 if not snow else 70.0
		rain.color=Color(0.75,0.82,0.95,0.55) if not snow else Color(1,1,1,0.9)
		rain.scale_amount_min=1.0 if not snow else 1.5
		rain.scale_amount_max=1.0 if not snow else 2.5

## Rain falls on a deterministic subset of hours of wet days.
## PF-28: migração aditiva e reset da apresentação ao trocar de partida.
func _sync_regional_layout() -> void:
	sim.state["regional_atlas"]=float(data.size[0])>1536.0 and Atlas.available()
	visit_day=-1
	visit_plan.clear()
	for n in visit_nodes:
		if is_instance_valid(n):
			n.queue_free()
	visit_nodes.clear()

func fauna_ctx(cal: Dictionary) -> Dictionary:
	var ctx: Dictionary=sim.regional_context()
	ctx["hour"]=float(cal.minute)/60.0
	return ctx

func _region_habitats() -> Dictionary:
	var ctx: Dictionary=sim.regional_context()
	return FaunaRegional.valley_context(ctx,FaunaRegional.territory_contexts(ctx,bool(sim.state.get("regional_atlas",false)))).habitats

## O calendário pertence ao vale. A cena só materializa visitas agendadas.
func _visitors_tick(delta: float) -> void:
	if sim==null or camps==null:
		return
	var day: int=int(sim.day())
	var ctx: Dictionary=sim.regional_context()
	if day!=visit_day:
		visit_day=day
		sim.sync_regional_fauna()
		var regional: Dictionary=sim.state.fauna_regional
		if int(regional.get("visit_plan_day",-1))!=day:
			regional["visit_plan_day"]=day
			regional["visit_plan"]=FaunaRegional.territorial_visits(sim.state,ctx,day,bool(sim.state.get("regional_atlas",false)))
		visit_plan=regional.get("visit_plan",[])
		regional["visit_today"]=visit_plan.map(func(v): return {"sp":v.sp,"hora":v.hora,"region":v.region})
	var hour: float=float(ctx.hour)
	for v in visit_plan:
		if not bool(v.get("done",false)) and hour>=float(v.hora):
			v["done"]=true
			if hour<float(v.hora)+float(v.dur_h) and Visitante.has_art(str(v.sp)):
				_spawn_visitor(v)
	visit_nodes=visit_nodes.filter(func(n): return is_instance_valid(n))
	visit_seen_t-=delta
	if visit_seen_t<=0.0 and hero!=null and active_room=="":
		visit_seen_t=0.6
		for n in visit_nodes:
			if not n.has_meta("seen_once") and n.position.distance_to(hero.position)<150.0:
				n.set_meta("seen_once",true)
				var first: bool=FaunaRegional.avistar(sim.state,n.sp,day)
				if first:
					var nome: String=str(FaunaRegional.fichas()[n.sp].nome)
					_say("Você avistou: %s. Anotado no diário naturalista." % nome)
					sim.state.journal.append("D%d Avistamento (primeiro): %s" % [day,nome])

## A posição de forrageio vem do habitat da região, não do herói.
func _spawn_visitor(v: Dictionary) -> void:
	var sp: String=str(v.sp)
	var rid: int=int(v.get("region",1))
	var org: Vector2=Atlas.region_origin(rid)
	var extent: Vector2=Vector2(Atlas.REGION_W,Atlas.REGION_H)
	var rect: Rect2=Rect2(org+Vector2(24,24),extent-Vector2(48,48))
	var fich: Dictionary=FaunaRegional.fichas().get(sp,{})
	var habs: Array=fich.get("habitats",[])
	var idx: int=int(v.idx)
	var expanded: bool=bool(sim.state.get("regional_atlas",false))
	for k in range(64):
		var cand: Vector2=rect.position+Vector2(FaunaRegional.noise(visit_day,sp,idx*131+k+3500)*rect.size.x,FaunaRegional.noise(visit_day,sp,idx*131+k+4900)*rect.size.y)
		if expanded:
			var habitat: String=Atlas.habitat_quality_key(cand)
			if habitat=="mata_ampla":
				habitat="mata_borda"
			var compatible: bool=habitat in habs
			if not compatible and "lagoa" in habs and habitat=="margem_umida":
				compatible=true
			if not compatible or Atlas.is_water(cand) or Atlas.is_road(cand):
				continue
		if decor==null or not decor._free(cand,10.0):
			continue
		var angle: float=TAU*FaunaRegional.noise(visit_day,sp,idx*131+k+6200)
		var dir: Vector2=Vector2.from_angle(angle)
		var entry: Vector2=cand+dir*110.0
		var leave: Vector2=cand-dir*110.0
		if not rect.has_point(entry) or not rect.has_point(leave):
			continue
		if not _visitor_route_clear(entry,cand,expanded) or not _visitor_route_clear(cand,leave,expanded):
			continue
		var node=Visitante.new()
		actors.add_child(node)
		if node.setup(self,sp,entry,cand,leave,float(v.dur_h)*60.0,idx):
			visit_nodes.append(node)
		else:
			node.queue_free()
		return

func _visitor_route_clear(a: Vector2,b: Vector2,expanded: bool) -> bool:
	var steps: int=maxi(1,ceili(a.distance_to(b)/8.0))
	for i in range(steps+1):
		var p: Vector2=a.lerp(b,float(i)/float(steps))
		if not decor._free(p,5.0) or (expanded and Atlas.is_water(p)):
			return false
	return true

func _precip_now(cal: Dictionary) -> bool:
	var mm: float=cal.weather.rainMm
	if mm<=0:
		return false
	var h: int=int(cal.minute/60.0)
	return Climate.hash01(4801,sim.day(),40+h)<minf(1.0,0.25+mm/25.0)

func _build_ui() -> void:
	var ui = CanvasLayer.new()
	add_child(ui)
	ui_layer = ui
	rain=CPUParticles2D.new()
	rain.amount=240
	rain.lifetime=1.2
	rain.emission_shape=CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	rain.emission_rect_extents=Vector2(520,10)
	rain.position=Vector2(320,-20)
	rain.gravity=Vector2.ZERO
	rain.spread=4.0
	rain.emitting=false
	ui.add_child(rain)
	world_hud=Control.new()
	world_hud.name="WorldHUD"
	world_hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ui.add_child(world_hud)
	world_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch = Control.new()
	touch.set_script(TouchScript)
	world_hud.add_child(touch)
	touch.connect("action_pressed",_on_action)
	touch.connect("tool_pressed",_on_tool)
	touch.connect("tool_cycle_pressed",_on_tool_cycle)
	hero.set("touch_control",touch)
	status = _label(world_hud,Vector2(14,8),12)
	info = _label(world_hud,Vector2(10,60),11)
	info.visible=false                      # M18 lote 3: o clima entrou no bloco de data e hora (um único painel); o toque nele alterna a previsão
	status.mouse_filter=Control.MOUSE_FILTER_STOP
	status.gui_input.connect(_on_info_input)
	stock_label = _label(world_hud,Vector2(436,58),11)
	message = _label(world_hud,Vector2(120,300),12)
	message.size=Vector2(400,40)
	message.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var bar=HBoxContainer.new()
	bar.position=Vector2(436,6)
	world_hud.add_child(bar)
	hud_bar=bar
	speed_button=_button(bar,"1×",_toggle_speed)
	_button(bar,"Salvar",_save)
	_button(bar,"Carregar",_load)
	menu_button=_button(bar,"Menu",func(): if menu!=null: menu.toggle(not menu.visible))
	menu_button.visible=false
	money_label=_label(world_hud,Vector2(436,34),12)       # M18 lote 3: moedas logo abaixo da barra (antes flutuavam a 76 px)
	money_label.visible=false
	hint_label=_label(world_hud,Vector2(14,44),11)         # M18 lote 3: objetivo em chip pequeno abaixo do bloco de data/clima; esmaece quando não muda
	for l in [status,info,hint_label,money_label,stock_label]:
		l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	layout_hud()
	get_viewport().size_changed.connect(layout_hud)

func _hud_safe_insets() -> Vector2:
	return UiLayout.safe_insets(self)

## Mede com a fonte escolhida e deixa o Label quebrar linhas dentro da largura disponível.
## A altura é recalculada também quando o texto encolhe; não conserva o tamanho de um alerta anterior.
func _fit_hud_label(l: Label,max_width: float) -> void:
	var font: Font=l.get_theme_font("font")
	var font_size: int=l.get_theme_font_size("font_size")
	var natural_width: float=0.0
	for paragraph in l.text.split("\n"):
		natural_width=maxf(natural_width,font.get_string_size(paragraph,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x)
	l.size.x=minf(ceilf(natural_width),max_width)
	l.size.y=l.get_minimum_size().y

## M16: HUD ancorado nos dois lados do viewport horizontal e dentro da área segura (recorte da câmera frontal).
func layout_hud() -> void:
	if status==null or hud_bar==null:
		return
	var dx: float=UiLayout.extra(self)
	var ins: Vector2=_hud_safe_insets()
	var right_x: float=436.0+dx-ins.y
	var left_width: float=maxf(64.0,right_x-(14.0+ins.x)-24.0)
	var right_width: float=maxf(64.0,UiLayout.viewport_w(self)-ins.y-right_x-14.0)
	for l in [status,info,hint_label]:
		l.position.x=14.0+ins.x
		_fit_hud_label(l,left_width)
	hint_label.position.y=status.position.y+status.size.y+10.0
	hud_bar.position.x=right_x
	hud_bar.size=hud_bar.get_combined_minimum_size()
	for l in [stock_label,money_label]:
		l.position.x=right_x
		_fit_hud_label(l,right_width)
	money_label.position.y=maxf(34.0,hud_bar.position.y+hud_bar.size.y+6.0)
	stock_label.position.y=money_label.position.y
	if money_label.visible and not money_label.text.is_empty():
		stock_label.position.y+=money_label.size.y+10.0
	message.position.x=120.0+dx*0.5
	for l in [status,info,stock_label,money_label,hint_label]:
		_hud_panel_for(l)

func _label(parent: Node,pos: Vector2,size: int) -> Label:
	var l=Label.new()
	l.position=pos
	l.add_theme_color_override("font_color",Color("#fff1ce"))
	l.add_theme_color_override("font_outline_color",Color("#243629"))
	l.add_theme_constant_override("outline_size",5)
	l.add_theme_font_size_override("font_size",roundi(float(size)*Prefs.text_scale()))
	l.set_meta("base_size",size)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	hud_labels.append(l)
	return l

## M14: escala de texto do HUD (acessibilidade); reaplicada na hora quando a preferência muda.
func apply_text_scale() -> void:
	for l in hud_labels:
		if is_instance_valid(l):
			l.add_theme_font_size_override("font_size",roundi(float(l.get_meta("base_size",11))*Prefs.text_scale()))
	layout_hud()

func _button(parent: Node,text: String,cb: Callable) -> Button:
	var b=Button.new()
	b.text=text
	b.add_theme_font_size_override("font_size",11)
	b.focus_mode=Control.FOCUS_NONE
	b.pressed.connect(cb)
	b.add_theme_color_override("font_color",Color("#fff1ce"))
	b.add_theme_color_override("font_hover_color",Color("#ffffff"))
	b.add_theme_stylebox_override("normal",_hud_box(Color(0.2,0.13,0.08,0.92),Color("#d9ad5c")))
	b.add_theme_stylebox_override("hover",_hud_box(Color(0.3,0.2,0.11,0.95),Color("#f0cf82")))
	b.add_theme_stylebox_override("pressed",_hud_box(Color(0.38,0.26,0.12,0.97),Color("#f8dc96")))
	parent.add_child(b)
	return b

## Warm dark-wood panel used behind HUD text and buttons (M10: less prototype look, readable over any ground).
func _hud_box(bg: Color,border: Color) -> StyleBox:
	return hud_frame(bg,border)

## M18 interface: moldura de pixel-art em 2 tons quentes (contorno escuro + filete dourado + faixa de madeira) com miolo quase opaco,
## 9-slice de 4 px. Autoria propria (nao copia o quadro do Stardew): legibilidade sobre qualquer chao e identidade quente.
static var _frame_cache: Dictionary={}
static func hud_frame(bg: Color,line: Color) -> StyleBoxTexture:
	var key: String="%s|%s" % [bg.to_html(true),line.to_html(false)]
	if not _frame_cache.has(key):
		var n: int=12
		var img: Image=Image.create(n,n,false,Image.FORMAT_RGBA8)
		var outline: Color=Color(0.14,0.08,0.04,1.0)
		var wood: Color=line.darkened(0.45)
		var fill: Color=Color(bg.r,bg.g,bg.b,maxf(bg.a,0.9))
		for y in range(n):
			for x in range(n):
				var d: int=mini(mini(x,n-1-x),mini(y,n-1-y))
				var c: Color=fill
				if d==0:
					c=outline
				elif d==1:
					c=line
				elif d==2:
					c=wood
				# cantos arredondados: os 3 px do vertice somem
				var cx: int=mini(x,n-1-x)
				var cy: int=mini(y,n-1-y)
				if cx+cy<=1:
					c=Color(0,0,0,0)
				img.set_pixel(x,y,c)
		var sb=StyleBoxTexture.new()
		sb.texture=ImageTexture.create_from_image(img)
		sb.texture_margin_left=4.0
		sb.texture_margin_right=4.0
		sb.texture_margin_top=4.0
		sb.texture_margin_bottom=4.0
		sb.content_margin_left=8.0
		sb.content_margin_right=8.0
		sb.content_margin_top=4.0
		sb.content_margin_bottom=4.0
		_frame_cache[key]=sb
	return _frame_cache[key]

var hint_prev: String=""
var hint_t0: int=0
var hud_panels: Dictionary={}
func _hud_panel_for(l: Label) -> void:
	if not hud_panels.has(l):
		var pnl=Panel.new()
		pnl.add_theme_stylebox_override("panel",_hud_box(Color(0.16,0.11,0.07,0.9),Color(0.85,0.66,0.36,1.0)))
		pnl.mouse_filter=Control.MOUSE_FILTER_IGNORE
		l.get_parent().add_child(pnl)
		l.get_parent().move_child(pnl,l.get_index())
		hud_panels[l]=pnl
	var pn: Panel=hud_panels[l]
	pn.visible=l.visible and l.text.strip_edges()!=""
	pn.position=l.position+Vector2(-8,-3)
	pn.size=l.size+Vector2(16,6)

func _toggle_speed() -> void:
	speed_index=(speed_index+1)%SPEEDS.size()
	speed_button.text="%d×" % int(SPEEDS[speed_index])

func _save() -> void:
	var err=Save.write(SAVE_PATH,sim.state)
	_say("Partida salva no dia %d." % sim.day() if err=="" else err)

func _load() -> void:
	var r=Save.read(SAVE_PATH)
	if r.has("state"):
		sim.setup(r.state)
		_restore_resident_runtime()
		_sync_regional_layout()
		_rebuild_fauna()
		_refresh_world_visuals(true)
		_say("Partida carregada.")
	else:
		_say(r.error)

const CutRunner=preload("res://scripts/cutscene_runner.gd")
const AudioManager=preload("res://scripts/audio_manager.gd")
var audio: Node=null
var audio_ctx_t: float=0.0
var wind_t: float=0.0
var last_animal_sfx: float=-10.0
const Moradores=preload("res://scripts/sim/moradores.gd")
const Vento=preload("res://scripts/sim/vento.gd")
const NpcScript=preload("res://scripts/npc.gd")
const AgentAI=preload("res://scripts/sim/agent_ai.gd")
var npcs: Dictionary={}
var npc_acc: float=-1.0
var inspector: Label=null
var inspector_on: bool=false
const Cutscenes=preload("res://scripts/sim/cutscenes.gd")
var cutscene: Node=null
var cutscene_speed: float=1.0
var title_open: bool=false
var title_pending: bool=false
const TitleMenu=preload("res://scripts/title_menu.gd")
var auto_cut_t: float=6.0

func cutscene_ctx() -> Dictionary:
	var ctx: Dictionary=Cutscenes.ctx_from_state(sim.state)
	var cal=sim.calendar()
	ctx.hour=float(cal.hour)+float(cal.min)/60.0
	ctx.season=int(cal.season)
	return ctx

## ---------------------------------------------------------------- wind (M08): one shared material per amplitude, driven by a slow gust model and the rain
var wind_mats: Array=[]

func _setup_wind() -> void:
	var sh=load("res://shaders/vento.gdshader")
	if not sh is Shader:
		return
	var tree_mat: ShaderMaterial=ShaderMaterial.new()
	tree_mat.shader=sh
	tree_mat.set_shader_parameter("amp",1.4)
	tree_mat.set_shader_parameter("speed",1.1)
	var low_mat: ShaderMaterial=ShaderMaterial.new()
	low_mat.shader=sh
	low_mat.set_shader_parameter("amp",1.8)
	low_mat.set_shader_parameter("speed",1.9)
	wind_mats=[tree_mat,low_mat]
	for t in trees:
		(t.node.get_child(0) as Sprite2D).material=tree_mat
	if decor!=null:
		for it in decor.items:
			if (it.kind in ["tuft","flower","fern","reed","bush"] or (it.kind=="margem" and not (str(it.id) in ["pedras_musgo","galho_caido"]))) and it.node is Node2D and it.node.get_child_count()>0:
				var sp=it.node.get_child(0)
				if sp is Sprite2D:
					sp.material=low_mat

func _update_wind() -> void:
	if wind_mats.is_empty() or sim==null:
		return
	var w: Dictionary=ambiente.wind if ambiente!=null else {"vec":Vector2(0.45,0.0),"speed":0.45}
	for m in wind_mats:
		m.set_shader_parameter("strength",clampf(float(w.speed),0.15,1.0))
		m.set_shader_parameter("lean",Vento.plant_lean(w))

## ---------------------------------------------------------------- audio hooks (M08)
func _setup_audio() -> void:
	audio=AudioManager.new()
	audio.name="Audio"
	add_child(audio)
	hero.connect("stepped",func(run):
		var inside: bool=active_room!=""
		var sfx_name: String="passo_terra"
		if not inside:
			var sm: Dictionary=SoloVivo.summary(sim.state.farm,hero.position)
			var wi: int=SoloVivo.wear_idx(hero.position)
			var wear01: float=float(sim.state.farm.solo.wear[wi])/255.0 if sim.state.farm.has("solo") else 0.0
			sfx_name=AudioManager.footstep_for(water_state!="terra",float(sm.umidade),float(sm.areia),wear01,false,int(sim.calendar().season))
		else:
			sfx_name=AudioManager.footstep_for(false,0.0,0.0,0.0,true)
		audio.play_sfx(sfx_name,-9.0 if not run else -6.0,0.1))

func sfx_for_action(kind: String) -> void:
	if audio==null:
		return
	var map: Dictionary={"plant":"enxada_impacto","wood":"machado_impacto","harvest":"foice_corte","water":"regador_agua","eggs":"coletar","milk":"ordenha","trough":"coletar","door":"porta_rangendo","sell":"moeda","collect_delivered":"moeda"}
	if map.has(kind):
		audio.play_sfx(str(map[kind]),-2.0)

func animal_sound(kind: String,pos: Vector2,state_to: String) -> void:
	if audio==null or hero==null or kind!="hen" or not state_to in ["alert","flee"]:
		return
	var now: float=Time.get_ticks_msec()/1000.0
	if now-last_animal_sfx>3.0 and pos.distance_to(hero.position)<160.0:
		last_animal_sfx=now
		audio.play_sfx("galinha",-6.0,0.1)

func _update_audio_ctx(delta: float) -> void:
	if audio==null or sim==null:
		return
	audio_ctx_t-=delta
	if audio_ctx_t>0.0:
		return
	audio_ctx_t=0.5
	var cal=sim.calendar()
	audio.set_context({"place":"title" if title_open else ("interior" if active_room!="" else "world"),"hour":float(cal.hour)+float(cal.min)/60.0,
		"rain":float(cal.weather.rainMm),"near_stream":_near_stream(hero.position),"season":int(cal.season),"festa":_village_festa()})
	_dawn_rooster(cal)

## True on days with a village event (fair) or a birthday logged by the residents' own calendar (music theme "festa").
func _village_festa() -> bool:
	var day: int=int(sim.day())
	for e in Moradores.ensure(sim.state).log:
		if int(e.get("dia",-1))==day and (str(e.get("tipo",""))=="aniversario" or str(e.get("fato",""))=="feira_do_cruzamento"):
			return true
	return false

var rooster_day: int=-1
## The owned rooster crows once at dawn (only if he is alive: the sound has a source).
func _dawn_rooster(cal) -> void:
	var h: float=float(cal.hour)+float(cal.min)/60.0
	if h>=5.5 and h<6.6 and rooster_day!=int(sim.day()):
		for r in Fauna.alive_of(sim.state.fauna,"rooster"):
			if str(r.get("owner",""))!="":
				rooster_day=int(sim.day())
				audio.play_sfx("galo",-12.0,0.03)
				return

## ---------------------------------------------------------------- residents (M08)
func _setup_residents() -> void:
	if sim==null or not npcs.is_empty() or hero_mode()!="bases":
		return
	Moradores.ensure(sim.state)
	for id in Moradores.ids():
		var n: Node2D=NpcScript.new()
		actors.add_child(n)
		n.call("setup",self,id)
		npcs[id]=n
	_restore_resident_runtime()

## A loaded state already contains its resident progress. Runtime clocks and
## presentation belong to the previous session and must not be replayed over it.
## Saves do not contain the fractional resident backlog; resume at their clock.
func _restore_resident_runtime() -> void:
	npc_acc=float(sim.state.farm.world.day)*1440.0+float(sim.state.minute)
	for n in npcs.values():
		n.call("snap",true)

func resident_world() -> Dictionary:
	var cal=sim.calendar()
	var w: Dictionary=sim.calendar().weather
	var world: Dictionary=Moradores.world_from_state(sim.state,float(cal.hour)+float(cal.min)/60.0,float(w.rainMm),float(w.tempC),hero.position)
	world["season"]=int(cal.season)
	world["month"]=int(cal.month)
	var paused: Array=[]
	for id in npcs:
		if resident_is_talking(str(id)):
			paused.append(str(id))
	world["paused_residents"]=paused
	return world

## A conversation pauses its participant at their current route point. This is
## runtime UI state, never a saved controlled flag or a pause of the world.
func resident_is_talking(id: String) -> bool:
	return is_instance_valid(cutscene) and bool(cutscene.get("running")) and bool(cutscene.get("quiet")) and str(cutscene.get_meta("resident_id",""))==id

## The model supplies the actual polyline, including corners crossed by a tick.
## Presentation consumes that route instead of interpolating through obstacles.
func _resident_motion(id: String,points: PackedVector2Array,dt: float) -> void:
	var n: Variant=npcs.get(id)
	if n is Node and is_instance_valid(n) and n.has_method("record_motion"):
		n.call("record_motion",points,dt)

func _step_residents(delta: float) -> void:
	if npcs.is_empty():
		return
	# driven by the SIMULATION clock, not screen time: sleeping, 10x/60x speed and long jumps also advance the residents (coarse LOD steps)
	var now_abs: float=float(sim.state.farm.world.day)*1440.0+float(sim.state.minute)
	if npc_acc<0.0 or now_abs<npc_acc:
		npc_acc=now_abs
		return
	var elapsed: float=maxf(0.0,now_abs-npc_acc)
	# Fixed two-minute model ticks keep scheduling and needs independent of
	# render frequency/time multiplier. Preserve the fractional remainder.
	var ticks: int=mini(2160,int(floor((elapsed+1e-7)/2.0)))
	if ticks<=0:
		return
	var w: Dictionary=resident_world()
	# Normal ticks retain their route for presentation. Explicit time jumps
	# (sleep/LOD) reconcile once, without queuing hours of delayed walking.
	var present_motion: bool=elapsed<=maxf(2.0,world_minutes(delta)+2.0)+1e-7
	if present_motion:
		w["resident_motion"]=Callable(self,"_resident_motion")
	for i in range(ticks):
		w.day=int(floor(npc_acc/1440.0))
		w.hour=fposmod(npc_acc,1440.0)/60.0
		Moradores.step(sim.state,2.0,w)
		npc_acc+=2.0
	if not present_motion:
		for n in npcs.values():
			if n is Node and is_instance_valid(n) and n.has_method("snap"):
				n.call("snap",true)
	for e in Moradores.pop_events(sim.state):
		_say(str(e))

## Residents an animal at `p` can perceive (visible on the map, within radius). Clara (vet) handles animals calmly and does not scare them.
func residents_scaring(p: Vector2,radius: float) -> Array:
	var out: Array=[]
	for id in npcs:
		var n: Node2D=npcs[id]
		if n.visible and id!="clara" and n.position.distance_to(p)<radius:
			out.append(n)
	return out

func residents_near(p: Vector2,radius: float) -> Array:
	var out: Array=[]
	if npcs.is_empty():
		return out
	var st: Dictionary=Moradores.ensure(sim.state)
	var query_room: String=room_at(p)
	for id in npcs:
		var r: Dictionary=st.res[id]
		var n: Node2D=npcs[id]
		if n.visible and not bool(r.controlled) and room_at(n.position)==query_room and n.position.distance_to(p)<radius:
			out.append(id)
	return out

## Service request from the contextual action (Helena buys; Tobias helps on the repair; Clara examines the hens).
func resident_service(id: String) -> void:
	var r: Dictionary=Moradores.sell_to_helena(sim.state,resident_world()) if id=="helena" else Moradores.request_service(sim.state,id,resident_world())
	if r.ok and audio!=null:
		audio.play_sfx("moeda" if id=="helena" else "ui_confirmar",-3.0)
	_say(str(r.message))
	if camps!=null:
		camps.refresh()

func resident_deliver(id: String) -> void:
	var r: Dictionary=preload("res://scripts/sim/encomendas.gd").deliver(sim.state,id,int(sim.day()),int(sim.calendar().month))
	if r.ok and audio!=null:
		audio.play_sfx("moeda",-3.0)
	_say(str(r.message))
	if camps!=null:
		camps.refresh()

func resident_commission(struct_id: String) -> void:
	var r: Dictionary=Moradores.commission(sim.state,struct_id,resident_world())
	if r.ok and audio!=null:
		audio.play_sfx("ui_confirmar",-3.0)
	_say(str(r.message))
	if camps!=null:
		camps.refresh()

## One line about where a resident is and what they are doing (for the village tab; only what the player could reasonably see).
func resident_status(id: String) -> String:
	var r: Dictionary=Moradores.ensure(sim.state).res[id]
	if not r.on_map:
		return "em casa"
	var names: Dictionary={"trabalhar":"trabalhando","ir_trabalhar":"a caminho do trabalho","almoco":"almoçando","visitar_propriedade":"passeando pelo vale","passear":"passeando","descansar":"descansando","obra":"ajudando na sua obra","consulta":"examinando os animais","abrigar":"se abrigando da chuva","em_casa":"voltando para casa"}
	return str(names.get(str(r.act),str(r.act)))

func resident_service_label(id: String) -> String:
	return {"helena":"Vender à Helena","tobias":"Contratar Tobias para a obra (%d)" % int(Moradores.SERV.tobias.preco),"clara":"Pedir consulta à Clara (%d)" % int(Moradores.SERV.clara.preco)}[id]

func resident_name(id: String) -> String:
	return str(Moradores.defs().moradores[id].nome)

## Conversation with a resident: the line comes only from what that resident knows (see Moradores.talk); shown with the caption UI.
func talk_to(id: String) -> void:
	if is_instance_valid(cutscene) and bool(cutscene.get("running")):
		return
	var line: Dictionary=Moradores.talk(sim.state,id,resident_world(),randf())
	var def: Dictionary={"titulo":"Conversa","pulavel":true,"passos":[{"tipo":"dialogo","quem":"%s • %s" % [line.nome,line.profissao],"texto":str(line.texto),"emocao":str(line.get("emocao",""))}]}
	var dialogue: Node=start_dialogue(def)
	if is_instance_valid(dialogue):
		dialogue.set_meta("resident_id",id)

func start_dialogue(def: Dictionary) -> Node:
	if cutscene!=null and is_instance_valid(cutscene) and cutscene.running:
		return null
	if menu!=null:
		menu.toggle(false)
	cutscene=CutRunner.new()
	cutscene.speed=cutscene_speed
	cutscene.quiet=true
	add_child(cutscene)
	cutscene.setup(self)
	cutscene.finished.connect(func(_id,_sk): cutscene.queue_free.call_deferred())
	cutscene.play_def(def,true)
	return cutscene

## Debug inspector (F9): why the nearest animal / resident did what it did (decision trace, needs, knowledge).
func toggle_inspector() -> void:
	inspector_on=not inspector_on
	if inspector==null:
		inspector=Label.new()
		inspector.position=Vector2(12,170)
		inspector.add_theme_font_size_override("font_size",11)
		inspector.add_theme_color_override("font_color",Color(0.85,1,0.85))
		inspector.add_theme_color_override("font_outline_color",Color(0,0,0))
		inspector.add_theme_constant_override("outline_size",4)
		ui_layer.add_child(inspector)
	inspector.visible=inspector_on

func _update_inspector() -> void:
	if not inspector_on or inspector==null:
		return
	var lines: Array=["[F9 inspetor de decisões]"]
	var best: Node=null
	var bd: float=1e9
	for a in fauna:
		var d: float=a.position.distance_to(hero.position)
		if d<bd and a.get("decisions")!=null:
			bd=d
			best=a
	if best!=null and bd<200.0:
		lines.append("Animal %s (%s) a %.0f px — habituação %.2f" % [str(best.name),str(best.state),bd,float(best.habituation)])
		for e in best.decisions.slice(0,3):
			lines.append("  • %s → %s: %s" % [str(e.from),str(e.to),str(e.why)])
	var st: Dictionary=Moradores.ensure(sim.state)
	for id in st.res:
		var r: Dictionary=st.res[id]
		if r.on_map or true:
			lines.append("%s: %s%s | energia %.2f social %.2f | sabe %d fatos | relação %d" % [Moradores.defs().moradores[id].nome,str(r.act),"" if r.on_map else " (em casa)",float(r.needs.energia),float(r.needs.social),r.know.size(),int(r.rel_player.value)])
			for e in r.trace.slice(0,2):
				lines.append("  • %02d:%02d %s — %s" % [int(e.hora),int((float(e.hora)-int(e.hora))*60.0),str(e.acao),str(e.porque)])
	inspector.text="\n".join(lines)

## Starts a cutscene (never two at once). Replays never change state/rewards. Returns the runner or null.
func start_cutscene(id: String,replay: bool=false) -> Node:
	if cutscene!=null and is_instance_valid(cutscene) and cutscene.running:
		return null
	if Cutscenes.get_def(id).is_empty():
		return null
	if menu!=null:
		menu.toggle(false)
	cutscene=CutRunner.new()
	cutscene.speed=cutscene_speed
	add_child(cutscene)
	cutscene.setup(self)
	cutscene.finished.connect(func(_id,_sk):
		if not smoke and not _capture_mode():
			Save.write(SAVE_PATH,sim.state)
		cutscene.queue_free.call_deferred())
	cutscene.play(id,replay)
	return cutscene

## Automatic trigger by conditions (new game after the creator, loaded saves that qualify). One cutscene at a time.
func check_auto_cutscene() -> void:
	if smoke or _capture_mode() or sim==null or camps==null:
		return
	if not Appearance.ensure(sim.state).confirmed or camps.work_active() or (cutscene!=null and is_instance_valid(cutscene) and cutscene.running):
		return
	var id: String=Cutscenes.next_auto(sim.state,cutscene_ctx())
	if id!="":
		start_cutscene(id)

func _say(text: String) -> void:
	if message==null:
		return
	message.text=text
	message_time=4.0

func _on_info_input(ev: InputEvent) -> void:
	if (ev is InputEventMouseButton and ev.pressed) or (ev is InputEventScreenTouch and ev.pressed):
		Previsao.set_visivel(sim.state,not Previsao.visivel(sim.state))
		_update_hud()

func _update_hud() -> void:
	var cal=sim.calendar()
	var w: Dictionary=cal.weather
	var region_names: Array=["Vale do Amieiro","Povoado e Lagoa","Campos Baixos","Mata Alta"]
	var place: String=rooms[active_room].label if not active_room.is_empty() else str(region_names[clampi(Atlas.region_of(hero.position)-1,0,3)])
	var sky0: String="neve" if w.rainMm>0 and w.tempC<=0.5 else ("chuva %.0f mm" % w.rainMm if w.rainMm>0 else "seco")
	var prev0: String=Previsao.linha_hud(sim.state)
	status.text="%s • %02d %s, ano %d\n%s • %s • %.0f °C • %s" % [place,cal.dom,Climate.MONTHS[cal.month],cal.year,Climate.SEASONS[cal.season],UiClock.format_minute(float(cal.minute)),sim.air_temp(),sky0]
	if prev0!="":
		status.text+="\n"+prev0
	var rep=sim.report()
	var fox_txt: String="no vale"
	for a in Fauna.alive_of(sim.state.fauna,"fox"):
		fox_txt="fora do mapa" if a.away else "no vale"
	if Fauna.alive_of(sim.state.fauna,"fox").is_empty():
		fox_txt="território vago"
	# M12: HUD limpo. O principal fica na tela; os dados científicos (O2, fauna, cisterna, solo) vivem na aba Status do menu.
	info.text=""       # M18 lote 3: clima e previsão (IV-19, toque no bloco oculta/mostra) agora vivem no bloco de data e hora
	var s: Dictionary=sim.state.farm.garden.stock
	stock_label.text="Mudas %d • Forragem %.2f kg C\nCisterna %d L" % [int(s.starts),s.cropC,roundi(rep.tankMm*100.0)]
	if hint_label!=null:
		hint_label.text=preload("res://scripts/sim/oportunidades.gd").hint(sim.state) if (camps!=null and (menu==null or not menu.visible)) else ""
		if hint_label.text=="" and camps!=null and (menu==null or not menu.visible):
			hint_label.text=Previsao.conselho_para_hud(sim.state)          # conselho facultativo (1 por vez, sem repetir por 6 dias); só possibilidade, nada é executado
		# M18 lote 3: o objetivo aparece pleno por 14 s quando muda e depois esmaece (continua legível, deixa de competir com a cena)
		if hint_label.text!=hint_prev:
			hint_prev=hint_label.text
			hint_t0=Time.get_ticks_msec()
		var hint_a: float=1.0 if float(Time.get_ticks_msec()-hint_t0)<14000.0 else 0.5
		hint_label.modulate.a=hint_a
		if hud_panels.has(hint_label):
			hud_panels[hint_label].modulate.a=hint_a
		if menu_button!=null:
			var open_ops: bool=sim.state.has("oportunidades") and not sim.state.oportunidades.abertas.is_empty()
			menu_button.text="Menu •" if open_ops else "Menu"
	var available: Array=camps.actions_here() if camps!=null else []
	var primary: Dictionary=CampScene.pick_primary(available) if camps!=null else _context_action()
	var prompt: String=str(primary.get("label",""))
	if camps!=null:
		var c: Dictionary=camps.camp()
		var cond=preload("res://scripts/sim/campaign.gd").condition(c)
		var alerts: Array=[]
		if float(c.needs.hunger)>0.6:
			alerts.append("com fome")
		if float(c.needs.thirst)>0.6:
			alerts.append("com sede")
		if float(c.needs.energy)<0.3:
			alerts.append("cansado")
		money_label.text="%d moedas" % c.money+(("\n"+", ".join(alerts)) if not alerts.is_empty() else "")      # M15: duas linhas, nada cortado na borda
		stock_label.text=("Cocho %.1f kg • Ovos %d • Galinhas %d" % [c.trough.C/0.378,int(c.nest.eggs),sim.owned_hens()]) if active_room=="galinheiro" else ""
		if c.work!=null:
			prompt="Obra %d%%" % roundi((1.0-c.work.remaining/c.work.total)*100.0)
		hero.set("speed_scale",cond.speed)
	touch.set("action_label",prompt)
	var tn: Array=["",""]
	var options: int=0
	if camps!=null:
		options=CampScene.tool_options(available).size()
		var chosen: Dictionary=CampScene.pick_tool(available,camps.preferred_tool)
		tn=camps.tool_names(chosen)
		var plot_target: int=-1
		if not _world_input_blocked() and str(chosen.get("kind","")) in ["plant","water","harvest"]:
			plot_target=int(chosen.get("index",-1))
			stock_label.text=camps.plot_feedback(chosen)
		if plot_target!=selected_plot:
			selected_plot=plot_target
			beds.queue_redraw()
	touch.set("tool_count",options)
	touch.set("tool_label",tn[0])
	touch.set("tool_sub",tn[1])
	# PF-38: conteúdo primeiro, geometria e molduras depois, no mesmo quadro.
	layout_hud()
	touch.queue_redraw()

## Water for the hero (M10): depth from the bank distance, wading/swimming slows and tires (colder water costs more),
## and an exhausted hero is blocked from entering deep water (the creek collision is switched on only for him).
## M12 living soil on screen: the baked ground gets a shader fed by the simulation's own soil state (wetness, puddles, organic matter,
## sand, trampling). The hero's footsteps feed the same wear grid the animals use. Refreshed every second; no per-frame image work.
func Campaign_stove_lit() -> bool:
	return preload("res://scripts/sim/campaign.gd").stove_lit(sim.state)

func Progress_stats_nights() -> int:
	if camps==null:
		return 0
	return int(preload("res://scripts/sim/progress.gd").ensure(camps.camp()).stats.get("nights",0))

func _update_solo(delta: float) -> void:
	if sim==null or ground_sprite==null or not sim.state.farm.has("world"):
		return
	if solo_mat==null:
		solo_mat=ShaderMaterial.new()
		solo_mat.shader=load("res://shaders/solo_vivo.gdshader")
		ground_sprite.material=solo_mat
	if hero!=null and not smoke and not _capture_mode():
		var travel: float=hero.position.distance_to(solo_last_pos)
		solo_last_pos=hero.position
		if travel>0.05 and travel<40.0 and active_room=="" and water_state=="terra":
			SoloVivo.step_on(sim.state.farm,hero.position,travel)
	solo_timer-=delta
	if solo_timer>0.0:
		return
	solo_timer=1.0
	var m: Dictionary=SoloVivo.maps(sim.state.farm)
	if solo_coarse_tex==null:
		solo_coarse_tex=ImageTexture.create_from_image(m.coarse)
		solo_wear_tex=ImageTexture.create_from_image(m.wear)
	else:
		solo_coarse_tex.update(m.coarse)
		solo_wear_tex.update(m.wear)
	solo_mat.set_shader_parameter("soil_coarse",solo_coarse_tex)
	solo_mat.set_shader_parameter("wear_map",solo_wear_tex)
	var cal=sim.calendar()
	var winter: bool=int(cal.get("season",0))==3 if cal is Dictionary else false
	solo_mat.set_shader_parameter("effects",0.15 if season_shown==3 else 1.0)
	solo_mat.set_shader_parameter("dry_season",0.6 if season_shown==1 else (0.2 if season_shown==2 else 0.0))
	solo_mat.set_shader_parameter("rain_now",1.0 if (cal.weather.rainMm>1.0 and rain.emitting) else 0.0)
	_update_solo_regional(m,cal,winter)

## M17: o mesmo shader de solo vivo nas regiões 2..4, alimentado pela média regional da simulação (chuva molha o povoado e a mata, não só a propriedade).
func _update_solo_regional(_m: Dictionary,cal,winter: bool) -> void:
	if ground_extra.is_empty():
		return
	var img: Image=SoloVivo.regional_coarse(sim.state.farm)
	if solo_reg_tex==null:
		solo_reg_tex=ImageTexture.create_from_image(img)
		solo_reg_wear=ImageTexture.create_from_image(Image.create_from_data(4,4,false,Image.FORMAT_R8,PackedByteArray([0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0])))
		solo_reg_mat=ShaderMaterial.new()
		solo_reg_mat.shader=load("res://shaders/solo_vivo.gdshader")
		solo_reg_mat.set_shader_parameter("soil_coarse",solo_reg_tex)
		solo_reg_mat.set_shader_parameter("wear_map",solo_reg_wear)
		for rid in ground_extra:
			ground_extra[rid].material=solo_reg_mat
	else:
		solo_reg_tex.update(img)
	solo_reg_mat.set_shader_parameter("effects",0.15 if season_shown==3 else 1.0)
	solo_reg_mat.set_shader_parameter("dry_season",0.6 if season_shown==1 else (0.2 if season_shown==2 else 0.0))
	solo_reg_mat.set_shader_parameter("rain_now",1.0 if (cal.weather.rainMm>1.0 and rain.emitting) else 0.0)

func _update_water(delta: float) -> void:
	if hero==null or water_polys.is_empty():
		return
	var d: float=AguaHero.travel_depth(hero.position,water_polys,shallow_fords)
	var st: String=AguaHero.state_hyst(d,water_state)
	var energy: float=1.0
	if camps!=null:
		energy=float(camps.camp().needs.energy)
	if st=="terra":
		hero.collision_mask=1 if AguaHero.can_start_deep(energy) else 3
		# exausto contra a agua funda: avisa por que nao passa (antes o heroi so "empacava" sem explicacao) e aponta o remedio
		if hero.collision_mask==3 and hero.velocity.length()>5.0 and hero.get_slide_collision_count()>0:
			var colw=hero.get_last_slide_collision()
			var obj=colw.get_collider() if colw!=null else null
			if obj!=null and (int(obj.get("collision_layer"))&2)!=0 and Time.get_ticks_msec()/1000.0-water_block_t>8.0:
				water_block_t=Time.get_ticks_msec()/1000.0
				_say("Cansado demais para atravessar água funda. Descanse na cama ou coma algo; ou procure um trecho raso/ponte.")
	else:
		hero.collision_mask=3 if st=="vau" and not AguaHero.can_start_deep(energy) else 1
	if st!=water_state:
		if audio!=null and (st!="terra" or water_state!="terra"):
			audio.play_sfx("regador_agua",-10.0)
		water_state=st
	hero.call("set_water",st,delta,d)
	if st!="terra" and not smoke:
		# correnteza pela tangente local do canal: arrasta devagar o corpo na água funda (nada contra/a favor sente-se); lagoa e remanso não arrastam
		var drift: Vector2=AguaHero.current_drift(hero.position,d)
		if drift!=Vector2.ZERO:
			hero.move_and_collide(drift*delta)
	if st=="nado" and camps!=null and energy<=AguaHero.EXHAUSTED:
		# safety: exhausted in deep water -> dragged to the nearest bank, shaken (energy floor) and a little thirstier; never stuck or drowned
		hero.position=AguaHero.rescue_point(hero.position,water_polys)
		hero.velocity=Vector2.ZERO
		camps.camp().needs.energy=0.06
		camps.camp().needs.thirst=minf(1.0,float(camps.camp().needs.thirst)+0.08)
		water_state="terra"
		_say("Exausto, você foi arrastado de volta à margem. Descanse antes de tentar de novo.")
		return
	if st!="terra" and sim!=null and not smoke and not _capture_mode():
		var minutes: float=world_minutes(delta)
		var msg: String=AguaHero.tick(sim.state,minutes,st,sim.air_temp())
		water_hint_t-=delta
		if msg!="" and water_hint_t<=0.0:
			water_hint_t=6.0
			_say(msg)

## The best action for where the player stands (garden bed, stream, bed).
func _context_action() -> Dictionary:
	selected_plot=-1
	var p: Vector2=hero.position
	if active_room=="casa":
		return {"kind":"sleep","label":"Dormir"}
	for k in data.garden:
		var pt: Array=data.garden[k]
		if p.distance_to(Vector2(pt[0],pt[1]+6))<34:
			var index=int(k)
			selected_plot=index
			var farm: Dictionary=sim.state.farm
			var st=Farm.crop_status(farm,index)
			beds.queue_redraw()
			if st.kind=="empty":
				return {"kind":"plant","index":index,"label":"Plantar"}
			if st.kind=="ready":
				return {"kind":"harvest","index":index,"label":"Colher"}
			if farm.garden.stock.cropC>1e-6 and farm.world.cells[index].soil.litterC<0.6:
				if farm.world.cells[index].soil.water>=60:
					return {"kind":"mulch","index":index,"label":"Cobrir"}
			return {"kind":"water","index":index,"label":"Regar"}
	if _near_stream(p):
		return {"kind":"stream","label":"Água"}
	return {"kind":"","label":""}

func _near_stream(p: Vector2) -> bool:
	for poly in data.river_polys:
		var pts=PackedVector2Array()
		for q in poly:
			pts.append(_v(q))
		for i in range(pts.size()):
			if Geometry2D.get_closest_point_to_segment(p,pts[i],pts[(i+1)%pts.size()]).distance_to(p)<16:
				return true
	return false

func _unhandled_input(event: InputEvent) -> void:
	if booting:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_E:
				_on_action()
			KEY_F:
				_on_tool()
			KEY_Q:
				_on_tool_cycle()

## Ações do mundo não atravessam menus, tela de título ou cenas narrativas.
func _world_input_blocked() -> bool:
	return booting or title_open or (is_instance_valid(menu) and menu.visible) or (is_instance_valid(cutscene) and cutscene.running) or (camps!=null and camps.sleeping)

## O modal controla a apresentação e a entrada juntas, inclusive durante fades e fim de obra.
func _sync_world_modal() -> void:
	var blocked: bool=_world_input_blocked()
	if is_instance_valid(world_hud):
		world_hud.visible=not blocked
	if is_instance_valid(touch):
		touch.set_blocked(blocked)
	if is_instance_valid(hero):
		if blocked:
			hero.frozen=true
			hero.velocity=Vector2.ZERO
		elif _modal_blocked:
			hero.frozen=hero.cinematic or (camps!=null and (camps.working or camps.sleeping))
	_modal_blocked=blocked

## Botao de ferramenta: executa a ferramenta do contexto (enxada/regador/machado/vara...). Sem uso aqui, explica onde usar.
func _on_tool() -> void:
	if _world_input_blocked() or camps==null:
		return
	var ta: Dictionary=camps.tool_action()
	if ta.is_empty():
		_say("Sem uso de ferramenta aqui. Enxada/regador: perto de um canteiro; machado: onde houver madeira; vara: na beira do córrego.")
		return
	camps.perform(ta)

func _on_tool_cycle() -> void:
	if _world_input_blocked() or camps==null or camps.work_active():
		return
	var a: Dictionary=camps.cycle_tool()
	if a.is_empty():
		return
	var names: Array=camps.tool_names(a)
	touch.set("tool_label",names[0])
	touch.set("tool_sub",names[1])
	touch.queue_redraw()
	_say("Selecionado: "+str(a.label))

func _on_action() -> void:
	if _world_input_blocked():
		return
	if camps!=null:
		var acts: Array=camps.actions_here()
		if acts.is_empty():
			_say("Nada para fazer aqui. Abra o Menu para loja, obras e inventário.")
		else:
			var pa: Dictionary=camps.primary_action()          # botao de acao = contexto; sem contexto, a tecla E usa a ferramenta
			camps.perform(pa if not pa.is_empty() else CampScene.pick_tool(acts,camps.preferred_tool))
		return
	var a=_context_action()
	match a.kind:
		"":
			_say("Aproxime-se de um canteiro, do córrego ou da cama.")
		"sleep":
			var cal=sim.calendar()
			var until: float=6.0*60.0+(1440.0 if cal.minute>=6.0*60.0 else 0.0)
			var ev=sim.advance(until-cal.minute)
			_on_new_day(ev)
			_say("Você dormiu até as 06:00.")
		"stream":
			_say(sim.collect_stream(hero.position.y).message)
			_refresh_world_visuals(false)
		_:
			var r=sim.act(a.kind,int(a.index))
			_say(r.message)
			_refresh_world_visuals(false)

# ---- geometry helpers ----
func _v(a: Array) -> Vector2:
	return Vector2(a[0],a[1])

func _texture(path: String) -> Texture2D:
	if not textures.has(path):
		var tex = load("res://data/"+path)
		if not tex is Texture2D:
			failed = true
			push_error("Texture ausente: "+path)
			return null
		textures[path] = tex
	return textures[path]

func _make_sprite(parent: Node2D,e: Dictionary) -> Node2D:
	var node = Node2D.new()
	node.position = Vector2(e.x,e.y)
	parent.add_child(node)
	var sp = Sprite2D.new()
	var tex: Texture2D = _texture(e.file)
	if e.has("region"):
		var r: Array = e.region
		var atlas = AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(r[0],r[1],r[2],r[3])
		atlas.filter_clip = true
		tex = atlas
	sp.texture = tex
	sp.centered = false
	sp.position = Vector2(e.left-e.x,e.top-e.y)
	if e.get("flip",false):
		sp.flip_h = true
	node.add_child(sp)
	return node

func _box(center: Vector2,size: Vector2) -> StaticBody2D:
	var body = StaticBody2D.new()
	body.position = center
	var shape = CollisionShape2D.new()
	var rect = RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)
	add_child(body)
	return body

## M18 P0b: sala do povoado (venda, oficina, consultório, mercado). O piso é um retângulo atrás da fachada; as paredes são segmentos físicos com o vão da porta na frente
## (entrada e saída só por ele). A fachada de arte do lote entra em `closed` pelo world_decor; piso, paredes de corte e mobília aparecem só com o herói dentro.
func _sala_povoado(rid: String) -> void:
	var lay: Dictionary=interior[rid]
	var fl: Array=lay.floor
	var a: Vector2=Vector2(fl[0][0],fl[0][1])
	var b: Vector2=Vector2(fl[1][0],fl[1][1])
	var c: Vector2=Vector2(fl[2][0],fl[2][1])
	var d: Vector2=Vector2(fl[3][0],fl[3][1])
	rooms[rid]={"polygon":PackedVector2Array([a,b,c,d]),"closed":[],"open":[],"label":str(lay.label)}
	var pa: Vector2=Vector2(lay.door.a[0],lay.door.a[1])
	var pb: Vector2=Vector2(lay.door.b[0],lay.door.b[1])
	_segment(a,pa)
	_segment(pb,b)
	_segment(b,c)
	_segment(c,d)
	_segment(d,a)
	var ptex: Dictionary=lay.piso
	var pn=_make_sprite(ground,{"file":ptex.file,"x":float(ptex.left),"y":float(ptex.top),"left":float(ptex.left),"top":float(ptex.top)})
	pn.visible=false
	rooms[rid].open.append(pn)

## Sala (interior) onde o morador trabalha/mora; {} se ele não tem sala.
func sala_do_morador(id: String) -> Dictionary:
	for rid in interior:
		if str(interior[rid].get("residente",""))==id:
			return interior[rid]
	return {}

func _segment(a: Vector2,b: Vector2) -> void:
	var body = StaticBody2D.new()
	var shape = CollisionShape2D.new()
	var wall = SegmentShape2D.new()
	wall.a = a
	wall.b = b
	shape.shape = wall
	body.add_child(shape)
	add_child(body)

func room_at(point: Vector2) -> String:
	for id in rooms:
		if Geometry2D.is_point_in_polygon(point,rooms[id].polygon):
			return id
	return ""

func _update_room() -> void:
	var next: String = room_at(hero.position)
	if next != active_room:
		# M18 lote 3: no jogo real a fachada e o interior trocam com um fade curto (0,22 s) ao cruzar o vão da porta; em smoke, testes e capturas a troca segue instantânea (determinística)
		var fade: bool=not smoke and not _capture_mode() and is_inside_tree() and hero!=null
		for id in rooms:
			for n in rooms[id].closed:
				_room_node_vis(n,id != next,fade)
			for n in rooms[id].open:
				_room_node_vis(n,id == next,fade)
		_door_crossed(active_room,next)
		active_room = next

## M18 PF-04: registro dos cruzamentos de porta e som de porta com histerese (testes e capturas contam os eventos; o som so toca no jogo real).
var door_events: Array=[]
var _door_sfx_t: float=-99.0

func _door_crossed(from_room: String,to_room: String) -> void:
	var now: float=float(Time.get_ticks_msec())/1000.0
	var toca: bool=AudioManager.door_sfx_allowed(_door_sfx_t,now)
	door_events.append({"de":from_room,"para":to_room,"som":toca})
	if toca:
		_door_sfx_t=now
		if audio!=null and not smoke and not _capture_mode():
			audio.play_sfx("porta_rangendo",-7.0,0.08)

## M18 lote 3: o herói está na feira (dentro do mercado comunitário ou a menos de 150 px da porta dele)?
func feira_ativa() -> bool:
	if hero==null:
		return false
	if active_room=="mercado_comunitario":
		return true
	var d: Vector2=village_doors.get("mercado_comunitario",Vector2.INF)
	return d!=Vector2.INF and hero.position.distance_to(d)<150.0

func _room_node_vis(n,show: bool,fade: bool) -> void:
	if not is_instance_valid(n):
		return
	if n.has_meta("room_tw"):
		var old=n.get_meta("room_tw")
		if old is Tween and old.is_valid():
			old.kill()
		n.remove_meta("room_tw")
	if not fade or not (n is CanvasItem):
		n.visible=show
		if n is CanvasItem:
			OclusaoFade.definir_fade_sala(n,1.0)
		return
	var cur: float=float(n.get_meta("room_fade",1.0))
	if show:
		if not n.visible:
			OclusaoFade.definir_fade_sala(n,0.0)
			n.visible=true
			cur=0.0
		var tw=create_tween()
		tw.tween_method(func(x: float): OclusaoFade.definir_fade_sala(n,x),cur,1.0,0.22*(1.0-cur)+0.02)
		n.set_meta("room_tw",tw)
	elif n.visible:
		var tw2=create_tween()
		tw2.tween_method(func(x: float): OclusaoFade.definir_fade_sala(n,x),cur,0.0,0.22*cur+0.02)
		tw2.tween_callback(func():
			if is_instance_valid(n):
				n.visible=false
				OclusaoFade.definir_fade_sala(n,1.0))
		n.set_meta("room_tw",tw2)

# ---- automated QA ----
func _smoke() -> void:
	if sim.is_campaign():
		await load("res://scripts/smoke_m06.gd").run(self)
	else:
		await load("res://scripts/smoke_m04.gd").run(self)

func _capture(folder: String) -> void:
	var ok: bool
	if "--protagonistas" in OS.get_cmdline_user_args():
		ok=await Capture.run_protagonistas(self,folder)
	elif "--moradores" in OS.get_cmdline_user_args():
		ok=await Capture.run_moradores(self,folder)
	elif "--titulo" in OS.get_cmdline_user_args():
		ok=await Capture.run_titulo(self,folder)
	elif "--ferramentas" in OS.get_cmdline_user_args():
		ok=await Capture.run_ferramentas(self,folder)
	elif "--estados" in OS.get_cmdline_user_args():
		ok=await Capture.run_estados(self,folder)
	elif "--interior" in OS.get_cmdline_user_args():
		ok=await Capture.run_interior(self,folder)
	elif "--ambiente" in OS.get_cmdline_user_args():
		ok=await Capture.run_ambiente(self,folder)
	elif "--solo" in OS.get_cmdline_user_args():
		ok=await Capture.run_solo(self,folder)
	elif "--antesdepois" in OS.get_cmdline_user_args():
		ok=await preload("res://scripts/qa_antes_depois.gd").run(self,folder)
	elif "--cena" in OS.get_cmdline_user_args():
		ok=await preload("res://scripts/qa_cena.gd").run(self,folder)
	elif "--dialogos" in OS.get_cmdline_user_args():
		ok=await preload("res://scripts/qa_dialogos.gd").run(self,folder)
	elif "--predios" in OS.get_cmdline_user_args():
		ok=preload("res://scripts/qa_predios.gd").run(self,folder)
	elif "--colisoes" in OS.get_cmdline_user_args():
		var rr: Dictionary=preload("res://scripts/qa_colisoes.gd").auditar(self)
		var hist: Dictionary={}
		for f in rr.falhas:
			var kk: String=str(f).split("@")[0]
			hist[kk]=int(hist.get(kk,0))+1
		print("M18_COLISOES n=",rr.n," falhas=",rr.falhas.size()," ",hist)
		for rid in interior:
			if interior.has(rid):
				var da: Vector2=Vector2(interior[rid].door.a[0],interior[rid].door.a[1])
				var db: Vector2=Vector2(interior[rid].door.b[0],interior[rid].door.b[1])
				print("M18_ENTRADA ",rid," ",preload("res://scripts/qa_colisoes.gd").entradas(self,rid,da,db))
				var fb: Dictionary=preload("res://scripts/qa_colisoes.gd").fachada_base(self,rid,da,db)
				print("M18_FACHADA ",rid," n=",fb.n," falhas=",fb.falhas.size()," ",fb.falhas.slice(0,8))
				var pm: Dictionary=preload("res://scripts/qa_colisoes.gd").perimetro(self,rid,da,db)
				print("M18_PERIMETRO ",rid," raios=",pm.n," livres=",pm.falhas.size()," ",pm.falhas.slice(0,6))
		var so: Dictionary=preload("res://scripts/qa_colisoes.gd").sobreposicoes(self)
		print("M18_SOBREPOSICOES n=",so.n," falhas=",so.falhas.size()," ",so.falhas.slice(0,30))
		ok=true
	elif "--fauna-colisao" in OS.get_cmdline_user_args():
		var fr: Dictionary=await preload("res://scripts/qa_colisoes.gd").fauna_atravessa(self,["hen","rabbit","cow","fox"],150)
		print("PF07_FAUNA n=",fr.n," falhas=",fr.falhas.size()," ",fr.falhas.slice(0,40))
		ok=true
	elif "--terreno" in OS.get_cmdline_user_args():
		ok=await preload("res://scripts/qa_terreno.gd").run(self,folder)
	elif "--visaogeral" in OS.get_cmdline_user_args():
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--centros="):
				for pr in a.trim_prefix("--centros=").split(";"):
					var xy=pr.split(",")
					preload("res://scripts/qa_oclusao.gd").CENTROS_VISAO.append(Vector2(float(xy[0]),float(xy[1])))
		ok=await preload("res://scripts/qa_oclusao.gd").visao_geral(self,folder)
	elif "--oclusao" in OS.get_cmdline_user_args():
		ok=await preload("res://scripts/qa_oclusao.gd").run(self,folder)
	elif "--agua" in OS.get_cmdline_user_args():
		ok=await Capture.run_agua(self,folder)
	elif "--fauna" in OS.get_cmdline_user_args():
		ok=await Capture.run_fauna(self,folder)
	elif "--planta" in OS.get_cmdline_user_args():
		ok=await Capture.run_planta(self,folder)
	elif "--gelo" in OS.get_cmdline_user_args():
		ok=await Capture.run_gelo(self,folder)
	elif "--mapicons" in OS.get_cmdline_user_args():
		ok=await Capture.run_mapicons(self,folder)
	elif "--pedidos" in OS.get_cmdline_user_args():
		ok=await preload("res://scripts/qa_pedidos.gd").run(self,folder)
	elif "--primeiro-dia" in OS.get_cmdline_user_args():
		ok=await preload("res://scripts/qa_first_day.gd").run(self,folder)
	elif "--manejo" in OS.get_cmdline_user_args():
		ok=await preload("res://scripts/qa_husbandry.gd").run(self,folder)
	elif "--tempo-mundo" in OS.get_cmdline_user_args():
		ok=await preload("res://scripts/qa_world_time.gd").run(self,folder)
	elif "--resident-load" in OS.get_cmdline_user_args():
		ok=await preload("res://scripts/qa_resident_load.gd").run(self,folder)
	elif "--resident-routes" in OS.get_cmdline_user_args():
		ok=await preload("res://scripts/qa_resident_routes.gd").run(self,folder)
	elif "--ui" in OS.get_cmdline_user_args():
		ok=await Capture.run_ui(self,folder)
	elif "--estacoes" in OS.get_cmdline_user_args():
		ok=await Capture.run_estacoes(self,folder)
	elif "--bases" in OS.get_cmdline_user_args():
		ok=await Capture.run_bases(self,folder)
	elif "--escala" in OS.get_cmdline_user_args():
		ok=await Capture.run_escala(self,folder)
	elif camps!=null:
		ok=await Capture.run_campaign(self,folder)
	else:
		ok=await Capture.run(self,folder)
	if ok:
		print("M04_CAPTURE_OK")
		get_tree().quit()
	else:
		push_error("Capturas falharam")
		get_tree().quit(23)

## Demo of the pilot cutscene for Movie Maker: godot --write-movie out.avi --fixed-fps 30 -- --campaign --video-cutscene
func _video_cutscene() -> void:
	Capture._set_time(self,8.5*60.0)
	Capture._pause(self,true)
	await get_tree().create_timer(0.5).timeout
	var r=start_cutscene("chegada_propriedade")
	var info: Dictionary={"passos":0,"pulada":false}
	if r!=null:
		await r.finished
		info={"passos":r.log.size(),"pulada":r.ended_skipped}
	await get_tree().create_timer(1.5).timeout
	print("M07_CUTSCENE_VIDEO_OK ",JSON.stringify(info))
	get_tree().quit()

## M08 demo for Movie Maker: title screen -> tools at the garden (hoe, watering can, sickle, axe) -> residents and a contextual conversation.
## godot --write-movie out.avi --fixed-fps 30 -- --campaign --video-m08
## A deep-water point of the creek with no reeds in front of it (clean view for captures and videos).
func deep_clear_point(near_y: float=415.0,band: float=140.0):
	var best=null
	var bscore: float=-1.0
	for poly in water_polys:
		var r: Rect2=Rect2(poly[0],Vector2.ZERO)
		for q in poly:
			r=r.expand(q)
		var yy: float=r.position.y
		while yy<r.end.y:
			var xx: float=r.position.x
			while xx<r.end.x:
				var p: Vector2=Vector2(xx,yy)
				if absf(yy-near_y)<band and AguaHero.depth(p,water_polys)>=1.0 and not Rect2(440,335,190,95).has_point(p):      # not under the bridge
					var clear: float=1e9
					for it in decor.items:
						if (str(it.kind)=="reed" or str(it.kind)=="margem") and it.node!=null and is_instance_valid(it.node):
							clear=minf(clear,it.node.position.distance_to(p+Vector2(0,10)))
					if clear>bscore:
						bscore=clear
						best=p
				xx+=3.0
			yy+=3.0
	return best

## Walks the hero to `target` at `speed` px/s driving the real visual state machine, so water, footsteps (soil wear) and splash react like in play.
func _walk_to(target: Vector2,speed: float,run: bool=false) -> void:
	while hero.position.distance_to(target)>1.5:
		var dt: float=get_process_delta_time()
		var d: Vector2=(target-hero.position)
		var step: float=minf(d.length(),speed*float(hero.water_mult)*dt)
		if absf(d.x)>absf(d.y):
			hero.dir="right" if d.x>0 else "left"
		else:
			hero.dir="down" if d.y>0 else "up"
		hero.position+=d.normalized()*step
		hero.call("visual_step",step,run,dt)
		await get_tree().process_frame

## M13 gameplay video: title sign, animals eating/resting, chicks, residents at work, swimming, real fire and smoke, storm on the soil, inventory and map.
func _video_m13() -> void:
	Capture._set_time(self,10.0*60.0)
	var pst: Dictionary=load("res://scripts/sim/progress.gd").ensure(sim.state.farm.campaign)
	pst.stats.nights=1
	title_pending=true
	_open_title()
	await get_tree().create_timer(4.5).timeout
	await title_node._begin(false)
	var cam: Camera2D=get_viewport().get_camera_2d()
	hero.set_physics_process(false)
	# 1) animals eat, then rest (real behaviour states, the same clips the AI uses)
	cam.zoom=Vector2(3.0,3.0)
	hero.position=Vector2(800,452)
	Capture._place(self,Vector2(800,436))
	var x0: float=752.0
	var i0: int=0
	for kind in ["hen","rooster","rabbit","squirrel","cardinal"]:
		for a in fauna:
			if is_instance_valid(a) and a.kind==kind and not a.get("is_chick_node"):
				a.position=Vector2(x0+float(i0)*24.0,432)
				a.home=a.position
				a.paused=false
				a.call("_set_state","eat",4.0)
				i0+=1
				break
	await get_tree().create_timer(4.3).timeout
	for a in fauna:
		if is_instance_valid(a) and a.position.distance_to(Vector2(800,432))<70.0 and a.kind in ["hen","rabbit"]:
			a.call("_set_state","rest",4.0)
	await get_tree().create_timer(4.0).timeout
	# 2) two chicks born from the simulation (chick art for 45 days, then hen art)
	for k in range(2):
		var ch=Fauna_spawn_chick(Vector2(790.0+float(k)*18.0,436.0))
	_sync_fauna()
	await get_tree().create_timer(4.0).timeout
	# 3) residents at their trade
	var st: Dictionary=Moradores.ensure(sim.state)
	for id in ["tobias","helena"]:
		var r: Dictionary=st.res[id]
		r.on_map=true
		r.act="trabalhar"
		r.pos=Vector2(840.0 if id=="tobias" else 760.0,440.0)
		npcs[id].call("snap")
	cam.zoom=Vector2(3.0,3.0)
	Capture._place(self,Vector2(800,430))
	await get_tree().create_timer(5.0).timeout
	st.res.tobias.on_map=false
	st.res.helena.on_map=false
	# 4) swimming
	var deep=deep_clear_point()
	cam.zoom=Vector2(2.6,2.6)
	hero.position=deep+Vector2(-60,0)
	hero.dir="right"
	hero.call("visual_step",0.0,false,0.2)
	await get_tree().create_timer(1.0).timeout
	await _walk_to(deep+Vector2(60,0),48.0)
	await get_tree().create_timer(0.6).timeout
	await _walk_to(deep+Vector2(-60,0),48.0)
	await get_tree().create_timer(0.8).timeout
	# 5) real fire: cooking lights the stove -> smoke at dusk
	Capture._set_time(self,19.0*60.0)
	preload("res://scripts/sim/campaign.gd").light_stove(sim.state,3.0,"cozinhar")
	cam.zoom=Vector2(1.9,1.9)
	hero.position=Vector2(800,330)
	Capture._place(self,Vector2(820,240))
	await get_tree().create_timer(6.0).timeout
	# 6) storm on the soil
	Capture._set_time(self,12.0*60.0)
	cam.zoom=Vector2(1.7,1.7)
	hero.position=Vector2(760,430)
	Capture._place(self,hero.position)
	var farm: Dictionary=sim.state.farm
	SoloVivo.ensure(farm)
	var Land=load("res://scripts/sim/land.gd")
	for c in farm.world.cells:
		c.soil.water=70.0
		c.surface=0.0
	for k in range(3):
		var nw=Land.world_advance(farm.world,{"rainMm":30.0,"tempC":14.0,"light":0.3,"month":4,"daylightHours":13.0},true)
		if not nw.is_empty():
			farm.world=nw
		solo_timer=0.0
		await get_tree().create_timer(1.0).timeout
	await get_tree().create_timer(1.0).timeout
	# 7) inventory and map
	if camps!=null:
		menu.toggle(true)
		for t in ["inv","map"]:
			menu._tab(t)
			await get_tree().create_timer(2.0).timeout
		menu.toggle(false)
	print("M13_VIDEO_OK")
	get_tree().quit()

## M14 video: the same yard through the four seasons (real light, ground, flowers, footsteps), the new touch controls (right and left handed), the illustrated map and the diary with opportunities.
func _video_m14() -> void:
	Capture._set_time(self,10.0*60.0)
	var pst: Dictionary=load("res://scripts/sim/progress.gd").ensure(sim.state.farm.campaign)
	pst.stats.nights=1
	title_pending=true
	_open_title()
	await get_tree().create_timer(4.0).timeout
	await title_node._begin(false)
	var cam: Camera2D=get_viewport().get_camera_2d()
	hero.set_physics_process(false)
	cam.zoom=Vector2(1.8,1.8)
	for target in [0,1,2,3]:
		var guard: int=0
		while int(sim.calendar().season)!=target and guard<60:
			Capture._jump_days(self,10)
			guard+=1
		Capture._jump_days(self,20)
		Capture._pause(self,false)
		Capture._set_time(self,10.5*60.0)
		hero.position=Vector2(660,436)
		Capture._place(self,hero.position)
		await get_tree().create_timer(0.8).timeout
		await _walk_to(Vector2(900,430),44.0)
		await get_tree().create_timer(0.6).timeout
		Capture._set_time(self,18.3*60.0)
		await _walk_to(Vector2(780,442),44.0,true)
		await get_tree().create_timer(0.6).timeout
	var Prefs=load("res://scripts/prefs.gd")
	Prefs.set_pref("canhoto",true)
	Prefs.set_pref("escala",1.25)
	touch.set("action_label","Colher")
	touch.queue_redraw()
	await get_tree().create_timer(1.6).timeout
	Prefs.set_pref("canhoto",false)
	Prefs.set_pref("escala",1.0)
	touch.queue_redraw()
	if camps!=null:
		menu.toggle(true)
		for t in ["map","diary"]:
			menu._tab(t)
			await get_tree().create_timer(2.0).timeout
		menu.toggle(false)
	print("M14_VIDEO_OK")
	get_tree().quit()

## M15 video: tour dos interiores (casa com cozinha, sala e quarto; celeiro) e caminhada pelo quintal, pátio, horta, pomar e pasto, com a fauna visitante quando há arte.
func _video_m15() -> void:
	Capture._set_time(self,10.0*60.0)
	var pst: Dictionary=load("res://scripts/sim/progress.gd").ensure(sim.state.farm.campaign)
	pst.stats.nights=1
	title_pending=true
	_open_title()
	await get_tree().create_timer(4.0).timeout
	await title_node._begin(false)
	var cam: Camera2D=get_viewport().get_camera_2d()
	hero.set_physics_process(false)
	cam.zoom=Vector2(2.4,2.4)
	hero.position=Vector2(805,430)
	Capture._place(self,hero.position)
	await get_tree().create_timer(0.8).timeout
	for p in [Vector2(790,392),Vector2(786,364),Vector2(765,340),Vector2(742,322),Vector2(790,330),Vector2(836,306),Vector2(790,350),Vector2(786,392)]:
		await _walk_to(p,46.0)
		await get_tree().create_timer(0.7).timeout
	cam.zoom=Vector2(2.0,2.0)
	for p in [Vector2(915,452),Vector2(960,440),Vector2(1050,400),Vector2(1050,350),Vector2(1048,392),Vector2(1010,470),Vector2(1010,520)]:
		await _walk_to(p,48.0)
		await get_tree().create_timer(0.6).timeout
	cam.zoom=Vector2(1.7,1.7)
	for p in [Vector2(1100,470),Vector2(1230,520),Vector2(1300,400),Vector2(1330,392)]:
		await _walk_to(p,52.0)
		await get_tree().create_timer(0.5).timeout
	# visitantes da fauna regional (arte PixelLab) forrageando no pasto
	var i: int=0
	for sp in ["deer","raccoon","turkey","opossum","wood_duck","frog","turtle","hummingbird"]:
		if Visitante.has_art(sp):
			var n=Visitante.new()
			actors.add_child(n)
			var spot: Vector2=hero.position+Vector2(-70.0+float(i)*30.0,-26.0+float(i%2)*40.0)
			if n.setup(self,sp,spot+Vector2(-60,0),spot,spot+Vector2(260,0),12.0,i):
				visit_nodes.append(n)
			i+=1
	cam.zoom=Vector2(2.6,2.6)
	await get_tree().create_timer(10.0).timeout
	print("M15_VIDEO_OK")
	get_tree().quit()

## M16: o herói atravessa a propriedade até o povoado com a FÍSICA REAL do jogador (passeio, caminhada, corrida, aceleração, curvas, paradas), pelo grafo de estradas; registra a velocidade
## medida por trecho em m/s (qa/m16/video/velocidades_m16.json). Run: --write-movie ... -- --campaign --video-m16
func _steer(target: Vector2,mag: float,run: bool) -> void:
	var d: Vector2=(target-hero.position)
	var v: Vector2=d.normalized()*mag if d.length()>1.0 else Vector2.ZERO
	if mag<0.5:
		# passeio: o analógico de toque entrega inclinações pequenas (as ações de teclado têm zona morta de 0,5)
		touch.set("axis",v)
		return
	touch.set("axis",Vector2.ZERO)
	Input.action_release("ui_left")
	Input.action_release("ui_right")
	Input.action_release("ui_up")
	Input.action_release("ui_down")
	if v.x>0.0:
		Input.action_press("ui_right",v.x)
	elif v.x<0.0:
		Input.action_press("ui_left",-v.x)
	if v.y>0.0:
		Input.action_press("ui_down",v.y)
	elif v.y<0.0:
		Input.action_press("ui_up",-v.y)
	var ev: InputEventKey=InputEventKey.new()
	ev.physical_keycode=KEY_SHIFT
	ev.keycode=KEY_SHIFT
	ev.pressed=run
	Input.parse_input_event(ev)

func _release_steer() -> void:
	touch.set("axis",Vector2.ZERO)
	for a in ["ui_left","ui_right","ui_up","ui_down"]:
		Input.action_release(a)
	var ev: InputEventKey=InputEventKey.new()
	ev.physical_keycode=KEY_SHIFT
	ev.keycode=KEY_SHIFT
	ev.pressed=false
	Input.parse_input_event(ev)

func _video_m16() -> void:
	Capture._set_time(self,9.0*60.0+20.0)
	var pst: Dictionary=load("res://scripts/sim/progress.gd").ensure(sim.state.farm.campaign)
	pst.stats.nights=1
	title_pending=true
	_open_title()
	await get_tree().create_timer(3.5).timeout
	await title_node._begin(false)
	var cam: Camera2D=get_viewport().get_camera_2d()
	cam.zoom=Vector2(2.2,2.2)
	hero.position=Moradores.node_pos("casa_porta")+Vector2(0,24)
	Capture._place(self,hero.position)
	hero.set_physics_process(true)
	var log: Array=[]
	var guard: int=0
	while (hero.frozen or hero.cinematic) and guard<600:
		guard+=1
		await get_tree().physics_frame
	await get_tree().create_timer(1.5).timeout
	var legs0: Array=[["cruz","stroll",""],["r2b","walk",""],["r2","run",""],["r1","run",""],["leste","run","zoom_out"],["v_praca","walk",""],["venda","walk","pausa"],["v_praca","walk",""],["v_clara","walk","pausa"],["v_praca","walk",""],["v_tobias","walk","pausa"],["v_lagoa","walk","pausa"]]
	# M17: cada trecho segue a ROTA do grafo (ruas orgânicas do atlas), nó a nó, no mesmo modo de marcha
	var legs: Array=[]
	var at: String="cruz"
	for l0 in legs0:
		var rt: Array=Moradores.route(at,str(l0[0]))
		for k in range(1,rt.size()):
			legs.append([str(rt[k]),str(l0[1]),str(l0[2]) if k==rt.size()-1 else ""])
		if rt.size()<=1:
			legs.append([str(l0[0]),str(l0[1]),str(l0[2])])
		at=str(l0[0])
	var stuck: int=0
	for leg in legs:
		var tgt: Vector2=Moradores.node_pos(str(leg[0]))
		var mode: String=str(leg[1])
		var mag: float=0.42 if mode=="stroll" else 1.0
		var t0: float=Time.get_ticks_msec()/1000.0
		var p0: Vector2=hero.position
		var sum: float=0.0
		var n: int=0
		var peak: float=0.0
		var frames: int=0
		var max_frames: int=int(p0.distance_to(tgt)/20.0*30.0)+120
		while hero.position.distance_to(tgt)>10.0 and frames<max_frames:
			_steer(tgt,mag,mode=="run")
			await get_tree().physics_frame
			frames+=1
			if frames>20:
				var sp: float=hero.velocity.length()/20.6
				sum+=sp
				n+=1
				peak=maxf(peak,sp)
		if hero.position.distance_to(tgt)>10.0:
			stuck+=1
		log.append({"nó":str(leg[0]),"modo":mode,"dist_px":snappedf(p0.distance_to(hero.position),0.1),"v_media_ms":snappedf(sum/maxf(1.0,float(n)),0.01),"v_pico_ms":snappedf(peak,0.01),"quadros":frames,"chegou":hero.position.distance_to(tgt)<=10.0})
		if str(leg[2])=="zoom_out":
			cam.zoom=Vector2(1.9,1.9)
		if str(leg[2])=="pausa":
			_release_steer()
			await get_tree().create_timer(2.2).timeout
	_release_steer()
	await get_tree().create_timer(2.0).timeout
	var dir_abs: String=OS.get_environment("M16_VIDEO_LOG")
	var out: FileAccess=FileAccess.open(dir_abs if dir_abs!="" else "user://velocidades_m16.json",FileAccess.WRITE)
	if out!=null:
		out.store_string(JSON.stringify({"trechos":log,"presos":stuck,"px_por_m":20.6},"  "))
	print("M16_VIDEO_OK presos=",stuck)
	get_tree().quit()

## M17: travessia da ponte PixelLab (ida e volta) e chegada física às quatro portas do povoado, com a física real do jogador (analógico/teclas), sem teleporte dentro de cada trecho.
## Registra por trecho se chegou e a distância final; fecha com M17_VIDEO_OK presos=N (N deve ser 0).
func _video_m17() -> void:
	Capture._set_time(self,10.0*60.0)
	var pst: Dictionary=load("res://scripts/sim/progress.gd").ensure(sim.state.farm.campaign)
	pst.stats.nights=1
	title_pending=true
	_open_title()
	await get_tree().create_timer(3.0).timeout
	await title_node._begin(false)
	var cam: Camera2D=get_viewport().get_camera_2d()
	cam.zoom=Vector2(2.6,2.6)
	hero.position=Vector2(380,392)
	Capture._place(self,hero.position)
	hero.set_physics_process(true)
	var guard: int=0
	while (hero.frozen or hero.cinematic) and guard<600:
		guard+=1
		await get_tree().physics_frame
	await get_tree().create_timer(1.2).timeout
	var log: Array=[]
	var stuck: int=0
	var legs: Array=[["ponte_oeste",Vector2(470,388),"walk",""],["ponte_meio",Vector2(524,388),"walk",""],["ponte_leste",Vector2(610,388),"walk","pausa"],["ponte_meio_volta",Vector2(524,388),"walk",""],["margem_oeste",Vector2(400,388),"run",""]]
	for lot_id in ["venda_helena","consultorio_clara","oficina_tobias","mercado_comunitario"]:
		legs.append(["corte:"+lot_id,Vector2.ZERO,"corte",lot_id])
	for leg in legs:
		var tgt: Vector2=leg[1]
		var mode: String=str(leg[2])
		if mode=="corte":
			_release_steer()
			var door: Vector2=village_doors.get(str(leg[3]),Vector2.ZERO)
			cam.zoom=Vector2(2.4,2.4)
			hero.position=door+Vector2(0,70)
			Capture._place(self,hero.position)
			await get_tree().create_timer(0.6).timeout
			tgt=door
			mode="walk"
		var p0: Vector2=hero.position
		var frames: int=0
		var max_frames: int=int(p0.distance_to(tgt)/20.0*30.0)+150
		while hero.position.distance_to(tgt)>8.0 and frames<max_frames:
			_steer(tgt,1.0,mode=="run")
			await get_tree().physics_frame
			frames+=1
		var ok: bool=hero.position.distance_to(tgt)<=8.0
		if not ok:
			stuck+=1
		log.append({"trecho":str(leg[0]),"dist_inicial_px":snappedf(p0.distance_to(tgt),0.1),"dist_final_px":snappedf(hero.position.distance_to(tgt),0.1),"quadros":frames,"chegou":ok})
		if str(leg[3])=="pausa" or str(leg[2])=="corte" or str(leg[3])!="":
			_release_steer()
			await get_tree().create_timer(1.6).timeout
	_release_steer()
	await get_tree().create_timer(1.5).timeout
	var dir_abs: String=OS.get_environment("M17_VIDEO_LOG")
	var out: FileAccess=FileAccess.open(dir_abs if dir_abs!="" else "user://trajetos_m17.json",FileAccess.WRITE)
	if out!=null:
		out.store_string(JSON.stringify({"trechos":log,"presos":stuck},"  "))
	print("M17_VIDEO_OK presos=",stuck)
	get_tree().quit()

## M18 lote 3: vídeo real de jogo. Entra e sai pelas portas das 4 construções da propriedade e dos 4 prédios do povoado com a física real (sem teleporte entre a porta e o interior),
## com o fade de fachada/interior ativo (este modo NÃO é "captura": a troca é a do jogo real). Fecha com M18_VIDEO_OK presos=N (N deve ser 0).
func _video_m18() -> void:
	Capture._set_time(self,11.0*60.0)
	var pst: Dictionary=load("res://scripts/sim/progress.gd").ensure(sim.state.farm.campaign)
	pst.stats.nights=1
	await get_tree().create_timer(2.5).timeout       # fora do modo "captura" o jogo abre o título sozinho: só o fechamos (abrir outro deixava dois títulos)
	if title_node!=null and is_instance_valid(title_node):
		await title_node._begin(false)
	var cam: Camera2D=get_viewport().get_camera_2d()
	cam.zoom=Vector2(2.4,2.4)
	hero.set_physics_process(true)
	var guard: int=0
	while (hero.frozen or hero.cinematic) and guard<600:
		guard+=1
		await get_tree().physics_frame
	var presos: int=0
	var log: Array=[]
	var rotas: Array=[]
	for b in data.buildings:
		var rid: String=str(b.id)
		if not interior.has(rid) or not interior[rid].has("wake"):
			continue
		var a: Vector2=_v(b.corners[0])
		var f: Vector2=_v(b.corners[1])
		var door: Vector2=a.lerp(f,(float(b.door[0])+float(b.door[1]))*0.5)
		var normal: Vector2=Vector2(f.y-a.y,a.x-f.x).normalized()
		rotas.append([rid,door-normal*46.0,door-normal*8.0,Vector2(interior[rid].wake[0],interior[rid].wake[1])])
	for lot_id in ["venda_helena","consultorio_clara","oficina_tobias","mercado_comunitario"]:
		if village_doors.has(lot_id) and interior.has(lot_id):
			var dr: Vector2=village_doors[lot_id]
			rotas.append([lot_id,dr+Vector2(0,60),dr+Vector2(0,6),Vector2(interior[lot_id].wake[0],interior[lot_id].wake[1])])
	for r in rotas:
		_release_steer()
		hero.position=r[1]
		Capture._place(self,hero.position)
		await get_tree().create_timer(0.7).timeout
		var seq: Array=[["porta",r[2]],["dentro",r[3]],["sair",r[2]],["fora",r[1]]]
		for st in seq:
			var tgt: Vector2=st[1]
			var frames: int=0
			var p_ini: Vector2=hero.position
			var inside_only: bool=str(st[0])=="dentro"       # o trecho interno é em linha reta (sem busca de caminho): vale chegar ao interior da sala e avançar 24 px além da porta
			while hero.position.distance_to(tgt)>10.0 and frames<420:
				if inside_only and frames>40 and active_room==str(r[0]) and hero.position.distance_to(p_ini)>24.0:
					break
				_steer(tgt,1.0,false)
				await get_tree().physics_frame
				frames+=1
			var ok: bool=hero.position.distance_to(tgt)<=10.0 or (inside_only and active_room==str(r[0]) and hero.position.distance_to(p_ini)>24.0)
			if not ok:
				presos+=1
			log.append({"predio":str(r[0]),"trecho":str(st[0]),"chegou":ok,"quadros":frames,"sala":active_room})
			if st[0]=="dentro":
				_release_steer()
				await get_tree().create_timer(1.3).timeout
	_release_steer()
	await get_tree().create_timer(0.8).timeout
	var dir_abs: String=OS.get_environment("M18_VIDEO_LOG")
	var out: FileAccess=FileAccess.open(dir_abs if dir_abs!="" else "user://trajetos_m18.json",FileAccess.WRITE)
	if out!=null:
		out.store_string(JSON.stringify({"trechos":log,"presos":presos},"  "))
	print("M18_VIDEO_OK presos=",presos)
	get_tree().quit()

func Fauna_spawn_chick(p: Vector2) -> Dictionary:
	var ind: Dictionary=Fauna.spawn_hen(sim.state.fauna,p.x,p.y)
	ind["chick"]=true
	ind["age"]=4
	ind.C=ind.C*0.12
	ind.N=ind.N*0.12
	return ind

## M12 demo video: menu, soil under a storm, swimming (entry, strokes, exit), smoke and fireflies. Run with --write-movie.
func _video_m12() -> void:
	Capture._set_time(self,10.0*60.0)
	Capture._pause(self,true)
	var pst: Dictionary=load("res://scripts/sim/progress.gd").ensure(sim.state.farm.campaign)
	pst.stats.nights=1
	title_pending=true
	_open_title()
	await get_tree().create_timer(4.0).timeout
	await title_node._begin(false)
	var cam: Camera2D=get_viewport().get_camera_2d()
	hero.set_physics_process(false)
	# 1) swimming across the creek
	var deep=deep_clear_point()
	cam.zoom=Vector2(2.4,2.4)
	hero.position=deep+Vector2(-60,0)
	hero.dir="right"
	hero.call("visual_step",0.0,false,0.2)
	await get_tree().create_timer(1.2).timeout
	await _walk_to(deep+Vector2(70,0),50.0)
	await get_tree().create_timer(0.8).timeout
	await _walk_to(deep+Vector2(-70,0),50.0)
	await get_tree().create_timer(0.8).timeout
	# 2) storm on the soil, then the trampled lane (same simulation, shader reads it)
	cam.zoom=Vector2(1.6,1.6)
	hero.position=Vector2(760,430)
	Capture._place(self,hero.position)
	var farm: Dictionary=sim.state.farm
	SoloVivo.ensure(farm)
	var Land=load("res://scripts/sim/land.gd")
	for c in farm.world.cells:
		c.soil.water=70.0
		c.surface=0.0
	await get_tree().create_timer(1.5).timeout
	for k in range(3):
		var nw=Land.world_advance(farm.world,{"rainMm":30.0,"tempC":14.0,"light":0.3,"month":4,"daylightHours":13.0},true)
		if not nw.is_empty():
			farm.world=nw
		solo_timer=0.0
		await get_tree().create_timer(1.1).timeout
	for i in range(14):
		SoloVivo.step_on(farm,Vector2(640.0+float(i)*24.0,380.0+float(i)*3.0),60.0)
		SoloVivo.step_on(farm,Vector2(640.0+float(i)*24.0+12.0,383.0+float(i)*3.0),60.0)
	solo_timer=0.0
	await _walk_to(Vector2(900,452),55.0)
	await get_tree().create_timer(1.0).timeout
	# 3) dusk: chimney smoke and fireflies by the creek
	Capture._set_time(self,19.2*60.0)
	cam.zoom=Vector2(1.9,1.9)
	hero.position=Vector2(800,330)
	Capture._place(self,Vector2(820,240))
	ambiente.smoke_on=true
	ambiente.set_process(false)
	for i in range(160):
		ambiente.tick(0.04)
	ambiente.set_process(true)
	await get_tree().create_timer(3.5).timeout
	# 4) the animated menu
	if camps!=null:
		menu.toggle(true)
		for t in ["status","shop","village"]:
			menu._tab(t)
			await get_tree().create_timer(1.4).timeout
		menu.toggle(false)
	await get_tree().create_timer(0.8).timeout
	print("M12_VIDEO_OK")
	get_tree().quit()

func _video_m08() -> void:
	Capture._set_time(self,9.5*60.0)
	Capture._pause(self,true)
	title_pending=true
	_open_title()
	await get_tree().create_timer(5.5).timeout
	await title_node._begin(false)
	var cam: Camera2D=get_viewport().get_camera_2d()
	cam.zoom=Vector2(2.6,2.6)
	var pst: Dictionary=load("res://scripts/sim/progress.gd").ensure(sim.state.farm.campaign)
	pst.stats.planted=1
	pst.stats.harvested=1
	pst.stats.nights=1
	hero.position=Vector2(748,392)
	hero.dir="right"
	hero.call("visual_step",0.0,false,0.2)
	Capture._place(self,hero.position+Vector2(0,-6))
	await get_tree().create_timer(1.0).timeout
	for tool in ["enxada","regador","foice","machado"]:
		hero.call("play_action",tool,1.4)
		await get_tree().create_timer(1.9).timeout
	# residents: simulate the morning then talk to Helena
	var w: Dictionary=resident_world()
	w.erase("player")
	for i in range(0,70):
		w.hour=fposmod(5.0+float(i)*5.0/60.0,24.0)
		Moradores.step(sim.state,5.0,w)
	for id in npcs:
		npcs[id].call("snap")
	var hl: Dictionary=Moradores.ensure(sim.state).res.helena
	hl.know["horta_plantada"]={"dia":1,"fonte":"obs"}
	hero.position=hl.pos+Vector2(-34,14)
	hero.dir="right"
	Capture._place(self,hero.position+Vector2(26,-12))
	cam.zoom=Vector2(2.4,2.4)
	await get_tree().create_timer(1.5).timeout
	talk_to("helena")
	await get_tree().create_timer(5.0).timeout
	if cutscene!=null and is_instance_valid(cutscene):
		cutscene.skip=true
	await get_tree().create_timer(1.0).timeout
	print("M08_VIDEO_OK")
	get_tree().quit()

## Self-test of the real player flow (non-capture mode): title -> new game -> creator -> confirm -> automatic arrival cutscene -> control returned.
## godot --path godot -- --campaign --fluxo   (needs a display: xvfb-run)
func _fluxo_test() -> void:
	var fail=func(msg: String):
		push_error("FLUXO: "+msg)
		get_tree().quit(60)
	cutscene_speed=40.0
	await get_tree().create_timer(1.5).timeout
	if not title_open or title_node==null:
		fail.call("menu principal não abriu")
		return
	var paused_day: int=sim.day()
	var paused_minute: float=float(sim.state.minute)
	await get_tree().create_timer(1.0).timeout
	if sim.day()!=paused_day or not is_equal_approx(float(sim.state.minute),paused_minute):
		fail.call("o mundo avançou com o menu aberto")
		return
	await title_node._begin(true)
	await get_tree().create_timer(0.3).timeout
	if title_open or not menu.visible:
		fail.call("o criador de personagem não abriu depois do novo jogo")
		return
	if Appearance.ensure(sim.state).confirmed:
		fail.call("novo jogo deveria começar com aparência não confirmada")
		return
	# Exercise the actual creator callback, including its deferred arrival trigger.
	var confirm: Button=null
	for control in menu.body.find_children("*","Button",true,false):
		if control.text=="Confirmar aparência e começar":
			confirm=control
			break
	if confirm==null:
		fail.call("botão de confirmação do criador não encontrado")
		return
	confirm.pressed.emit()
	await get_tree().create_timer(0.5).timeout
	if cutscene==null or not is_instance_valid(cutscene) or not cutscene.running:
		fail.call("a cena de chegada não começou depois de confirmar (calendário no dia %d)" % int(sim.state.farm.world.day))
		return
	await cutscene.finished
	if hero.cinematic or hero.frozen or not ui_layer.visible:
		fail.call("controle/UI não devolvidos")
		return
	if Cutscenes.status(sim.state,"chegada_propriedade")!="vista":
		fail.call("estado da cena não persistido")
		return
	# conversation, inspector and save round trip in the real scene
	var hl: Dictionary=Moradores.ensure(sim.state).res.helena
	hl.on_map=true
	hl.pos=hero.position+Vector2(20,0)
	for id in npcs:
		npcs[id].call("snap")
	cutscene_speed=1.0
	talk_to("helena")
	await get_tree().create_timer(0.6).timeout
	if cutscene==null or not is_instance_valid(cutscene) or not cutscene.running:
		fail.call("a conversa com a moradora não abriu")
		return
	cutscene.skip=true
	await cutscene.finished
	toggle_inspector()
	await get_tree().create_timer(0.3).timeout
	if inspector==null or not inspector.visible or inspector.text.length()<20:
		fail.call("inspetor de decisões vazio")
		return
	# service through the scene (Helena buys eggs at the shop at 10:00): money in, goods out, no script errors
	sim.state.minute=10.0*60.0
	var cmp: Dictionary=sim.state.farm.campaign
	var Camp=load("res://scripts/sim/campaign.gd")
	Camp._add_lot(cmp,"ovo",6.0,6.0*Camp.EGG_C,6.0*Camp.EGG_N,"market")
	cmp.counters.boughtC+=6.0*Camp.EGG_C
	cmp.counters.boughtN+=6.0*Camp.EGG_N
	hl.on_map=true
	hl.controlled=false
	hl.pos=Moradores.node_pos("venda")
	var money0: int=int(cmp.money)
	resident_service("helena")
	if int(cmp.money)<=money0 or Camp.qty(cmp,"ovo")>0.01:
		fail.call("serviço da Helena pela cena não vendeu os ovos (%d -> %d)" % [money0,int(cmp.money)])
		return
	# village tab builds (no script errors) and the cow cycle works through the scene: buy -> arrives -> milk accumulates -> "Ordenhar" action
	menu.toggle(true)
	menu._tab("village")
	menu._tab("shop")
	menu.toggle(false)
	cmp.structures.cerca_horta.state="reparada"
	cmp.structures.deposito.state="reparado"
	cmp.money=int(cmp.money)+400
	if not sim.buy("vaca",1.0).ok:
		fail.call("compra da vaca falhou")
		return
	for i in range(4):
		sim.advance(1440.0)
	_sync_fauna()
	var cown=null
	for a in fauna:
		if a.kind=="cow":
			var ind=fauna_individual(int(a.eco_id))
			if ind!=null and str(ind.get("owner",""))!="":
				cown=a
	if cown==null:
		fail.call("a vaca comprada não apareceu na cena")
		return
	hero.position=cown.position+Vector2(20,0)
	var has_milk_action=false
	for act in camps.actions_here():
		if str(act.kind)=="milk":
			has_milk_action=true
	if not has_milk_action or float(cmp.get("milk",{"L":0.0}).L)<0.5:
		fail.call("ação de ordenha ausente ou sem leite (%.1f L)" % float(cmp.get("milk",{"L":0.0}).L))
		return
	camps._perform_now({"kind":"milk"})
	if Camp.qty(cmp,"leite")<0.5:
		fail.call("a ordenha não colocou leite no inventário")
		return
	var dec=Save.decode(Save.encode(sim.state))
	if not dec.has("state") or Cutscenes.status(dec.state,"chegada_propriedade")!="vista" or Moradores.validate(dec.state)!="":
		fail.call("save/load do fluxo falhou")
		return
	# M11 water through the real scene: swimming slows and tires, never hydrates, and exhaustion drags the hero ashore
	var deep=null
	var pts0: PackedVector2Array=water_polys[0]
	var yy: float=pts0[0].y
	while yy<pts0[0].y+400.0 and deep==null:
		var xx: float=pts0[0].x-30.0
		while xx<pts0[0].x+120.0 and deep==null:
			if AguaHero.depth(Vector2(xx,yy),water_polys)>=1.0:
				deep=Vector2(xx,yy)
			xx+=2.0
		yy+=2.0
	if deep==null:
		fail.call("sem ponto fundo no córrego para o teste de natação")
		return
	hero.position=deep
	cmp.needs.thirst=0.4
	cmp.needs.energy=0.8
	_update_water(0.2)
	if water_state!="nado" or float(hero.water_mult)>=0.5 or float(hero.water_sub)<0.38:
		fail.call("em água funda o herói deveria nadar mais devagar e submerso: %s %.2f %.2f" % [water_state,float(hero.water_mult),float(hero.water_sub)])
		return
	var thirst0: float=float(cmp.needs.thirst)
	var en0: float=float(cmp.needs.energy)
	for i in range(30):
		AguaHero.tick(sim.state,1.0,"nado",15.0)
	if float(cmp.needs.thirst)<thirst0 or float(cmp.needs.energy)>=en0:
		fail.call("nadar não pode hidratar nem poupar energia")
		return
	cmp.needs.energy=0.01
	hero.position=deep
	_update_water(0.2)
	if AguaHero.depth(hero.position,water_polys)>0.0 or float(cmp.needs.energy)<0.05:
		fail.call("exaustão deveria arrastar o herói à margem com energia mínima")
		return
	# A parada do AudioServer termina depois do mix e da limpeza da thread principal.
	# Encerrar no mesmo frame do último efeito deixa playbacks aguardando liberação.
	var audio_released: bool=await audio.shutdown()
	if not audio_released:
		fail.call("playbacks de áudio não foram liberados antes do encerramento")
		return
	print("M08_FLUXO_OK")
	get_tree().quit()

func _video() -> void:
	await Capture.video(self)
	print("M04_VIDEO_OK")
	get_tree().quit()
