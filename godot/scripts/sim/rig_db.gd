extends RefCounted
## Art-set database for animal locomotion (presentation only).
## Sets (godot/data/animal_*.json): "approved" = Campo 20 approved frames with stride calibrated
## from measured foot contact (default, safe), "pixellab" = M06 candidate art (opt-in, per species
## when available), "rig" = M05 procedural rig (non-definitive, kept for regression/comparison).
## Selection: command line --art=<set> or project setting ilhaviva/animal_art.
static var sets: Dictionary={}
static var tex: Dictionary={}
static var override_set: String=""
const FILES={"approved":"res://data/animal_approved.json","pixellab":"res://data/animal_pixellab.json","rig":"res://data/animal_rig.json"}

static func wanted() -> String:
	if override_set!="":
		return override_set
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--art="):
			return arg.trim_prefix("--art=")
	return str(ProjectSettings.get_setting("ilhaviva/animal_art","approved"))

static func load_set(name: String) -> Dictionary:
	if sets.has(name):
		return sets[name]
	var d={"species":{}}
	if FileAccess.file_exists(FILES.get(name,"")):
		var p=JSON.parse_string(FileAccess.get_file_as_string(FILES[name]))
		if p is Dictionary:
			d=p
	sets[name]=d
	return d

static func ensure() -> void:
	load_set("approved")

## Species promoted to PixelLab art after passing the quality gate (godot/art_pixellab/promoted.json
## -> data/art_promoted.json). An explicit --art=/override always wins (used for comparisons and tests).
static var promoted: Dictionary={}
static var promoted_loaded: bool=false

static func promoted_set(kind: String) -> String:
	if not promoted_loaded:
		promoted_loaded=true
		if FileAccess.file_exists("res://data/art_promoted.json"):
			var p=JSON.parse_string(FileAccess.get_file_as_string("res://data/art_promoted.json"))
			if p is Dictionary:
				promoted=p
	return str(promoted.get(kind,"approved"))

static func explicit_set() -> String:
	if override_set!="":
		return override_set
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--art="):
			return arg.trim_prefix("--art=")
	return ""

static func set_for(kind: String) -> String:
	var w=explicit_set()
	if w=="":
		w=promoted_set(kind)
		if w=="approved":
			w=str(ProjectSettings.get_setting("ilhaviva/animal_art","approved"))
	if w!="approved" and load_set(w).species.has(kind):
		return w
	return "approved"

static func has(kind: String) -> bool:
	ensure()
	return load_set(set_for(kind)).species.has(kind)

static func species(kind: String) -> Dictionary:
	ensure()
	return load_set(set_for(kind)).species.get(kind,{})

static func species_in(set_name: String,kind: String) -> Dictionary:
	return load_set(set_name).species.get(kind,{})

static func kinds(set_name: String) -> Array:
	return load_set(set_name).species.keys()

static func texture(path: String) -> Texture2D:
	if not tex.has(path):
		var t=load("res://data/"+path)
		tex[path]=t if t is Texture2D else null
	return tex[path]

## Gait whose speed band contains v, keeping `current` while v stays inside a
## widened band (hysteresis, avoids pose flicker at band edges).
static func pick_gait(sp: Dictionary,v: float,current: String) -> String:
	var gaits: Dictionary=sp.gaits
	if current!="" and gaits.has(current):
		var g: Dictionary=gaits[current]
		if v>=float(g.vmin)-10.0 and v<=float(g.vmax)+10.0:
			return current
	var best=""
	for name in gaits:
		var g: Dictionary=gaits[name]
		if v>=float(g.vmin) and v<float(g.vmax):
			return name
		if best=="" or float(g.vmax)>float(gaits[best].vmax):
			best=name
	return best

static func nominal(sp: Dictionary,gait: String) -> float:
	var g: Dictionary=sp.gaits[gait]
	return float(g.D)*float(g.f)
