extends SceneTree
## M06 appearance tests: godot --headless --path godot -s res://scripts/tests/appearance_tests.gd
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Appearance=preload("res://scripts/sim/appearance.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var failures: Array=[]

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func _init() -> void:
	var cat: Dictionary=Appearance.catalog()
	# 1. catalog: 3 male + 3 female bodies, six presets, unique stable ids, every reference resolves
	var bodies: Array=cat.corpos
	check(bodies.size()==6,"seis corpos")
	var masc=0
	var fem=0
	var ids={}
	for b in bodies:
		check(not ids.has(b.id),"id de corpo duplicado "+b.id)
		ids[b.id]=true
		if b.apresentacao=="masc":
			masc+=1
		else:
			fem+=1
		if b.get("arte")==null:
			check(not Appearance._find(bodies,str(b.get("substituto",""))).is_empty(),"substituto inválido de "+b.id)
	check(masc==3 and fem==3,"três masculinos e três femininos")
	check(cat.presets.size()==6,"seis presets")
	var distinct={}
	for pid in Appearance.preset_ids():
		var p: Dictionary=Appearance.from_preset(pid)
		var v: Dictionary=Appearance.validate(p)
		check(v.ok,"preset %s inválido: %s" % [pid,str(v.errors)])
		check(int(p.v)==Appearance.VERSION,"versão do perfil")
		distinct[str(p.body_id)+str(p.skin_palette_id)+str(p.hair_palette_id)+str(p.outfit.upper_color_id)]=true
	check(distinct.size()==6,"cada preset tem combinação própria de corpo/pele/cabelo/jaqueta")
	# 2. art body fallback is explicit and reversible
	check(Appearance.art_body(Appearance.from_preset("M2")).fallback==false,"M2 usa arte própria")
	var fb: Dictionary=Appearance.art_body(Appearance.from_preset("F1"))
	check(fb.fallback and fb.body=="fem_media" and fb.pending=="fem_esguia","F1 usa substituto declarado")
	# 3. migration and validation never fail
	var m0: Dictionary=Appearance.migrate(null)
	check(m0.preset_id=="M2" and m0.confirmed,"save antigo recebe a aparência atual")
	var bad: Dictionary=Appearance.from_preset("M3")
	bad.skin_palette_id="nao_existe"
	bad.outfit.upper_color_id="x"
	var vb: Dictionary=Appearance.validate(bad)
	check(not vb.ok and vb.errors.size()==2 and Appearance.validate(vb.profile).ok,"ids inválidos caem no valor do preset")
	# 4. appearance never touches the simulation
	var opts={"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}}
	var w1=S.make(opts)
	var w2=S.make(opts)
	w2.state.appearance=Appearance.from_preset("F3")
	w1.advance(3.0*1440.0)
	w2.advance(3.0*1440.0)
	var s1: Dictionary=w1.state.duplicate(true)
	var s2: Dictionary=w2.state.duplicate(true)
	s1.erase("appearance")
	s2.erase("appearance")
	check(var_to_bytes(s1).hex_encode()==var_to_bytes(s2).hex_encode(),"aparência não altera a simulação")
	# 5. save compatibility
	var raw=Save.encode(w2.state)
	var dec=Save.decode(raw)
	check(dec.has("state") and dec.state.get("appearance",{}).get("preset_id","")=="F3","aparência persiste no save")
	check(int(JSON.parse_string(raw).schema)==Save.CURRENT,"esquema do save inalterado")
	check(not w1.state.has("appearance"),"save sem chave de aparência")
	var dec2=Save.decode(Save.encode(w1.state))
	check(dec2.has("state"),"save sem aparência carrega")
	var prof: Dictionary=Appearance.ensure(dec2.state)
	check(prof.preset_id=="M2","aparência padrão atribuída ao carregar")
	# 6. recoloring on the animated PixelLab bodies: M2/F2 are the original art; other presets only change material pixels
	var ha=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_anim.json"))
	if ha is Dictionary:
		for pair in [["masc","M2","M3"],["fem","F2","F3"]]:
			var pack: Dictionary=ha.bodies[pair[0]]
			var mats: Dictionary=pack.materials
			check(Appearance.is_identity(Appearance.recolor_table(Appearance.from_preset(pair[1])),mats),"%s é a arte original do corpo %s (sem recolorir)" % [pair[1],pair[0]])
			var table3: Dictionary=Appearance.recolor_table(Appearance.from_preset(pair[2]))
			check(not Appearance.is_identity(table3,mats),"%s recolore" % pair[2])
			var changed_by_mat={}
			for fid in ["ha_%s_walk_south_00" % pair[0],"ha_%s_run_east_03" % pair[0],"ha_%s_walk_north_02" % pair[0],"ha_%s_run_west_05" % pair[0]]:
				var t=load("res://data/"+pack.images[fid])
				var m=load("res://data/"+pack.masks[fid])
				if not (t is Texture2D and m is Texture2D):
					check(false,"quadro/máscara ausente "+fid)
					continue
				var a: Image=t.get_image()
				a.convert(Image.FORMAT_RGBA8)
				var mk: Image=m.get_image()
				var b: Image=Appearance.recolor_image(a,mk,mats,table3)
				var alpha_ok=true
				var outline_ok=true
				for y in range(a.get_height()):
					for x in range(a.get_width()):
						var pa: Color=a.get_pixel(x,y)
						var pb: Color=b.get_pixel(x,y)
						if absf(pa.a-pb.a)>0.001:
							alpha_ok=false
						var id: int=int(round(mk.get_pixel(x,y).r*255.0/40.0))
						if id==0 and pa.a>0.5 and (absf(pa.r-pb.r)>0.002 or absf(pa.g-pb.g)>0.002):
							outline_ok=false
						if id>0 and pa.a>0.5:
							changed_by_mat[id]=changed_by_mat.get(id,0)+1
				check(alpha_ok,"alfa preservado em "+fid)
				check(outline_ok,"contorno intocado em "+fid)
			for id in range(1,7):
				check(changed_by_mat.get(id,0)>0,"%s: material %d sem pixels nos quadros testados" % [pair[0],id])
	else:
		check(false,"hero_anim.json ausente")
	# 7. new static bases (male/female): masks by colour => recoloring touches only material pixels, never alpha/outline
	var hb=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_bases.json"))
	if hb is Dictionary:
		for key in ["masc","fem"]:
			check(hb.bases.has(key),"base ausente: "+key)
			if not hb.bases.has(key):
				continue
			var bs: Dictionary=hb.bases[key]
			check(bs.materiais.size()==6,"seis materiais na base "+key)
			var tab: Dictionary=Appearance.recolor_table(Appearance.from_preset("M3" if key=="masc" else "F3"))
			for d in ["south","east","north","west"]:
				var t=load("res://data/"+bs.frames[d].file)
				var m=load("res://data/"+bs.mascaras[d])
				if not (t is Texture2D and m is Texture2D):
					check(false,"quadro/máscara ausente %s/%s" % [key,d])
					continue
				var a2: Image=t.get_image()
				a2.convert(Image.FORMAT_RGBA8)
				var mk2: Image=m.get_image()
				var b2: Image=Appearance.recolor_image(a2,mk2,bs.materiais,tab)
				var changed=0
				var nbad=0
				for y in range(a2.get_height()):
					for x in range(a2.get_width()):
						var p1: Color=a2.get_pixel(x,y)
						var p2: Color=b2.get_pixel(x,y)
						var id2: int=int(round(mk2.get_pixel(x,y).r*255.0/40.0))
						if absf(p1.a-p2.a)>0.001 or (id2==0 and p1.a>0.5 and (absf(p1.r-p2.r)>0.002 or absf(p1.g-p2.g)>0.002)):
							nbad+=1
						if id2>0 and p1.a>0.5 and (absf(p1.r-p2.r)>0.01 or absf(p1.g-p2.g)>0.01 or absf(p1.b-p2.b)>0.01):
							changed+=1
				check(nbad==0,"recolor altera alfa/contorno em %s/%s" % [key,d])
				check(changed>20,"recolor sem efeito em %s/%s" % [key,d])
	else:
		check(false,"hero_bases.json ausente")
	print("M06_APPEARANCE ",JSON.stringify({"failures":failures.size(),"presets":Appearance.preset_ids(),"corpos_com_arte":1,"corpos_pendentes":5}))
	if failures.is_empty():
		print("M06_APPEARANCE_OK")
	quit(0 if failures.is_empty() else 1)
