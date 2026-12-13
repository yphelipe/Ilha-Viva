extends SceneTree
## Rodar primeiro com GRAVAR=1 sobre a MM36 e depois sem GRAVAR na MM37.
## Usar o mesmo diretório de dados descartável nas duas execuções.
const F = preload("res://scripts/sim/farm_sim.gd")

func _init() -> void:
	var erros := 0
	for c in [Vector2i(27,3),Vector2i(30,4),Vector2i(34,4),Vector2i(32,9),Vector2i(7,11)]:
		var s := F.new()
		var path := "user://velho%d.json" % c.x
		if OS.get_environment("GRAVAR") == "1":
			s.pos = F._centro(Vector2i(7,11))
			s.facing = "baixo"
			for t in [0,2,1]:
				s.tool_idx = t
				if not s.usar().ok:
					erros += 1
			s.pos = F._centro(c)
			if not s._pe_livre(s.pos) or not s.salvar(path):
				erros += 1
		else:
			var erro := s.carregar(path)
			print(c," erro=",erro," pos=",s.celula()," livre=",s._pe_livre(s.pos)," solo=",s.para_dict().solo)
			if erro != "" or not s._pe_livre(s.pos) or s.pos.distance_to(F._centro(c)) > 23:
				erros += 1
			if s.para_dict().solo != [[7,12,1,1,"nabo",0,0]] or (c.x == 7 and s.pos != F._centro(c)):
				erros += 1
	print("legado erros=",erros)
	quit(erros)
