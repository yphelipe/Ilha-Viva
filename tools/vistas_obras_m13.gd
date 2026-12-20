extends "vistas_oito_ilha.gd"
## Câmera 585x270, Godot em janela a 20 Hz, OITO_OUT em diretório isolado.
const PONTOS := {"varanda":[7,9],"vila":[55,20],"teo":[60,12],"moinho":[75,8],
	"entreposto":[82,16],"jardim":[88,15],"mata":[99,11],"serra":[108,4],"vale":[22,39],
	"fonte":[11,43],"mangue":[8,58],"litoral":[124,62],"bento":[62,18],"lote":[6,33]}

func rodar():
	seed(1301)
	root.size=RESOLUCAO
	assert(not diretorio.is_empty() and DirAccess.make_dir_recursive_absolute(diretorio)==OK)
	slot="user://auditoria_m13.json"
	await criar()
	diario=FileAccess.open(diretorio.path_join("cameras.csv"),FileAccess.WRITE)
	for k in PONTOS:
		var pos:Array=PONTOS[k]
		for h in [MANHA,NOITE]:
			await capturar([k+str(h),pos[0],pos[1],"cima",h])
	for local in ["casa","teo","entreposto","moinho","oficina","padaria","mercearia","farol","apiario","cura","estufim","trancado","remendos","secagem","tinturaria"]:
		var p:Dictionary=s.lay.portal_sala(local)
		if p.is_empty() and local!="casa":
			print("SEM_PORTAL ",local)
			continue
		s.loc=local
		s.pos=Farm._centro(Vector2i(8,9) if local=="casa" else p.entrada)
		m.world.redesenhar()
		# Esperar o véu de 220 ms antes de avaliar a luz do primeiro interior.
		for i in 7:await process_frame
		for h in [MANHA,NOITE]:
			s.minute=h
			for i in 12:m.world.atualizar(PASSO)
			m._process(0.0)
			await process_frame
			m.world.camera.reset_smoothing()
			m.world.camera.force_update_scroll()
			await process_frame
			await registrar_vista("sala_"+local+str(h))
	diario.close()
	assert(falhas==0)
	await preload("encerrar_m08.gd").liberar(m)
	print("M13_VISTAS_OK ",vistas)
	quit()
