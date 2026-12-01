extends RefCounted
## M06 appearance profile of the protagonist (presentation only).
## Data-driven (design/appearance_catalog.json), versioned and migratable. Appearance never changes
## abilities, attributes, resistance, price, position, inventory or progress: it is stored apart in
## state.appearance and read only by the renderer. Recoloring uses per-frame material masks of the
## PixelLab base art (hero_pixellab.json: masks + materials), preserving the art's own shading.
const VERSION=1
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

static func from_preset(id: String) -> Dictionary:
	var p: Dictionary=_find(catalog().presets,id)
	if p.is_empty():
		p=_find(catalog().presets,str(catalog().padrao))
	return {"v":VERSION,"preset_id":p.id,"name":"","body_id":p.corpo,"presentation_id":str(_find(catalog().corpos,p.corpo).get("apresentacao","masc")),
		"skin_palette_id":p.pele,"hair_id":p.cabelo_estilo,"hair_palette_id":p.cabelo,"facial_hair_id":p.barba,
		"outfit":{"upper_id":"jaqueta_trabalho","upper_color_id":p.jaqueta,"shirt_color_id":p.camisa,"lower_id":"calca_reta","lower_color_id":p.calca,"shoes_id":"botas_couro","shoes_color_id":p.botas},
		"accessory_ids":p.acessorios.duplicate(),"confirmed":false}

static func default_profile() -> Dictionary:
	return from_preset(str(catalog().padrao))

## Old saves (no key / version 0) receive the default look; unknown ids fall back to the preset's; never fails.
static func migrate(p) -> Dictionary:
	if not p is Dictionary or int(p.get("v",0))<1:
		var d: Dictionary=default_profile()
		d.confirmed=true      # an existing run keeps its look; the player may still change it optionally
		return d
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
	var o: Dictionary=p.get("outfit",{}) if p.get("outfit") is Dictionary else {}
	for pair in [["upper_color_id","jaqueta"],["shirt_color_id","camisa"],["lower_color_id","calca"],["shoes_color_id","botas"]]:
		if _find(pal[pair[1]],str(o.get(pair[0],""))).is_empty():
			errors.append("outfit."+pair[0])
		else:
			out.outfit[pair[0]]=o[pair[0]]
	return {"ok":errors.is_empty(),"errors":errors,"profile":out}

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

## material name -> target Color
static func recolor_table(p: Dictionary) -> Dictionary:
	var pal: Dictionary=catalog().paletas
	var o: Dictionary=p.outfit
	return {"pele":_color(pal.pele,str(p.skin_palette_id)),"cabelo":_color(pal.cabelo,str(p.hair_palette_id)),"jaqueta":_color(pal.jaqueta,str(o.upper_color_id)),
		"camisa":_color(pal.camisa,str(o.shirt_color_id)),"calca":_color(pal.calca,str(o.lower_color_id)),"botas":_color(pal.botas,str(o.shoes_color_id))}

## True when every target equals the art's own base color (no recoloring needed).
static func is_identity(table: Dictionary,materials: Dictionary) -> bool:
	for m in table:
		var b: Array=materials[m].base
		var c: Color=table[m]
		if absf(c.r8-b[0])>3 or absf(c.g8-b[1])>3 or absf(c.b8-b[2])>3:
			return false
	return true

static func recolor_image(img: Image,mask: Image,materials: Dictionary,table: Dictionary) -> Image:
	var out: Image=img.duplicate()
	if out.get_format()!=Image.FORMAT_RGBA8:
		out.convert(Image.FORMAT_RGBA8)
	var by_id: Dictionary={}
	for name in materials:
		by_id[int(materials[name].id)]={"name":name,"lum":maxf(float(materials[name].lum),1.0)/255.0}
	for y in range(out.get_height()):
		for x in range(out.get_width()):
			var px: Color=out.get_pixel(x,y)
			if px.a<0.5:
				continue
			var id: int=int(round(mask.get_pixel(x,y).r*255.0/40.0))
			if id<=0 or not by_id.has(id):
				continue
			var info: Dictionary=by_id[id]
			var lum: float=0.299*px.r+0.587*px.g+0.114*px.b
			var ratio: float=lum/info.lum
			var t: Color=table[info.name]
			out.set_pixel(x,y,Color(clampf(t.r*ratio,0.0,1.0),clampf(t.g*ratio,0.0,1.0),clampf(t.b*ratio,0.0,1.0),px.a))
	return out

static func describe(p: Dictionary) -> String:
	var c: Dictionary=catalog()
	var body: Dictionary=_find(c.corpos,str(p.body_id))
	var pal: Dictionary=c.paletas
	var o: Dictionary=p.outfit
	return "%s | pele %s | cabelo %s | jaqueta %s | camisa %s | calça %s | botas %s" % [str(body.get("rotulo","?")),str(_find(pal.pele,str(p.skin_palette_id)).get("nome","?")),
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
