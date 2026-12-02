extends RefCounted
## M16 velocidades físicas por espécie (design/movimento_m16.json, m/s -> px/s a 20,6 px/m). Pura e testável.
const PATH="res://design/movimento_m16.json"
const PX_M=20.6
static var _d: Dictionary={}
static func table() -> Dictionary:
	if _d.is_empty() and FileAccess.file_exists(PATH):
		var j=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if j is Dictionary:
			_d=j.especies
	return _d

static func has(kind: String) -> bool:
	return table().has(kind)

## Velocidade-alvo em px/s para um estado de comportamento (pasto = forrageando/passeando; desloca = ir/voltar/sair; fuga = fugir/perseguir).
static func speed_px(kind: String,state: String) -> float:
	var t: Dictionary=table().get(kind,{})
	if t.is_empty():
		return 0.0
	match state:
		"wander","investigate","forage","stalk":
			return float(t.pasto)*PX_M*(0.8 if state=="stalk" else 1.0)
		"home","leave":
			return float(t.desloca)*PX_M
		"flee","chase":
			return float(t.fuga)*PX_M
	return 0.0

static func stride_px(kind: String) -> float:
	return float(table().get(kind,{}).get("passada_m",0.5))*PX_M
