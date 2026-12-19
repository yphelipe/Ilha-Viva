extends "percurso_m05.gd"
## Grava o próprio ensaio com HUD. Intervalos de 0,15 s nos acessos,
## 0,25 s dentro das salas e 0,8 s nos trechos de ligação.
## FILME_M05 deve apontar para uma pasta vazia fora do repositório.
var destino:=OS.get_environment("FILME_M05")
var imagens:=0

func quadros(q:int) -> void:
	for i in q:
		await super.quadros(1)
		if s.day not in [1,7] or root.size!=Vector2i(1170,540) or not m.hud.visible or m.pausado: continue
		var intervalo:=5
		if s.loc=="fazenda":
			intervalo=16
			for p in [CASA,PORTA,Vector2i(75,8),Vector2i(58,28),Vector2i(52,18)]:
				if s.celula().distance_to(p)<3.5:
					intervalo=3
					break
		elif s.lay.sala_saida(s.celula()+Vector2i.DOWN,s.loc):
			intervalo=3
		if n%intervalo!=0: continue
		assert(destino!="" and m.touch.visible)
		m.world.camera.force_update_scroll()
		await process_frame
		await RenderingServer.frame_post_draw
		var tela:=root.get_texture().get_image()
		assert(tela.save_png(destino.path_join("%04d.png"%imagens))==OK)
		imagens+=1
