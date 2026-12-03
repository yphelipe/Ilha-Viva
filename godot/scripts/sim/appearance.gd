extends RefCounted
## M06 appearance profile of the protagonist (presentation only).
## Data-driven (design/appearance_catalog.json), versioned and migratable. Appearance never changes
## abilities, attributes, resistance, price, position, inventory or progress: it is stored apart in
## state.appearance and read only by the renderer. Recoloring uses per-frame material masks of the
## PixelLab base art (hero_pixellab.json: masks + materials), preserving the art's own shading.
const VERSION=2
const CATALOG_PATH="res://design/appearance_catalog.json"
const MATERIAL_KEYS={"pele":"pele","cabelo":"cabelo","jaqueta":"jaqueta","camisa":"camisa","calca":"calca","botas":"botas"}
static var _cat: Dictionary={}

static func catalog() -> Dictionary:
	if _cat.is_empty():
		var p=JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
		_cat=p if p is Dictionary else {"corpos":[],"presets":[],"paletas":{},"padrao":"M2"}
	return _cat

static func _find(list: Array,id: String) -> Dictionary:
	for e in list:
		if str(e.get("id",""))==id:
			return e
	return {}

static func preset_ids() -> Array:
	var out: Array=[]
	for p in catalog().presets:
		out.append(p.id)
	return out

## Preset oferecido como opção final só se o corpo dele tem arte própria (sem substituto): o fallback de corpo-base parecia opção funcional e era o mesmo corpo com outras cores (feedback do usuário, PF-09).
static func preset_disponivel(id: String) -> bool:
	for p in catalog().presets:
		if str(p.id)==id:
			var b: Dictionary=_find(catalog().corpos,str(p.corpo))
			return not b.is_empty() and b.get("arte")!=null
	return false

static func preset_rotulo(id: String) -> String:
	for p in catalog().presets:
		if str(p.id)==id:
			return str(p.get("rotulo",id))
	return id

static func conjunto(id: String) -> Dictionary:
	var c: Dictionary=_find(catalog().get("conjuntos",[]),id)
	return c

## preset = body model + original colors; conjunto = outfit set + hat (default: the traditional farmer). The six presets
## keep their body/skin/hair; the conjunto decides the clothes, so "original" reproduces the base art exactly.
static func from_preset(id: String,conj: String="original") -> Dictionary:
	var p: Dictionary=_find(catalog().presets,id)
	if p.is_empty():
		p=_find(catalog().presets,str(catalog().padrao))
	var prof: Dictionary={"v":VERSION,"preset_id":p.id,"name":"","body_id":p.corpo,"presentation_id":str(_find(catalog().corpos,p.corpo).get("apresentacao","masc")),
		"skin_palette_id":p.pele,"hair_id":p.cabelo_estilo,"hair_palette_id":p.cabelo,"facial_hair_id":p.barba,
		"outfit":{"upper_id":"jaqueta_trabalho","upper_color_id":p.jaqueta,"shirt_color_id":p.camisa,"lower_id":"calca_reta","lower_color_id":p.calca,"shoes_id":"botas_couro","shoes_color_id":p.botas},
		"accessory_ids":p.acessorios.duplicate(),"hat_id":"nenhum","conjunto_id":"original","confirmed":false}
	apply_conjunto(prof,conj)
	return prof

static func apply_conjunto(prof: Dictionary,conj: String) -> void:
	var c: Dictionary=conjunto(conj)
	if c.is_empty():
		return
	prof.conjunto_id=conj
	prof.outfit.upper_id=c.upper
	prof.outfit.lower_id=c.lower
	prof.hat_id=str(c.get("hat","nenhum"))
	if c.has("upper_color"):
		prof.outfit.upper_color_id=c.upper_color
	if c.has("lower_color"):
		prof.outfit.lower_color_id=c.lower_color
	if c.has("shirt_color"):
		prof.outfit.shirt_color_id=c.shirt_color
	if c.has("shoes_color"):
		prof.outfit.shoes_color_id=c.shoes_color

static func default_profile() -> Dictionary:
	return from_preset(str(catalog().padrao),str(catalog().get("padrao_conjunto","fazendeiro")))

## Old saves (no key / version 0) receive the default look; unknown ids fall back to the preset's; never fails.
static func migrate(p) -> Dictionary:
	if not p is Dictionary or int(p.get("v",0))<1:
		var d: Dictionary=from_preset(str(catalog().padrao),"original")   # an existing run keeps the look it had
		d.confirmed=true
		return d
	if int(p.get("v",0))<2:
		var q: Dictionary=p.duplicate(true)
		q["hat_id"]=str(q.get("hat_id","nenhum"))
		q["conjunto_id"]=str(q.get("conjunto_id","original"))
		q.v=VERSION
		return validate(q).profile
	return validate(p).profile

## Returns {ok, errors:[], profile:fixed}. Invalid ids are replaced by the preset's value (reversible fallback).
static func validate(p: Dictionary) -> Dictionary:
	var errors: Array=[]
	var base: Dictionary=from_preset(str(p.get("preset_id",catalog().padrao)))
	var out: Dictionary=base.duplicate(true)
	out.name=str(p.get("name","")).left(24)
	out.confirmed=bool(p.get("confirmed",false))
	if _find(catalog().corpos,str(p.get("body_id",""))).is_empty():
		errors.append("body_id")
	else:
		out.body_id=p.body_id
		out.presentation_id=str(_find(catalog().corpos,p.body_id).apresentacao)
	var pal: Dictionary=catalog().paletas
	for pair in [["skin_palette_id","pele"],["hair_palette_id","cabelo"]]:
		if _find(pal[pair[1]],str(p.get(pair[0],""))).is_empty():
			errors.append(pair[0])
		else:
			out[pair[0]]=p[pair[0]]
	var hs: Dictionary=_find(catalog().get("estilos_cabelo",[]),str(p.get("hair_id","cabelo_base")))
	if hs.is_empty() or not hair_fits(hs,str(out.presentation_id)):
		if p.has("hair_id") and str(p.hair_id)!=str(out.hair_id):
			errors.append("hair_id")
	else:
		out.hair_id=hs.id
	var hat: String=str(p.get("hat_id","nenhum"))
	if _find(catalog().get("chapeus",[]),hat).is_empty():
		errors.append("hat_id")
	else:
		out.hat_id=hat
	var cj_id: String=str(p.get("conjunto_id","original"))
	if cj_id=="personalizado" or not conjunto(cj_id).is_empty():
		out.conjunto_id=cj_id
	var o: Dictionary=p.get("outfit",{}) if p.get("outfit") is Dictionary else {}
	for pair in [["upper_id","superior"],["lower_id","inferior"]]:
		var rid: String=str(o.get(pair[0],""))
		if _find(catalog().get("roupas",{}).get(pair[1],[]),rid).is_empty():
			errors.append("outfit."+pair[0])
		else:
			out.outfit[pair[0]]=rid
	for pair in [["upper_color_id","jaqueta"],["shirt_color_id","camisa"],["lower_color_id","calca"],["shoes_color_id","botas"]]:
		if _find(pal[pair[1]],str(o.get(pair[0],""))).is_empty():
			errors.append("outfit."+pair[0])
		else:
			out.outfit[pair[0]]=o[pair[0]]
	return {"ok":errors.is_empty(),"errors":errors,"profile":out}

## A hairstyle fits a presentation when its sex tag is "ambos" or equals it ("masc"/"fem").
static func hair_fits(def: Dictionary,presentation: String) -> bool:
	var s: String=str(def.get("sexo","ambos"))
	return s=="ambos" or s==presentation

## Catalog entry of the equipped hairstyle when it has generated layer art for this presentation; {} otherwise (base art's own hair).
static func hair_layer_def(p: Dictionary) -> Dictionary:
	var d: Dictionary=_find(catalog().get("estilos_cabelo",[]),str(p.get("hair_id","cabelo_base")))
	if d.is_empty() or not d.has("camada") or str(d.get("status",""))!="gerado" or not hair_fits(d,str(p.get("presentation_id","masc"))):
		return {}
	return d

## Styles that can be chosen in the editor for a presentation (id, rotulo, status).
static func hair_options(presentation: String) -> Array:
	var out: Array=[]
	for d in catalog().get("estilos_cabelo",[]):
		if hair_fits(d,presentation):
			out.append(d)
	return out

## The art body used to draw: bodies without generated art fall back to their declared substitute.
static func art_body(p: Dictionary) -> Dictionary:
	var b: Dictionary=_find(catalog().corpos,str(p.body_id))
	if b.is_empty() or b.get("arte")==null:
		var sub: String=str(b.get("substituto","masc_medio"))
		return {"body":sub,"fallback":true,"pending":str(p.body_id)}
	return {"body":str(p.body_id),"fallback":false,"pending":""}

static func _color(list: Array,id: String) -> Color:
	var e: Dictionary=_find(list,id)
	if e.is_empty():
		return Color.WHITE
	return Color8(int(e.rgb[0]),int(e.rgb[1]),int(e.rgb[2]))

static func _roupa(kind: String,id: String) -> Dictionary:
	return _find(catalog().get("roupas",{}).get(kind,[]),id)

## material name -> target Color, or {"fabric":id} when the garment uses a PixelLab fabric (plaid, denim).
static func recolor_table(p: Dictionary) -> Dictionary:
	var pal: Dictionary=catalog().paletas
	var o: Dictionary=p.outfit
	var up: Dictionary=_roupa("superior",str(o.get("upper_id","jaqueta_trabalho")))
	var lo: Dictionary=_roupa("inferior",str(o.get("lower_id","calca_reta")))
	var t: Dictionary={"pele":_color(pal.pele,str(p.skin_palette_id)),"cabelo":_color(pal.cabelo,str(p.hair_palette_id)),"jaqueta":_color(pal.jaqueta,str(o.upper_color_id)),
		"camisa":_color(pal.camisa,str(o.shirt_color_id)),"calca":_color(pal.calca,str(o.lower_color_id)),"botas":_color(pal.botas,str(o.shoes_color_id))}
	if up.has("tecido"):
		t.jaqueta={"fabric":str(up.tecido)}
	if lo.has("tecido"):
		t.calca={"fabric":str(lo.tecido)}
	if lo.has("peito"):
		t.camisa={"fabric":str(lo.peito)}
	return t

## True when every target equals the art's own base color (no recoloring needed).
static func is_identity(table: Dictionary,materials: Dictionary) -> bool:
	for m in table:
		if not materials.has(m):
			continue          # corpo sem esse material (ex.: masc_robusto sem camisa visivel): nada a recolorir
		if table[m] is Dictionary:
			return false
		var b: Array=materials[m].base
		var c: Color=table[m]
		if absf(c.r8-b[0])>3 or absf(c.g8-b[1])>3 or absf(c.b8-b[2])>3:
			return false
	return true

const FAB_STEP=1.5   # texel step: a 32 px swatch repeats every ~21 px, a check reads at figure scale
static var _fab_mean: Dictionary={}

static func fabric_contrast(id: String) -> float:
	for f in catalog().get("tecidos",[]):
		if f.id==id:
			return float(f.get("contraste",1.0))
	return 1.0

static func _fabric_mean(img: Image,id: String) -> Color:
	if not _fab_mean.has(id):
		var r=0.0
		var g=0.0
		var b=0.0
		var n=img.get_width()*img.get_height()
		for y in range(img.get_height()):
			for x in range(img.get_width()):
				var c: Color=img.get_pixel(x,y)
				r+=c.r
				g+=c.g
				b+=c.b
		_fab_mean[id]=Color(r/n,g/n,b/n)
	return _fab_mean[id]

## M18 lote 3 (IV-20): recolor limpo. (1) pixels sem máscara são o contorno seletivo da arte e ficam INTOCADOS (contrato de appearance_tests); (2) o contorno escuro de cada material
## (razão de luminância baixa) mantém o tom escuro do próprio material em vez de receber o xadrez; (3) tecido amostrado em blocos inteiros 2x2 (xadrez legível na escala
## do personagem, sem passo fracionário) e sombreamento em 4 degraus (sem ruído por pixel).
const LIM_CONTORNO=0.40   # abaixo disto (luminância relativa ao material) o pixel mascarado é contorno/sombra funda e não é recolorido
const FAB_BLOCK=2   # passo inteiro de texel: um quadro de 32 px repete a cada 16 px do personagem
static func _degrau(r: float) -> float:
	return roundf(clampf(r,0.55,1.35)*6.0)/6.0          # 6 degraus de sombreamento mantendo a média de luminância

static func recolor_image(img: Image,mask: Image,materials: Dictionary,table: Dictionary,fabrics: Dictionary={}) -> Image:
	var out: Image=img.duplicate()
	if out.get_format()!=Image.FORMAT_RGBA8:
		out.convert(Image.FORMAT_RGBA8)
	var by_id: Dictionary={}
	for name in materials:
		by_id[int(materials[name].id)]={"name":name,"lum":maxf(float(materials[name].lum),1.0)/255.0}
	var w: int=out.get_width()
	var h: int=out.get_height()
	var ids: PackedInt32Array=PackedInt32Array()
	ids.resize(w*h)
	for y in range(h):
		for x in range(w):
			var mid: int=0
			if out.get_pixel(x,y).a>=0.5:
				mid=int(round(mask.get_pixel(x,y).r*255.0/40.0))
				if not by_id.has(mid):
					mid=0
			ids[y*w+x]=mid
	for y in range(h):
		for x in range(w):
			var px: Color=out.get_pixel(x,y)
			if px.a<0.5:
				continue
			var id: int=ids[y*w+x]
			if id<=0:
				continue
			var info: Dictionary=by_id[id]
			var lum: float=0.299*px.r+0.587*px.g+0.114*px.b
			var ratio: float=lum/info.lum
			if ratio<LIM_CONTORNO:
				continue      # contorno/sombra funda do material: arte original intocada (IV-20, pente-fino PF-02)
			var t=table[info.name]
			if t is Dictionary:
				var fab=fabrics.get(t.fabric)
				if fab is Image:
					var mean: Color=_fabric_mean(fab,str(t.fabric))
					var raw: Color=fab.get_pixel((x*FAB_BLOCK)%fab.get_width(),(y*FAB_BLOCK)%fab.get_height())
					var k: float=float(fabric_contrast(str(t.fabric)))*0.8      # xadrez menos duro na escala do personagem
					var c: Color=Color(mean.r+(raw.r-mean.r)*k,mean.g+(raw.g-mean.g)*k,mean.b+(raw.b-mean.b)*k)
					var r2: float=_degrau(ratio)
					out.set_pixel(x,y,Color(clampf(c.r*r2,0.0,1.0),clampf(c.g*r2,0.0,1.0),clampf(c.b*r2,0.0,1.0),px.a))
				continue
			out.set_pixel(x,y,Color(clampf(t.r*ratio,0.0,1.0),clampf(t.g*ratio,0.0,1.0),clampf(t.b*ratio,0.0,1.0),px.a))
	return out

static func describe(p: Dictionary) -> String:
	var c: Dictionary=catalog()
	var body: Dictionary=_find(c.corpos,str(p.body_id))
	var pal: Dictionary=c.paletas
	var o: Dictionary=p.outfit
	var cj: Dictionary=conjunto(str(p.get("conjunto_id","original")))
	var hat: Dictionary=_find(c.get("chapeus",[]),str(p.get("hat_id","nenhum")))
	return "%s | conjunto %s | chapéu %s | pele %s | cabelo %s | jaqueta %s | camisa %s | calça %s | botas %s" % [str(body.get("rotulo","?")),str(cj.get("rotulo","personalizado")),str(hat.get("rotulo","?")),str(_find(pal.pele,str(p.skin_palette_id)).get("nome","?")),
		str(_find(pal.cabelo,str(p.hair_palette_id)).get("nome","?")),str(_find(pal.jaqueta,str(o.upper_color_id)).get("nome","?")),str(_find(pal.camisa,str(o.shirt_color_id)).get("nome","?")),
		str(_find(pal.calca,str(o.lower_color_id)).get("nome","?")),str(_find(pal.botas,str(o.shoes_color_id)).get("nome","?"))]

## Next/previous id in a palette (used by the Android editor buttons).
static func cycle(kind: String,current: String,step: int) -> String:
	var list: Array=catalog().paletas[kind]
	var idx: int=0
	for i in range(list.size()):
		if list[i].id==current:
			idx=i
	return str(list[posmod(idx+step,list.size())].id)

static func ensure(state: Dictionary) -> Dictionary:
	if not state.has("appearance") or not state.appearance is Dictionary or int(state.appearance.get("v",0))<1:
		state.appearance=migrate(state.get("appearance"))
	return state.appearance
