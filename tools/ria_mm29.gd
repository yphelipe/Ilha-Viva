extends SceneTree
const Farm = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
const M = preload("res://scripts/sim/moradores.gd")
var erros := 0

func exigir(valor: bool, descricao: String) -> void:
	if not valor:
		push_error(descricao)
		erros += 1

func _init() -> void:
	call_deferred("rodar")

func foto(nome: String) -> void:
	await create_timer(0.7).timeout
	await RenderingServer.frame_post_draw
	var caminho := OS.get_environment("MM29_OUT")+"/"+nome+".png"
	exigir(root.get_texture().get_image().save_png(caminho)==OK,nome)

func rodar() -> void:
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(960,540)
	for tipo in ["util","fim","abrigo","feira"]:
		var s := Farm.new()
		s.clima = "chuva" if tipo=="abrigo" else "sol"
		var v = s.vizinhos
		var mundo := World.new()
		root.add_child(mundo)
		mundo.iniciar(s)
		var e: Dictionary = v.estado.ria
		var percurso := 0.0
		if tipo=="feira":
			s.day = 13
		var evento: Dictionary = s.feira_evento() if tipo=="feira" else {}
		var agenda: Array = v.rotina_feira("ria",evento) if tipo=="feira" else M.DADOS.ria.rotina[tipo]
		for a in agenda:
			s.minute = a.de
			var destino := Vector2i(a.cell[0],a.cell[1]) if a.cell != null else Vector2i.ZERO
			for i in 700:
				var antes := Vector2(e.pos)
				var presente := bool(e.presente)
				v.tick(0.08,a.de,s.clima,5 if tipo=="fim" else 1,[],evento)
				if presente and e.presente:
					var passo := antes.distance_to(e.pos)
					exigir(passo<=M.VEL*0.08+0.01 and v._livre_exterior(e.pos,[]),"salto ou colisão")
					percurso += passo
				if tipo=="util" and a.de==750 and i==20:
					mundo.foco_camera = e.pos
					mundo.atualizar(0.08)
					await foto("ria_trilha")
				if (a.cell == null and not e.presente) or (a.cell != null and e.presente and e.pos == M._centro(destino)):
					break
			exigir(not e.presente if a.cell==null else e.presente and e.pos == M._centro(destino),tipo+" parada "+str(destino)+" posição "+str(e.pos))
			if tipo=="util" and a.de==750:
				s.pos = e.pos + Vector2.DOWN*16
				s.facing = "cima"
				mundo.foco_camera = s.pos
				mundo.atualizar(0.1)
				var dlg := preload("res://scripts/ui/dialogo.gd").new()
				root.add_child(dlg)
				dlg.abrir(s,ThemeDB.fallback_font,"ria")
				await create_timer(1.6).timeout
				await foto("ria_conversa")
				dlg.fechar_menu()
				s.inv.flor = 1
				exigir(s.presentear("ria","flor").ok and not s.presentear("ria","flor").ok,"presente único")
		print("RIA ",tipo," percurso_px=",percurso)
		mundo.queue_free()
		await process_frame
	print("RIA erros=",erros)
	quit(1 if erros else 0)
