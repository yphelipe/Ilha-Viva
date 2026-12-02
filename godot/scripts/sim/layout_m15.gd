extends RefCounted
## M15 layout da propriedade (gate de level design): zonas funcionais em dados versionados (design/layout_propriedade_m15.json), clareiras e destinos para teste.
## Construções, canteiros e interiores NÃO se movem (saves/rotas/simulação); `apply` só remove árvores e pedras decorativas dentro das clareiras (pomar e pasto), no próprio `data`
## carregado pelo jogo (a simulação lê as mesmas posições de árvore, então a causalidade de sombra/umidade acompanha). Pura e testável.
const PATH="res://design/layout_propriedade_m15.json"
static var _l: Dictionary={}
static func layout() -> Dictionary:
	if _l.is_empty() and FileAccess.file_exists(PATH):
		var d=JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if d is Dictionary:
			_l=d
	return _l

static func zone_of(p: Vector2,margin: float=0.0) -> String:
	var z: Dictionary=layout().get("zonas",{})
	for id in z:
		var r: Array=z[id].rect
		if p.x>=float(r[0])-margin and p.x<=float(r[2])+margin and p.y>=float(r[1])-margin and p.y<=float(r[3])+margin:
			return str(id)
	return "mata"

static func is_clearing(p: Vector2) -> bool:
	var z: Dictionary=layout().get("zonas",{})
	var id: String=zone_of(p)
	return id!="mata" and bool(z[id].get("clareira",false))

## Remove árvores e pedras decorativas dentro das clareiras. Retorna o relatório {arvores,pedras}.
static func apply(data: Dictionary) -> Dictionary:
	var rep: Dictionary={"arvores":0,"pedras":0}
	if layout().is_empty():
		return rep
	var keep_sprites: Array=[]
	var gone: Dictionary={}
	for e in data.sprites:
		if e.has("tree") and is_clearing(Vector2(float(e.x),float(e.y))):
			gone["%d,%d" % [int(e.x),int(e.y)]]=true
			rep.arvores+=1
		else:
			keep_sprites.append(e)
	data.sprites=keep_sprites
	var keep_solid: Array=[]
	for s in data.solid:
		var key: String="%d,%d" % [int(s.x),int(s.y)]
		var nm: String=str(s.get("name",""))
		if (nm=="tree" and gone.has(key)):
			continue
		if nm=="pedra" and is_clearing(Vector2(float(s.x),float(s.y))):
			rep.pedras+=1
			continue
		keep_solid.append(s)
	data.solid=keep_solid
	return rep
