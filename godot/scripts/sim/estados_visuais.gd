extends RefCounted
## M07 visual-state registry of the buildings (design/estados_visuais_m06.json): which state each structure is shown in
## (including derived states such as the improved house) and which scene dressing + tint belongs to it. Pure data, testable headless.
const PATH="res://design/estados_visuais_m06.json"
static var _reg: Dictionary={}

static func reg() -> Dictionary:
	if _reg.is_empty() and FileAccess.file_exists(PATH):
		var d=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			_reg=d
	return _reg

static func entry(id: String,state: String) -> Dictionary:
	return reg().get("estruturas",{}).get(id,{}).get(state,{})

## Effective visual state: the simulation state, or a derived one when its conditions hold (e.g. house "melhorada").
static func look_state(c: Dictionary,id: String) -> String:
	var base: String=str(c.structures[id].state)
	var der: Dictionary=reg().get("estados_derivados",{}).get(id,{})
	for k in der:
		var ok: bool=true
		for cond in der[k].quando:
			var p: PackedStringArray=str(cond).split(":")
			if not c.structures.has(p[0]) or str(c.structures[p[0]].state)!=p[1]:
				ok=false
		if ok:
			return str(k)
	return base

## PixelLab sprite for a state (single-sprite buildings), "" when the state still uses the original art + dressing.
static func sprite(id: String,state: String) -> String:
	return str(entry(id,state).get("sprite",""))

static func tint(id: String,state: String) -> Color:
	var t=entry(id,state).get("tint")
	if t is Array:
		return Color(float(t[0]),float(t[1]),float(t[2]))
	return Color(1,1,1)

## Validation: every state of the campaign has an entry, textures exist, states differ by more than tint.
static func validate(structs: Dictionary,tex_names: Array) -> Array:
	var errs: Array=[]
	var r: Dictionary=reg().get("estruturas",{})
	for id in structs:
		if not r.has(id):
			errs.append("estrutura sem estados visuais: "+id)
			continue
		var wanted: Array=[str(structs[id].state)]
		if structs[id].has("to"):
			wanted.append(str(structs[id].to))
		for s in wanted:
			if not r[id].has(s):
				errs.append("%s sem estado visual '%s'" % [id,s])
	for id in r:
		var sigs: Dictionary={}
		for s in r[id]:
			var e: Dictionary=r[id][s]
			for key in ["vestimenta","vestimenta_nos_vaos"]:
				for it in e.get(key,[]):
					if not str(it.tex) in tex_names:
						errs.append("%s/%s: textura inexistente %s" % [id,s,str(it.tex)])
			sigs[s]=JSON.stringify([e.get("vestimenta",[]),e.get("vestimenta_nos_vaos",[])])
		var seen: Dictionary={}
		for s in sigs:
			if seen.has(sigs[s]):
				errs.append("%s: estados '%s' e '%s' só diferem por tintura" % [id,s,seen[sigs[s]]])
			seen[sigs[s]]=s
	return errs

## Share of states whose art is final PixelLab (honest progress number for the painel).
static func art_summary() -> Dictionary:
	var total=0
	var final=0
	for id in reg().get("estruturas",{}):
		for s in reg().estruturas[id]:
			total+=1
			if str(reg().estruturas[id][s].get("status_arte","")).begins_with("pixellab"):
				final+=1
	return {"estados":total,"arte_final_pixellab":final}
