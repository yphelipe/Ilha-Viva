extends RefCounted
## M06 scene layer of the campaign profile: structure states (visual + physical), the coop door
## collider, delivery box, contextual actions and the timed-work mode. It owns no simulation
## state: everything it shows or changes goes through WorldSim/Campaign.
const Campaign=preload("res://scripts/sim/campaign.gd")
const Fauna=preload("res://scripts/sim/fauna_eco.gd")
const PoultryCare=preload("res://scripts/sim/poultry_care.gd")
const Progress=preload("res://scripts/sim/progress.gd")
const ACOES_PATH="res://design/acoes_protagonista_m06.json"
const WorldArt="res://data/world_art.json"
const Visuais=preload("res://scripts/sim/estados_visuais.gd")
const Pred=preload("res://scripts/sim/predio_geom.gd")
const BROKEN_FENCES=[Vector2(865,482),Vector2(1015,482),Vector2(865,652),Vector2(965,652)]
var vale
var fences: Array=[]            ## {node, body, pos, garden}
var door_body: StaticBody2D
var door_a: Vector2
var door_b: Vector2
var door_mid: Vector2
var coop_center: Vector2
var nest_pos: Vector2
var bed_pos: Vector2=Vector2.INF
var delivery_pos: Vector2
var delivery_node: Node2D
var working: bool=false
var sleeping: bool=false
var work_label: Label
var last_structs: Dictionary={}
var dressing: Dictionary={}        ## structure id -> {state, nodes} scene dressing currently shown (props appear/disappear per visual state)
var last_door: bool=true
var door_marker: Node2D
var acoes: Dictionary={}
var missing_clips: Dictionary={}   ## action id -> times performed without a clip in the active art (shown in the Diário)
var played_clips: Dictionary={}
var pending: Dictionary={}         ## action waiting for its contact instant {a, t, impact, dur, fired}

func setup(v) -> void:
	vale=v
	var reg=JSON.parse_string(FileAccess.get_file_as_string(ACOES_PATH))
	if reg is Dictionary:
		acoes=reg
	if vale.interior.has("casa"):
		for it in vale.interior.casa.items:
			if it.tipo=="cama":
				bed_pos=Vector2(it.x,it.y)
	for b in vale.data.buildings:
		if b.id=="galinheiro":
			var poly: PackedVector2Array=vale.rooms.galinheiro.polygon
			var c=Vector2.ZERO
			for p in poly:
				c+=p
			coop_center=c/poly.size()
			var l=vale._v(b.walls[0][1])
			var r=vale._v(b.walls[1][0])
			door_a=l
			door_b=r
			door_mid=(l+r)/2.0
			for o in b.objects:
				if o.kind=="ninho":
					nest_pos=Vector2(o.x,o.y)
		if b.id=="casa":
			for o in b.objects:
				if o.kind=="cama":
					bed_pos=Vector2(o.x,o.y)
	_swap_nest()
	delivery_pos=vale.decor._spot(Vector2(735,438),6.0) if vale.decor!=null else Vector2(735,438)
	if delivery_pos==Vector2.INF:
		delivery_pos=Vector2(735,438)
	# coop door: a physical segment across the doorway that exists while the door is closed
	door_body=StaticBody2D.new()
	var shape=CollisionShape2D.new()
	var seg=SegmentShape2D.new()
	seg.a=door_a
	seg.b=door_b
	shape.shape=seg
	door_body.add_child(shape)
	vale.add_child(door_body)
	door_marker=Node2D.new()
	vale.actors.add_child(door_marker)
	door_marker.position=door_mid
	var rect=ColorRect.new()
	rect.size=Vector2(maxf(absf(door_b.x-door_a.x),6.0),3.0)
	rect.position=Vector2(-rect.size.x/2.0,-2)
	rect.color=Color("#6b4a2a")
	door_marker.add_child(rect)
	delivery_node=vale.decor._sprite(vale.actors,"crate",delivery_pos.round())
	vale._box(delivery_pos+Vector2(0,-3),Vector2(12,6))
	# the sprites of the garden fence segments get a deterministic gap while the fence is broken
	for f in fences:
		f.garden=f.pos.y>=478.0 and f.pos.y<=656.0 and f.pos.x>=800.0 and f.pos.x<=1080.0
	refresh()

func camp() -> Dictionary:
	return vale.sim.state.farm.campaign

func broken(pos: Vector2) -> bool:
	for b in BROKEN_FENCES:
		if b.distance_to(pos)<2.0:
			return true
	return false

## PixelLab exterior per state (M18): every building is drawn as vertical slices (sim/predio_geom.gd), each sorted by the wall-foot height at its x, so the hero standing
## beside a lateral facade is never covered by a sprite sorted at the front corner. The slices replace the closed group (entering still reveals the interior).
var applied: Dictionary={}      ## building id -> arte já fatiada (evita refazer as fatias a cada refresh)
var origins: Dictionary={}      ## building id -> Vector2 (canto superior esquerdo da arte no mundo)
func _apply_state_sprite(id: String,path: String) -> void:
	if str(applied.get(id,""))==path:
		return
	var tx=load(path)
	if not tx is Texture2D:
		return
	applied[id]=path
	var closed: Array=vale.rooms[id].closed
	var b: Dictionary={}
	for e in vale.data.buildings:
		if str(e.id)==id:
			b=e
	if not origins.has(id):
		if id in ["casa","celeiro"]:
			var org: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://art_pixellab/construcoes/%s/origem.json" % id))
			origins[id]=Vector2(float(org.x0),float(org.y0))
		else:
			var sp0: Sprite2D=closed[0].get_child(0) as Sprite2D if closed.size()>0 else null
			if sp0==null:
				return
			origins[id]=closed[0].position+sp0.position
	var show: bool=vale.active_room!=id
	var col: Color=Visuais.tint(id,Visuais.look_state(camp(),id))
	for n in closed:
		n.queue_free()
	closed.clear()
	for sp in Pred.fatias(tx,origins[id],b.corners):
		sp.visible=show
		sp.modulate=col
		vale.actors.add_child(sp)
		closed.append(sp)
	_muro_da_arte(id,closed)
	vale.oclusao_n=-1

## M18: o pé físico da fachada segue a arte. Uma poligonal no pé de cada coluna opaca (menos a folga da porta) vira colisão sólida: transparência/fade nunca substitui colisão.
const MURO_RECUO: float=3.0
const MURO_FOLGA_PORTA: float=20.0
var muros: Dictionary={}
func _muro_da_arte(id: String,strips: Array) -> void:
	if muros.has(id) and is_instance_valid(muros[id]):
		muros[id].queue_free()
	var body: StaticBody2D=StaticBody2D.new()
	body.name="MuroArte_%s" % id
	var pa: Vector2=Vector2.INF
	var pb: Vector2=Vector2.INF
	if vale.interior.has(id):
		pa=Vector2(vale.interior[id].door.a[0],vale.interior[id].door.a[1])
		pb=Vector2(vale.interior[id].door.b[0],vale.interior[id].door.b[1])
	var prev: Vector2=Vector2.INF
	for sp in strips:
		var p: Vector2=Vector2(sp.position.x,sp.position.y-1.0-MURO_RECUO)
		var livre: bool=pa!=Vector2.INF and Geometry2D.get_closest_point_to_segment(p,pa,pb).distance_to(p)<=MURO_FOLGA_PORTA
		if livre:
			prev=Vector2.INF
			continue
		var cs0: CollisionShape2D=CollisionShape2D.new()
		var seg0: SegmentShape2D=SegmentShape2D.new()
		seg0.a=p+Vector2(-1.5,0)
		seg0.b=p+Vector2(1.5,0)
		cs0.shape=seg0
		body.add_child(cs0)
		if prev!=Vector2.INF and absf(p.x-prev.x)<=4.5 and absf(p.y-prev.y)<=40.0:
			var cs: CollisionShape2D=CollisionShape2D.new()
			var seg: SegmentShape2D=SegmentShape2D.new()
			seg.a=prev
			seg.b=p
			cs.shape=seg
			body.add_child(cs)
		prev=p
	vale.add_child(body)
	muros[id]=body

## The coop's old nest (part of the original furniture sprite) is replaced by the PixelLab nest with eggs, anchored at the nest object's position.
func _swap_nest() -> void:
	var tx=load("res://data/world_art/ninho_pl.png")
	if not tx is Texture2D or not vale.rooms.has("galinheiro") or nest_pos==Vector2.ZERO:
		return
	for n in vale.rooms.galinheiro.open:
		var sp: Sprite2D=n.get_child(0) as Sprite2D if n.get_child_count()>0 else null      # as fatias de parede de corte são Sprite2D sem filhos
		if sp!=null and sp.texture!=null and str(sp.texture.resource_path).contains("galinheiro_furniture"):
			sp.texture=tx
			sp.position=nest_pos-n.position-Vector2(roundf(tx.get_width()/2.0),float(tx.get_height()-4))

## Sleeping with a visible lying body: the player's own (already tinted) idle frame rotated 90 degrees lies on the bed for a moment, "Zzz" floats up, then the
## night is simulated and the hero wakes on the free spot beside the bed (no clipping). Without waiting in smoke/capture runs (tests need the immediate result).
func _sleep_scene() -> void:
	if sleeping:
		return
	sleeping=true
	vale._sync_world_modal()
	var hero=vale.hero
	var wake: Vector2=hero.position
	var lay: Node2D=null
	if vale.interior.has("casa"):
		var w: Array=vale.interior.casa.wake
		wake=Vector2(w[0],w[1])
		hero.position=bed_pos
	var fid: String=str(hero.atlas.idle.right[0].id)
	if hero.frames.has(fid):
		var img: Image=(hero.frames[fid] as Texture2D).get_image()
		img.rotate_90(COUNTERCLOCKWISE)
		lay=Node2D.new()
		lay.position=bed_pos+Vector2(0,2)
		var sp: Sprite2D=Sprite2D.new()
		sp.texture=ImageTexture.create_from_image(img)
		sp.centered=true
		sp.position=Vector2(0,-6)
		lay.add_child(sp)
		var zz: Label=Label.new()
		zz.text="z z z"
		zz.add_theme_font_size_override("font_size",9)
		zz.add_theme_color_override("font_color",Color(1,1,1))
		zz.add_theme_color_override("font_outline_color",Color(0,0,0))
		zz.add_theme_constant_override("outline_size",3)
		zz.position=Vector2(-10,-28)
		lay.add_child(zz)
		vale.actors.add_child(lay)
	hero.visible=false
	hero.set("frozen",true)
	if lay!=null and not vale.smoke and not vale._capture_mode():
		await vale.get_tree().create_timer(1.6).timeout
	var ev=sim_sleep()
	if lay!=null:
		lay.queue_free()
	hero.position=wake
	hero.visible=true
	hero.set("frozen",false)
	sleeping=false
	vale._sync_world_modal()
	vale._on_new_day(ev)
	vale._say("Você dormiu até as 06:00.")
	vale._refresh_world_visuals(false)
	refresh()

func sim_sleep() -> Array:
	return vale.sim.sleep_until_morning()

func work_active() -> bool:
	return sleeping or camp().work!=null or not pending.is_empty()

func refresh() -> void:
	var c: Dictionary=camp()
	var fixed: bool=c.structures.cerca_horta.state=="reparada"
	for f in fences:
		var off: bool=f.garden and not fixed and broken(f.pos)
		f.node.visible=not off
		f.body.get_child(0).set_deferred("disabled",off)
	for id in ["galinheiro","deposito","celeiro","casa"]:
		if not vale.rooms.has(id):
			continue
		var vstate: String=Visuais.look_state(c,id)
		var col: Color=Visuais.tint(id,vstate)
		var spr_path: String=Visuais.sprite(id,vstate)
		if spr_path!="":
			_apply_state_sprite(id,spr_path)
		else:
			for n in vale.rooms[id].closed:
				n.modulate=col
	_refresh_dressing(c)
	var closed: bool=not c.doors.galinheiro and c.structures.galinheiro.state=="reparado"
	door_body.get_child(0).set_deferred("disabled",not closed)
	door_marker.visible=closed
	if vale.decor!=null and delivery_node!=null:
		delivery_node.modulate=Color(1,1,1) if c.delivered.is_empty() else Color(1.0,0.9,0.5)

## Visual states: each state of a building shows its own scene dressing (weeds, fallen beams, rocks, crates, lanterns, flowers),
## not only a tint. Nodes are rebuilt only when the effective state changes.
func _refresh_dressing(c: Dictionary) -> void:
	if vale.decor==null:
		return
	for b in vale.data.buildings:
		var id: String=str(b.id)
		if not c.structures.has(id):
			continue
		var st: String=Visuais.look_state(c,id)
		if dressing.has(id) and dressing[id].state==st:
			continue
		_clear_dressing(id)
		var e: Dictionary=Visuais.entry(id,st)
		var nodes: Array=[]
		for it in e.get("vestimenta",[]):
			nodes.append(_dress(str(it.tex),Vector2(float(b.x)+float(it.dx),float(b.y)+float(it.dy))))
		dressing[id]={"state":st,"nodes":nodes}
	# fence gaps: fallen rails lie in the gaps while the fence is broken
	var fs: String=Visuais.look_state(c,"cerca_horta")
	if not dressing.has("cerca_horta") or dressing.cerca_horta.state!=fs:
		_clear_dressing("cerca_horta")
		var nodes2: Array=[]
		for it in Visuais.entry("cerca_horta",fs).get("vestimenta_nos_vaos",[]):
			for gi in range(BROKEN_FENCES.size()):
				if it.has("vao") and int(it.vao)!=gi:
					continue          # a single gate at one gap, not at every gap
				nodes2.append(_dress(str(it.tex),BROKEN_FENCES[gi]+Vector2(float(it.dx),float(it.dy))))
		dressing["cerca_horta"]={"state":fs,"nodes":nodes2}

func _clear_dressing(id: String) -> void:
	if dressing.has(id):
		for n in dressing[id].nodes:
			if is_instance_valid(n):
				n.queue_free()
		dressing.erase(id)

func _dress(tex_name: String,pos: Vector2) -> Node2D:
	var n: Node2D=vale.decor._sprite(vale.actors,tex_name,pos.round())
	return n

# ------------------------------------------------------------------ contextual actions
## Escolhe o canteiro mais próximo, não o primeiro na ordem do JSON.
## Empates usam o índice menor para não depender da ordem de serialização do save.
static func nearest_plot(garden: Dictionary,p: Vector2,radius: float=34.0) -> int:
	var best: int=-1
	var best_d: float=radius*radius
	for k in garden:
		var pt: Array=garden[k]
		var d: float=p.distance_squared_to(Vector2(pt[0],pt[1]+6))
		var idx: int=int(k)
		if d<best_d or (best>=0 and is_equal_approx(d,best_d) and idx<best):
			best=idx
			best_d=d
	return best

func _near_plot() -> int:
	return nearest_plot(vale.data.garden,vale.hero.position)

func actions_here() -> Array:
	var out: Array=[]
	var sim=vale.sim
	var c: Dictionary=camp()
	var p: Vector2=vale.hero.position
	if c.work!=null:
		out.append({"label":"Cancelar obra","kind":"cancel_work"})
		return out
	for rid in vale.residents_near(p,38.0):
		out.append({"label":"Conversar com %s" % str(vale.resident_name(rid)),"kind":"talk","rid":rid})
		out.append({"label":vale.resident_service_label(rid),"kind":"service","rid":rid})
	var cow=vale.owned_cow_near(p,52.0)
	if cow!=null:
		var mp: Dictionary=c.get("milk",{"L":0.0})
		out.append({"label":"Ordenhar (%.1f L)" % float(mp.L),"kind":"milk"})
		if Campaign.qty(c,"feno")>=1.0:
			out.append({"label":"Feno na manjedoura (1 kg)","kind":"manger"})
	if p.distance_to(delivery_pos)<42:
		out.append({"label":"Receber entrega" if not c.delivered.is_empty() else "Caixa vazia","kind":"collect_delivered"})
	if vale.active_room=="galinheiro" or p.distance_to(door_mid)<40:
		if c.structures.galinheiro.state=="reparado":
			out.append({"label":"Fechar porta" if c.doors.galinheiro else "Abrir porta","kind":"door"})
			if vale.active_room=="galinheiro":
				out.append({"label":"Coletar ovos (%d)" % int(c.nest.eggs),"kind":"eggs"})
				if int(c.nest.eggs)>0 or int(c.get("brood",{}).get("eggs",0))>0:
					out.append({"label":"Chocar ovos" if int(c.get("brood",{}).get("eggs",0))==0 else "Choca em andamento","kind":"brood"})
	# The visible trough is outside the coop. Offer the action at that object,
	# so neither the player nor the birds can fill/eat through the coop wall.
	if vale.active_room=="" and PoultryCare.repaired(c) and p.distance_to(PoultryCare.feeding_point(c))<=28.0:
		out.append({"label":"Pôr ração (1 kg)","kind":"trough"})
	var plot=_near_plot()
	if plot>=0:
		var info=Campaign.crop_progress(sim.state,plot)
		if info.kind=="empty":
			for crop in ["lettuce","bean","carrot","tomato"]:
				out.append({"label":"Plantar %s" % Campaign.CROPS[crop].name,"kind":"plant","crop":crop,"index":plot})
		else:
			if info.kind=="ready":
				out.append({"label":"Colher","kind":"harvest","index":plot})
			out.append({"label":"Regar","kind":"water","index":plot})
	if vale._near_stream(p):
		out.append({"label":"Água","kind":"stream"})
		out.append({"label":"Pescar","kind":"fish"})
	var cell: int=Fauna.cell_at(p.x,p.y)
	if sim.state.farm.world.cells[cell].soil.get("woodC",0.0)*100.0>=0.4 and vale.active_room=="":
		out.append({"label":"Madeira","kind":"wood","index":cell})
	for id in ["galinheiro","deposito","cerca_horta"]:
		var pos: Vector2=_struct_pos(id)
		if p.distance_to(pos)<70 and c.structures[id].state!=Campaign.STRUCTS[id].get("to",""):
			var info2=Campaign.repair_info(c,id)
			out.append({"label":"Reformar %s (%.0f/%.0f)" % [info2.name,info2.have,info2.wood],"kind":"repair","id":id})
	# M18: melhorias da propriedade (ampliar galinheiro, despensa da casa), perto da estrutura correspondente
	for uid in Campaign.UPGRADES:
		var ud: Dictionary=Campaign.UPGRADES[uid]
		var upos: Vector2=_struct_pos(str(ud.req[0]))
		var near_u: bool=p.distance_to(upos)<70.0 or (str(ud.req[0])=="casa" and vale.active_room=="casa")
		var ui: Dictionary=Campaign.upgrade_info(c,uid)
		if near_u and not ui.done and ui.req_ok and c.work==null:
			out.append({"label":"Melhorar: %s (%.0f kg C, %d moedas)" % [ui.name,ui.wood,ui.money],"kind":"upgrade","id":uid})
	if vale.active_room=="casa":
		out.append({"label":"Dormir","kind":"sleep"})
	return out

func _struct_pos(id: String) -> Vector2:
	match id:
		"galinheiro":
			return coop_center
		"deposito":
			var poly: PackedVector2Array=vale.rooms.deposito.polygon
			var c=Vector2.ZERO
			for q in poly:
				c+=q
			return c/poly.size()
		"cerca_horta":
			return Vector2(915,482)
	return Vector2.INF

## Acoes de ferramenta (botao proprio) x acoes de contexto (botao de acao: conversar, porta, dormir, reformar...).
const TOOL_KINDS=["plant","harvest","water","wood","fish","milk","eggs","trough","manger"]
const TOOL_NAMES={"plant":["Enxada","Plantar"],"harvest":["Foice","Colher"],"water":["Regador","Regar"],"wood":["Machado","Cortar"],"fish":["Vara","Pescar"],"milk":["Balde","Ordenhar"],"eggs":["Cesto","Ovos"],"trough":["Cocho","Racao"],"manger":["Forcado","Feno"]}

# A seleção é por identidade da ação, não pelo índice de um canteiro.
# Preferência temporária da sessão; nenhuma alteração de schema do save.
var preferred_tool: String=""
const SEED_LABELS={"lettuce":"Alface","bean":"Feijão","carrot":"Cenoura","tomato":"Tomate"}

static func tool_key(a: Dictionary) -> String:
	var kind: String=str(a.get("kind",""))
	return kind+":"+str(a.get("crop","")) if kind=="plant" else kind

static func tool_options(acts: Array) -> Array:
	var out: Array=[]
	for a in acts:
		if str(a.get("kind","")) in TOOL_KINDS:
			out.append(a)
	return out

static func pick_tool(acts: Array,preferred: String="") -> Dictionary:
	var opts: Array=tool_options(acts)
	for a in opts:
		if tool_key(a)==preferred:
			return a
	return opts[0] if not opts.is_empty() else {}

static func next_tool(acts: Array,preferred: String="") -> Dictionary:
	var opts: Array=tool_options(acts)
	if opts.is_empty():
		return {}
	var current: String=tool_key(pick_tool(opts,preferred))
	for i in range(opts.size()):
		if tool_key(opts[i])==current:
			return opts[(i+1)%opts.size()]
	return opts[0]

func cycle_tool() -> Dictionary:
	var a: Dictionary=next_tool(actions_here(),preferred_tool)
	if not a.is_empty():
		preferred_tool=tool_key(a)
	return a

static func pick_primary(acts: Array) -> Dictionary:
	for a in acts:
		if not (str(a.kind) in TOOL_KINDS):
			return a
	return {}

func tool_action() -> Dictionary:
	return pick_tool(actions_here(),preferred_tool)

func primary_action() -> Dictionary:
	return pick_primary(actions_here())

func tool_names(a: Dictionary) -> Array:
	if str(a.get("kind",""))=="plant" and a.has("crop"):
		return ["Plantar",str(SEED_LABELS.get(str(a.crop),"Muda"))]
	return TOOL_NAMES.get(str(a.get("kind","")),["",""]) if not a.is_empty() else ["",""]

## PF-31: leitura do canteiro e da ferramenta sem alterar o estado.
static func plot_caption(info: Dictionary,seed: String,stock: float) -> String:
	match str(info.get("kind","empty")):
		"empty":
			return "Canteiro livre • %s: %d mudas" % [str(SEED_LABELS.get(seed,"Plantio")),floori(stock)]
		"ready":
			return "%s • Pronto para colher" % str(SEED_LABELS.get(str(info.get("crop","")),"Cultivo"))
		"frozen":
			return "%s • Aguarde o degelo" % str(SEED_LABELS.get(str(info.get("crop","")),"Cultivo"))
	return "%s • Crescimento %d%%" % [str(SEED_LABELS.get(str(info.get("crop","")),"Cultivo")),clampi(floori(float(info.get("progress",0.0))*100.0),0,99)]

func plot_feedback(a: Dictionary) -> String:
	if str(a.get("kind","")) not in ["plant","harvest","water"]:
		return ""
	var idx: int=int(a.get("index",-1))
	if idx<0:
		return ""
	var info: Dictionary=Campaign.crop_progress(vale.sim.state,idx)
	var seed: String=str(a.get("crop",""))
	var stock: float=0.0
	if Campaign.CROPS.has(seed):
		stock=Campaign.qty(camp(),str(Campaign.CROPS[seed].seed))
	return plot_caption(info,seed,stock)

func primary_label() -> String:
	var a: Dictionary=primary_action()
	return str(a.label) if not a.is_empty() else ""

func perform(a: Dictionary) -> void:
	# Animated actions: the clip starts now and the effect is applied at the contact instant (hoe hits soil before it changes).
	if sleeping or not pending.is_empty():
		return
	if str(a.kind)=="talk":
		vale.talk_to(str(a.rid))
		return
	if str(a.kind)=="service":
		vale.resident_service(str(a.rid))
		return
	if str(a.kind) in ["plant","harvest","wood","water","eggs","trough","fish"]:
		var info: Dictionary=_clip_info(str(a.kind))
		if not info.is_empty() and vale.hero.call("play_action",info.clip,info.dur):
			pending={"a":a,"t":0.0,"impact":float(info.impact)*float(info.dur),"dur":float(info.dur),"fired":false,"id":info.id}
			played_clips[info.id]=int(played_clips.get(info.id,0))+1
			return
	_perform_now(a)

func _clip_info(kind: String) -> Dictionary:
	var id: String=str(acoes.get("mapa_acao_cena",{}).get(kind,""))
	if id=="" or not acoes.get("acoes",{}).has(id):
		return {}
	var reg: Dictionary=acoes.acoes[id]
	var clip: String=str(reg.clip_novo) if vale.hero_mode()=="bases" else str(reg.clip_antigo)
	if (clip=="" or not vale.hero.call("has_action",clip)) and vale.hero_mode()=="bases":
		clip=str(reg.get("clip_reserva",""))        # the active body lacks the tool clip: generic pick-up instead (never another art style)
	if clip=="" or not vale.hero.call("has_action",clip):
		missing_clips[id]=int(missing_clips.get(id,0))+1
		return {}
	var dur: float=float(reg.duracao_s)*(Progress.minutes_mult(camp(),str(reg.habilidade)) if str(reg.habilidade)!="" else 1.0)
	return {"id":id,"clip":clip,"dur":dur,"impact":float(reg.get("impacto",0.55))}

func _perform_now(a: Dictionary) -> void:
	if str(a.kind) in ["door","collect_delivered"]:
		vale.sfx_for_action(str(a.kind))
	var sim=vale.sim
	var r: Dictionary={"ok":false,"message":""}
	match a.kind:
		"collect_delivered":
			r=sim.collect_delivered()
		"door":
			r=sim.toggle_door()
			if r.ok and not camp().doors.galinheiro:
				var outside=0
				for h in Fauna.alive_of(sim.state.fauna,"hen"):
					if not Geometry2D.is_point_in_polygon(Vector2(h.x,h.y),vale.rooms.galinheiro.polygon):
						outside+=1
				if outside>0:
					r.message+=" Há %d galinha(s) do lado de fora." % outside
		"trough":
			r=sim.fill_trough(1.0)
		"eggs":
			r=sim.collect_eggs()
		"brood":
			r=sim.brood()
		"fish":
			r=sim.fish()
		"milk":
			r=sim.milk_cow()
		"manger":
			r=sim.fill_manger(1.0)
		"plant":
			r=sim.plant_crop(int(a.index),a.crop)
		"harvest":
			r=sim.harvest_crop(int(a.index))
		"water":
			r=sim.water_crop(int(a.index))
		"stream":
			r=sim.collect_stream(vale.hero.position.y)
		"wood":
			r=sim.collect_wood(int(a.index))
		"upgrade":
			r=sim.upgrade(a.id)
		"repair":
			r=sim.repair(a.id)
			if r.ok:
				working=true
				vale.hero.set("frozen",true)
		"cancel_work":
			r=Campaign.cancel_work(sim.state)
			working=false
			vale.hero.set("frozen",false)
			vale._sync_world_modal()
		"sleep":
			_sleep_scene()
			return
		"eat":
			r=sim.eat(a.item,1.0)
		"drink":
			r=sim.drink()
	vale._say(r.message)
	vale._refresh_world_visuals(false)
	refresh()

## Plays the action clip of the ACTIVE art (new bodies: clip_novo; old art: clip_antigo). Without a clip the action
## still works; the pending count feeds the Diário. Skill level shortens the clip like it shortens the game minutes.
func _play_action(kind: String) -> void:
	var id: String=str(acoes.get("mapa_acao_cena",{}).get(kind,""))
	if id=="" or not acoes.get("acoes",{}).has(id):
		return
	var reg: Dictionary=acoes.acoes[id]
	var using_new: bool=vale.hero_mode()=="bases"
	var clip: String=str(reg.clip_novo) if using_new else str(reg.clip_antigo)
	var dur: float=float(reg.duracao_s)*Progress.minutes_mult(camp(),str(reg.habilidade)) if str(reg.habilidade)!="" else float(reg.duracao_s)
	if clip!="" and vale.hero.call("play_action",clip,dur):
		played_clips[id]=int(played_clips.get(id,0))+1
	else:
		missing_clips[id]=int(missing_clips.get(id,0))+1

## Called every frame while the game runs: advances the crew's work in accelerated time.
func process_work(delta: float) -> void:
	if not pending.is_empty():
		pending.t+=delta
		if not pending.fired and pending.t>=pending.impact:
			pending.fired=true
			vale.sfx_for_action(str(pending.a.kind))
			_perform_now(pending.a)
		if pending.t>=pending.dur:
			pending={}
	var c: Dictionary=camp()
	if c.work==null:
		if working:
			working=false
			vale.hero.set("frozen",false)
			refresh()
			vale._refresh_world_visuals(false)
		return
	working=true
	var ev: Array=vale.sim.advance(delta*40.0)
	for e in ev:
		vale._say(e)
	if c.work==null:
		working=false
		vale.hero.set("frozen",false)
		refresh()
		vale._refresh_world_visuals(false)
