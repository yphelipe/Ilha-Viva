extends SceneTree
## Executar este mesmo script primeiro na MM39A e depois na MM39B.
## LEG_OUT aponta para um diretório temporário, exclusivo do ensaio.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")

func _init() -> void:
	var modo := OS.get_environment("LEGADO")
	var pasta := OS.get_environment("LEG_OUT")
	if modo not in ["gerar", "ler"] or not pasta.is_absolute_path() or not DirAccess.dir_exists_absolute(pasta):
		push_error("Defina LEGADO=gerar ou ler e LEG_OUT com o caminho absoluto da pasta temporária.")
		quit(2)
		return
	var erros := 0
	var total := 0
	for avatar in ["feminino", "masculino"]:
		for etapa in ["vazia", "antes", "casa", "livre"]:
			var carreira := "vida_livre" if etapa == "livre" else "historia"
			var s = Farm.nova_carreira_configurada(Perfis.criar(carreira, "classico", true))
			var arquivo := pasta.path_join("%s_%s.json" % [avatar, etapa])
			var ok := false
			if modo == "gerar":
				ok = _gerar(s, arquivo, avatar, etapa)
			else:
				ok = _ler(s, arquivo, avatar, etapa)
			if not ok:
				erros += 1
				push_error("Divergência em %s, %s, %s" % [modo, avatar, etapa])
			total += 1
	print("LEGADO_MM39B modo=", modo, " casos=", total, " falhas=", erros)
	quit(1 if erros else 0)

func _gerar(s: Object, arquivo: String, avatar: String, etapa: String) -> bool:
	if FileAccess.file_exists(arquivo):
		return false
	s.avatar = avatar
	if OS.get_environment("PISO_MM40")=="1":
		assert(s.Passagens.aplicar(s,1))
		assert(s.Passagens.alternar(s,Vector2i(6,12)))
	if etapa in ["antes", "livre"]:
		s.pos = Farm._centro(Vector2i(67, 11) if avatar == "feminino" else Vector2i(44, 18))
		s.tool_idx = s.Defs.TOOLS.find("mao")
		s.facing = "cima"
		if not s.usar().ok or s.prog.proxima_historia() != ("rastro_origem" if etapa == "antes" else ""):
			return false
	if etapa == "casa":
		s._ev("entrou_casa")
	return s.salvar(arquivo)

func _ler(s: Object, arquivo: String, avatar: String, etapa: String) -> bool:
	if not FileAccess.file_exists(arquivo):
		return false
	var antes = JSON.parse_string(FileAccess.get_file_as_string(arquivo))
	if s.carregar(arquivo) != "":
		return false
	var depois = JSON.parse_string(JSON.stringify(s.para_dict()))
	var cena := "hist_chegada" if etapa == "casa" else ("rastro_origem" if etapa == "antes" else "")
	return antes == depois and s.avatar == avatar and s.prog.proxima_historia() == cena
