extends Node
## Captura em cena real por coordenada (evidencia de comparativo no Godot, mesma escala 1170x540 do QA).
## Uso: godot --path godot --resolution 1170x540 -- --qa-captura="nome:cx:cy[:zoom[:hora_h]];..." --qa-out=<pasta> [--qa-mover="cx:cy>cx:cy[:passos]"]
## --qa-mover grava uma tira de quadros caminhando de A para B (movimento real pela fisica do jogo, sem teleporte).
var main: Node
var saida: String = "/tmp/cap"

func _arg(p: String, padrao: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with(p):
			return a.substr(p.length())
	return padrao

func _foto(nome: String) -> void:
	for i in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [saida, nome])
	print("FOTO ", nome)

func rodar(m: Node) -> void:
	main = m
	saida = _arg("--qa-out=", "/tmp/cap")
	DirAccess.make_dir_recursive_absolute(saida)
	var sim: RefCounted = main.sim
	sim.clima_forcado = "sol"
	for i in 5:
		await get_tree().process_frame
	for item in _arg("--qa-captura=", "").split(";", false):
		var p: PackedStringArray = item.split(":")
		if p.size() < 3:
			continue
		sim.loc = "fazenda"
		sim.pos = Vector2(int(p[1]) * 16 + 8, int(p[2]) * 16 + 14)
		sim.minute = (float(p[4]) if p.size() > 4 else 10.0) * 60.0
		main.world.camera.zoom = Vector2.ONE * (float(p[3]) if p.size() > 3 else 1.0)
		await _foto(p[0])
	var mov: String = _arg("--qa-mover=", "")
	if mov != "":
		var ab: PackedStringArray = mov.split(">")
		var a: PackedStringArray = ab[0].split(":")
		var b: PackedStringArray = ab[1].split(":")
		sim.loc = "fazenda"
		sim.pos = Vector2(int(a[0]) * 16 + 8, int(a[1]) * 16 + 14)
		var alvo: Vector2 = Vector2(int(b[0]) * 16 + 8, int(b[1]) * 16 + 14)
		var n: int = int(b[2]) if b.size() > 2 else 6
		var k: int = 0
		var passo: int = 0
		while sim.pos.distance_to(alvo) > 3.0 and k < 2400:
			main.touch.vetor = (alvo - sim.pos).normalized()
			await get_tree().process_frame
			k += 1
			if k % maxi(1, 2400 / (n * 6)) == 0 and passo < n and k > 20 and sim.pos.distance_to(alvo) > 3.0:
				pass
			if k % 40 == 0 and passo < n:
				await _foto("mov_%02d" % passo)
				passo += 1
		main.touch.vetor = Vector2.ZERO
	print("CAPTURA_FIM")
	get_tree().quit()
