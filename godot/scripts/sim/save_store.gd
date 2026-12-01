extends RefCounted
## Versioned offline saves: envelope + SHA-256, atomic write, rotating backup,
## schema migration hook and full validation before a save is accepted.
const WorldSim=preload("res://scripts/sim/world_sim.gd")
const FORMAT="ilha-viva-save"
const CURRENT=1

## Payload is the exact binary Variant (Godot's JSON parser is not correctly
## rounded, so a text payload would change doubles and break deterministic
## resume). A readable summary travels alongside for inspection and tooling.
static func encode(state: Dictionary) -> String:
	var payload: String=Marshalls.raw_to_base64(var_to_bytes(state))
	var farm: Dictionary=state.get("farm",{})
	var summary={"day":farm.get("world",{}).get("day",0),"minute":state.get("minute",0),"milestone":state.get("milestone",""),
		"stock":farm.get("garden",{}).get("stock",{})}
	return JSON.stringify({"format":FORMAT,"schema":CURRENT,"encoding":"godot-variant-base64","saved":Time.get_unix_time_from_system(),
		"sha256":payload.sha256_text(),"summary":summary,"payload":payload},"\t")

static func migrate(state: Dictionary,from: int) -> Dictionary:
	# Schema 1 is the first native save. Future migrations chain here.
	if from==CURRENT:
		return state
	return {}

static func decode(raw: String) -> Dictionary:
	var env=JSON.parse_string(raw)
	if not env is Dictionary or env.get("format")!=FORMAT or not env.get("payload") is String:
		return {"error":"Arquivo não é um save da Ilha Viva."}
	var payload: String=env.payload
	if payload.sha256_text()!=env.get("sha256",""):
		return {"error":"Save corrompido (checksum)."}
	var schema: int=int(env.get("schema",0))
	if schema<1 or schema>CURRENT:
		return {"error":"Versão de save incompatível: %d" % schema}
	var state=bytes_to_var(Marshalls.base64_to_raw(payload))
	if not state is Dictionary:
		return {"error":"Conteúdo ilegível."}
	state=migrate(state,schema)
	if state.is_empty():
		return {"error":"Migração indisponível."}
	var sim=WorldSim.new()
	sim.setup(state)
	var v=sim.validate()
	if v!="":
		return {"error":"Save inválido: "+v}
	return {"state":state}

static func write(path: String,state: Dictionary) -> String:
	var raw=encode(state)
	var tmp=path+".tmp"
	var f=FileAccess.open(tmp,FileAccess.WRITE)
	if f==null:
		return "Não foi possível gravar."
	f.store_string(raw)
	f.close()
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(ProjectSettings.globalize_path(path),ProjectSettings.globalize_path(path+".bak"))
	var err=DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(path))
	return "" if err==OK else "Falha ao concluir gravação."

static func read(path: String) -> Dictionary:
	for p in [path,path+".bak"]:
		if FileAccess.file_exists(p):
			var r=decode(FileAccess.get_file_as_string(p))
			if r.has("state"):
				r.source=p
				return r
	return {"error":"Nenhum save válido."}
