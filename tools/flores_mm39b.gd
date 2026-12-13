extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const G = preload("res://scripts/sim/guia_mundo.gd")
func _init() -> void:
	var s := F.nova_carreira_configurada(P.criar("historia", "classico", true))
	var g := G.new()
	g.marcar(s, s.celula())
	s.tool_idx = s.Defs.TOOLS.find("mao")
	var n := 0
	var falhas := 0
	for o in s.lay.objects:
		if o.tipo not in ["flor", "flor2", "girassol"] or o.x >= 38 or o.y >= 18:
			continue
		n += 1
		var c := Vector2i(o.x,o.y)
		var ok := false
		for face in s.Defs.DIRS:
			var de: Vector2i = c-s.Defs.DIRS[face]
			if not g.distancias.has(de):
				continue
			s.pos = s._centro(de)
			s.facing = face
			if not s._pe_livre(s.pos) or s.contexto().get("flor","") != o.id:
				continue
			ok = s.usar().get("ok",false) and not s.flor_disponivel(o.id)
			break
		if not ok:
			falhas += 1
			printerr("falha ",o.id," ", c," ",s.contexto())
	var outra := F.new()
	var erro := outra.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))
	if erro or outra.flores_colhidas != s.flores_colhidas:
		falhas += 1
		printerr("save ", erro)
	print("QUINTAL_MM39B flores=", n, " ids salvos=", outra.flores_colhidas.size()," falhas=",falhas)
	quit(falhas)
