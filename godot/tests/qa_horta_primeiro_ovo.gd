extends SceneTree
const Sim = preload("res://scripts/sim/farm_sim.gd")
var falhas := 0

func _init() -> void:
	for avatar in ["feminino","masculino"]:
		for modo in ["tranquilo","classico","desafio"]:
			var caminho := "user://qa_horta_%s_%s_%s.json" % [avatar,modo,Time.get_ticks_usec()]
			var resultado := testar(avatar,modo,caminho)
			if FileAccess.file_exists(caminho):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
			print(avatar," ",modo," ",resultado)
			if resultado != "OK":
				falhas += 1
	quit(1 if falhas else 0)

func testar(avatar: String, modo: String, caminho: String) -> String:
	var s = Sim.nova_carreira_configurada(Sim.Perfis.criar("historia",modo))
	s.avatar = avatar
	for i in range(4):
		s.mover(Vector2.DOWN,0.22)
		while s.tool_idx != 0:
			s.next_tool()
		if s.contexto().tipo == "lavrar":
			for t in [0,2,1]:
				while s.tool_idx != t:
					s.next_tool()
				if not s.usar().ok:
					return "falha na horta"
	for i in range(9):
		s.mover(Vector2.UP,0.22)
		if s.loc == "casa":
			break
	if s.loc != "casa" or not s.salvar(caminho):
		return "entrada ou gravação"
	var t = Sim.new()
	if t.carregar(caminho) != "" or t.gold != s.gold or t.avatar != avatar:
		return "recarga"
	for id in ["chegada","lavrar","plantar","regar"]:
		if not t.prog.cumprida(id):
			return id
	var m: Dictionary = t.prog.ativas(t)[0]
	if m.id != "galinheiro" or not m.texto.contains("ração"):
		return "orientação antes de comprar"
	if modo == "tranquilo" and not t.comprar("racao").ok:
		return "ração"
	var pedido: Dictionary = t.comprar("galinha")
	if modo == "desafio":
		return "OK" if pedido.get("motivo") == "sem_moedas" and t.gold == s.gold else "saldo"
	if not pedido.ok or not t.prog.ativas(t)[0].texto.contains("a caminho"):
		return "encomenda"
	if modo == "classico" and t.comprar("racao").get("motivo") != "sem_moedas":
		return "reavaliar economia"
	return "OK"
