extends SceneTree
## M06 appearance tests: godot --headless --path godot -s res://scripts/tests/appearance_tests.gd
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const Appearance=preload("res://scripts/sim/appearance.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var failures: Array=[]
var notes_hat: Dictionary={}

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
	var cat_f1: Dictionary=Appearance._find(Appearance.catalog().corpos,"fem_esguia")
	var arte_f1=cat_f1.get("arte")
	check(arte_f1!=null and not fb.fallback and fb.body=="fem_esguia","M18: F1 tem corpo proprio (fem_esguia), sem substituto")
	cat_f1["arte"]=null                         # FIXTURE negativa: se o corpo perdesse a arte, o substituto declarado volta e o preset some das opcoes
	cat_f1["substituto"]="fem_media"
	var fb2: Dictionary=Appearance.art_body(Appearance.from_preset("F1"))
	check(fb2.fallback and fb2.body=="fem_media" and fb2.pending=="fem_esguia" and not Appearance.preset_disponivel("F1"),"NEGATIVO: sem arte, F1 volta ao substituto declarado e fica indisponivel")
	cat_f1["arte"]=arte_f1
	cat_f1.erase("substituto")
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
	check(w1.state.has("appearance") and not w1.state.appearance.confirmed and w1.state.appearance.conjunto_id=="fazendeiro" and w1.state.appearance.hat_id=="palha","partida nova nasce fazendeiro e ainda não confirmada")
	w1.state.erase("appearance")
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
	# 8. farmer conjuntos, fabrics, equippable hats (anchoring on every frame), v1 -> v2 migration
	for cj in cat.conjuntos:
		var pf: Dictionary=Appearance.from_preset("M2",cj.id)
		check(Appearance.validate(pf).ok,"conjunto %s válido" % cj.id)
		check(Appearance.conjunto(cj.id).status in ["gerado","parcial"],"conjunto %s com status" % cj.id)
	var farm: Dictionary=Appearance.from_preset("F2","fazendeiro")
	check(farm.hat_id=="palha" and farm.outfit.upper_id=="camisa_xadrez" and farm.outfit.lower_id=="jardineira_jeans" and farm.presentation_id=="fem","fazendeira: chapéu de palha + camisa xadrez + jardineira jeans")
	var tfarm: Dictionary=Appearance.recolor_table(farm)
	check(tfarm.jaqueta is Dictionary and tfarm.jaqueta.fabric=="xadrez" and tfarm.calca.fabric=="jeans" and tfarm.camisa.fabric=="jeans","tecidos aplicados por material")
	check(Appearance.default_profile().conjunto_id=="fazendeiro","padrão de uma partida nova é o fazendeiro tradicional")
	var v1: Dictionary=Appearance.from_preset("M3","original")
	v1.v=1
	v1.erase("hat_id")
	v1.erase("conjunto_id")
	var mig: Dictionary=Appearance.migrate(v1)
	check(mig.v==Appearance.VERSION and mig.hat_id=="nenhum" and mig.conjunto_id=="original" and mig.outfit.upper_id=="jaqueta_trabalho","perfil v1 migra sem mudar o visual")
	var hl=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_layers.json"))
	var hha=JSON.parse_string(FileAccess.get_file_as_string("res://data/hero_anim.json"))
	for h in cat.chapeus:
		if h.status=="gerado" and h.has("camada"):
			check(hl.hats.has(h.camada),"chapéu %s sem camada de arte" % h.id)
	var hat_frames=0
	var worst_off=0.0
	for hid in ["straw","feltro","cap"]:
		for sex in ["masc","fem"]:
			var body: Dictionary=hha.bodies[sex]
			var hdef: Dictionary=hl.hats[hid]
			for act in body.atlas:
				for d in body.atlas[act]:
					var vk: String={"down":"south","right":"east","up":"north","left":"west"}[d]
					check(hdef.sprites.has(vk),"chapéu %s sem vista %s" % [hid,vk])
					for f in body.atlas[act][d]:
						check(hdef.pos[sex].has(f.id),"chapéu %s sem posição em %s" % [hid,f.id])
						if not hdef.pos[sex].has(f.id):
							continue
						hat_frames+=1
						var mk=load("res://data/"+body.masks[f.id]).get_image()
						var minx=999
						var maxx=-1
						var miny=999
						var maxy=-1
						for y in range(mk.get_height()):
							for x in range(mk.get_width()):
								if int(round(mk.get_pixel(x,y).r*255.0/40.0))==2:
									minx=mini(minx,x)
									maxx=maxi(maxx,x)
									miny=mini(miny,y)
									maxy=maxi(maxy,y)
						if maxx<0:
							continue
						var sp: Dictionary=hdef.sprites[vk]
						var hx: float=float(f.ax)+float(hdef.pos[sex][f.id][0])
						var hy: float=float(f.ay)+float(hdef.pos[sex][f.id][1])
						var cx: float=hx+float(sp.w)/2.0
						var off: float=absf(cx-(minx+maxx)/2.0)
						worst_off=maxf(worst_off,off)
						check(off<=7.0,"chapéu %s/%s %s: desalinhado %.1f px da cabeça" % [hid,sex,f.id,off])
						check(hy<=float(miny)+1.0 and hy+float(sp.h)>=float(miny)+3.0,"chapéu %s/%s %s: flutua (topo %.1f, cabelo %d..%d)" % [hid,sex,f.id,hy,miny,maxy])
	notes_hat={"quadros_verificados":hat_frames,"pior_desalinho_px":snappedf(worst_off,0.1)}
	# 9. hairstyle layers (head replacement): coverage of the body's own hair on every frame, clearing, compatibility, save round trip
	var hair_notes: Dictionary={"estilos":0,"quadros":0,"pior_cobertura":1.0}
	var ValeScript=load("res://scripts/vale.gd")
	for e in cat.estilos_cabelo:
		if e.status!="gerado" or not e.has("camada"):
			continue
		hair_notes.estilos+=1
		check(hl.has("hair") and hl.hair.has(e.camada),"estilo %s sem camada de arte" % e.id)
		if not (hl.has("hair") and hl.hair.has(e.camada)):
			continue
		var hd: Dictionary=hl.hair[e.camada]
		var pm: Dictionary=Appearance.from_preset("M1","original")
		pm.hair_id=e.id
		check(Appearance.validate(pm).ok and Appearance.validate(pm).profile.hair_id==e.id,"perfil masculino aceita %s e salva/carrega" % e.id)
		check(not Appearance.hair_layer_def(pm).is_empty(),"definição de camada de %s" % e.id)
		var pf2: Dictionary=Appearance.from_preset("F1","original")
		pf2.hair_id=e.id
		var vf: Dictionary=Appearance.validate(pf2)
		check(not vf.ok and vf.profile.hair_id!=e.id and Appearance.hair_layer_def(pf2).is_empty(),"estilo %s é recusado no corpo feminino sem corromper o perfil" % e.id)
		var bodym: Dictionary=hha.bodies["masc"]
		for act in bodym.atlas:
			for d in bodym.atlas[act]:
				var vk2: String={"down":"south","right":"east","up":"north","left":"west"}[d]
				check(hd.sprites.has(vk2),"estilo %s sem vista %s" % [e.id,vk2])
				for f in bodym.atlas[act][d]:
					check(hd.pos["masc"].has(f.id),"estilo %s sem posição em %s" % [e.id,f.id])
					if not hd.pos["masc"].has(f.id) or not hd.sprites.has(vk2):
						continue
					var mimg: Image=load("res://data/"+bodym.masks[f.id]).get_image()
					var bimg: Image=load("res://data/"+bodym.images[f.id]).get_image()
					var total=0
					for y in range(mimg.get_height()):
						for x in range(mimg.get_width()):
							if int(round(mimg.get_pixel(x,y).r*255.0/40.0))==2 and bimg.get_pixel(x,y).a>0.5:
								total+=1
					var sp2: Dictionary=hd.sprites[vk2]
					var tex2: Texture2D=load("res://data/"+sp2.file)
					var layer_pack: Dictionary={"tex":{vk2:tex2},"pos":{f.id:Vector2(hd.pos["masc"][f.id][0],hd.pos["masc"][f.id][1])}}
					var fm: Dictionary={"id":f.id,"view":vk2,"ax":float(f.ax),"ay":float(f.ay),"w":int(f.w),"mirror":bool(f.mirror)}
					var cleared: Image=bimg.duplicate()
					ValeScript.clear_head(cleared,mimg,fm,layer_pack)
					var left=0
					for y in range(mimg.get_height()):
						for x in range(mimg.get_width()):
							if int(round(mimg.get_pixel(x,y).r*255.0/40.0))==2 and cleared.get_pixel(x,y).a>0.5:
								left+=1
					hair_notes.quadros+=1
					var cov: float=1.0 if total==0 else 1.0-float(left)/float(total)
					hair_notes.pior_cobertura=minf(hair_notes.pior_cobertura,cov)
					check(cov>=0.9,"estilo %s %s: cabelo original ainda visível (%d de %d px)" % [e.id,f.id,left,total])
					# the rest of the body must survive: only the head rectangle (plus stray hair pixels) may disappear
					var opaque_b=0
					var opaque_c=0
					for y in range(bimg.get_height()):
						for x in range(bimg.get_width()):
							if bimg.get_pixel(x,y).a>0.5:
								opaque_b+=1
								if cleared.get_pixel(x,y).a>0.5:
									opaque_c+=1
					check(opaque_b-opaque_c<=tex2.get_width()*tex2.get_height()+40,"estilo %s %s: limpeza removeu corpo demais (%d -> %d)" % [e.id,f.id,opaque_b,opaque_c])
	notes_hat["cabelos"]=hair_notes
	# PF-09: opção de corpo oferecida ao jogador só com arte própria; sem arte = indisponível (positivo e negativo)
	var oferecidos: int=0
	for pid in Appearance.preset_ids():
		if Appearance.preset_disponivel(str(pid)):
			oferecidos+=1
			check(not Appearance.art_body(Appearance.from_preset(str(pid))).fallback,"preset %s oferecido não pode depender de corpo substituto" % pid)
		else:
			check(Appearance.art_body(Appearance.from_preset(str(pid))).fallback,"preset %s indisponível tem que ser mesmo um corpo sem arte" % pid)
	check(oferecidos==6 and Appearance.preset_disponivel("M1") and Appearance.preset_disponivel("M2") and Appearance.preset_disponivel("M3") and Appearance.preset_disponivel("F1") and Appearance.preset_disponivel("F2") and Appearance.preset_disponivel("F3"),"pelo menos os corpos com arte (M2, F2, M3 robusto M18) estão disponíveis (%d)" % oferecidos)
	check(Appearance.art_body(Appearance.from_preset("M3")).body=="masc_robusto" and not Appearance.art_body(Appearance.from_preset("M3")).fallback,"M3 usa o corpo próprio masc_robusto (arte gerada, sem substituto)")
	check(not Appearance.preset_disponivel("inexistente") and not Appearance.preset_disponivel(""),"NEGATIVO: id inexistente/vazio NÃO é opção final")
	notes_hat["presets_oferecidos"]=oferecidos
	print("M06_APPEARANCE ",JSON.stringify({"failures":failures.size(),"chapeus":notes_hat,"presets":Appearance.preset_ids(),"corpos_com_arte":6,"corpos_pendentes":0}))
	if failures.is_empty():
		print("M06_APPEARANCE_OK")
	quit(0 if failures.is_empty() else 1)
