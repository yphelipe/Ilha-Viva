extends "carreira_m10.gd"
## Ensaio por etapa de obra. Mesmo dia, célula, personagem e HUD a 1×,
## inclusive sobre a cópia da revisão anterior. Sem tocar no save de jogo.
## XDG_DATA_HOME=$(mktemp -d) ROTA_AVATAR=feminino M10_OUT=/tmp/anexos \
## godot --path godot --resolution 585x270 --fixed-fps 20 -s "$PWD/tools/vistas_propriedade19.gd"
const LOCAIS := {
	"ruina": [46,10],
	"obra": [46,10],
	"cabana":[46,10],
	"estufa":[16,33],
	"canteiro":[16,33],
	"lote":[46,10],
	"vaso":[16,33]
}

func rodar():
	assert(DisplayServer.get_name()!="headless" and not saida.is_empty())
	root.size=Vector2i(585,270)
	slot="user://oses_%s.json"%OS.get_process_id()
	s=Farm.new()
	s.day=14
	s.minute=630
	s.avatar=avatar
	s.tool_idx=Farm.Defs.TOOLS.find("mao")
	assert(not FileAccess.file_exists(slot) and s.salvar(slot))
	await iniciar()
	assert(m._escolher_titulo(true))
	s=m.sim
	await passar(15)
	assert(DirAccess.make_dir_recursive_absolute(saida)==OK)
	for lugar in LOCAIS:
		var c: Array=LOCAIS[lugar]
		s.obras.clear()
		s.beneficio.clear()
		s.estufa.clear()
		match lugar:
			"obra": s.obras.reforma_cabana={"estado":"andamento","pedido":12,"pronta":15,"lote":""}
			"cabana","lote": s.obras.reforma_cabana={"estado":"pronta","pedido":8,"pronta":11,"lote":""}
			"estufa","vaso": s.obras.estufa={"estado":"pronta","pedido":8,"pronta":13,"lote":"sul_b"}
			"canteiro": s.obras.estufa={"estado":"andamento","pedido":12,"pronta":17,"lote":"sul_b"}
		s.pos=Farm._centro(Vector2i(c[0],c[1]))
		s.facing="cima"
		if lugar=="lote":
			s.inv.milho=3
			assert(Farm.ObrasProp.ben_iniciar(s,"fuba").ok)
		if lugar=="vaso": s.estufa.append({"c":"nabo","pronto":17})
		for hora in [630,1240]:
			s.minute=hora
			s.clima="sol"
			s.clima_forcado="sol"
			m.world.redesenhar()
			for i in 6: m.world.atualizar(PASSO)
			m._process(0.0)
			await process_frame
			m.world.camera.reset_smoothing()
			m.world.camera.force_update_scroll()
			await process_frame
			assert(s._pe_livre(s.pos) and m.world.camera.zoom==Vector2.ONE and m.hud.visible and m.touch.visible)
			var id: String=lugar+("_dia" if hora==630 else "_noite")
			await registrar(id)
			print("VISTA ",id," ",s.celula()," ",s.hora_texto()," ",m.world.camera.get_screen_center_position()," ",m.world.luz.color)
	await preload("encerrar_m08.gd").liberar(m)
	print("PROPRIEDADE_FOTOS_OK")
	quit()
