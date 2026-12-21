extends "carreira_m10.gd"
## Comparação controlada separada da carreira. M10_OUT, 585x270, --fixed-fps 20.
## Cada linha é uma idade visual. Cada coluna é uma cultura.
func rodar():
	seed(1301)
	root.size=Vector2i(585,270)
	await criar()
	s.day=11
	s.clima="sol"
	s.pos=Farm._centro(Vector2i(11,16))
	s.facing="cima"
	var plantas:=["nabo","tomate","milho","mandioca","batata_doce","abobora"]
	for i in plantas.size():
		var cu:String=plantas[i]
		var dias:int=Farm.Defs.CROPS[cu].dias
		for fase in 4:
			var idade:=0
			while idade<=dias and Farm.Defs.estagio_visual(idade,dias)!=fase:
				idade+=1
			assert(idade<=dias)
			var ponto:=Vector2i(8+i,12+fase)
			assert(s.lay.terreno(ponto)=="f")
			s.soil[ponto]={"lavrado":true,"molhado":true,"cultura":cu,"idade":idade}
	m.world.redesenhar()
	for hora in [610,1250]:
		s.minute=hora
		await passar(12)
		m.world.camera.reset_smoothing()
		m.world.camera.force_update_scroll()
		assert(m.world.camera.zoom==Vector2.ONE and m.hud.visible)
		for ponto in s.soil:
			var sp:Sprite2D=m.world.cultivos_nodes[ponto].get_child(0)
			var id:String=s.soil[ponto].cultura
			assert(sp.is_visible_in_tree() and sp.texture==m.world.Art.tex(Farm.Defs.arte_estagio(id,ponto.y-12)))
		await registrar("horta"+str(hora))
		print("HORTA_VISTA ",s.soil.size()," ",s.celula()," ",s.hora_texto()," ",m.world.camera.position)
	await preload("encerrar_m08.gd").liberar(m,true)
	quit()
