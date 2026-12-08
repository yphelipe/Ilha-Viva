extends RefCounted
## Adendo M18 (expressões dinâmicas): captura em CENA REAL do diálogo (caixa de legenda do runner de cutscene) com o retrato por humor e a boca animada.
## -- --campaign --dialogos --capture-dir=<dir>. Mesma câmera/hora; cada quadro = falante x humor x boca. Imprime M18_DIALOGOS_TOTAL defeitos=N.
const Capture=preload("res://scripts/field_capture.gd")
const Retratos=preload("res://scripts/retratos.gd")
const CASOS=[["helena","Helena Duarte • Comerciante","happy","Fico feliz em ver a casa de pé de novo."],["tobias","Tobias Wren • Carpinteiro","sad","Meu pai construiu metade das cercas daqui."],["clara","Clara Whitfield • Veterinária","surprised","Uma raposa anda rondando o galinheiro!"],["helena","Helena Duarte • Comerciante","angry","Quem deixou o portão aberto outra vez?"],["tobias","Tobias Wren • Carpinteiro","","Obra boa espera o tempo bom."]]
static func run(world: Node2D,folder: String) -> bool:
	DirAccess.make_dir_recursive_absolute(folder)
	Capture._pause(world,true)
	Capture._set_time(world,11.0*60.0)
	var defeitos: Array=[]
	var hashes: Dictionary={}
	var n: int=0
	for c in CASOS:
		for boca in ["rest","open","round"]:
			if c[2]=="" and boca!="rest":
				continue
			var def: Dictionary={"titulo":"Conversa","pulavel":true,"passos":[{"tipo":"dialogo","quem":c[1],"texto":c[3],"emocao":c[2],"dur":30.0}]}
			var d: Node=world.start_dialogue(def)
			if d==null:
				defeitos.append("%s/%s: diálogo não iniciou" % [c[0],c[2]])
				continue
			d.speed=0.0   # congela o relógio do runner: a boca fica na posição pedida abaixo (o ciclo temporal tem teste próprio)
			for i in range(8):
				await world.get_tree().process_frame
			# força a boca pedida (o ciclo temporal é testado à parte) e confere o que o jogador vê
			d.portrait.texture=Retratos.textura(str(c[1]),str(c[2]),boca)
			for i in range(3):
				await world.get_tree().process_frame
			var visivel: bool=d.portrait_frame.visible and d.portrait.texture!=null
			if not visivel:
				defeitos.append("%s/%s/%s: retrato não visível na cena" % [c[0],c[2],boca])
			else:
				var h: String=d.portrait.texture.get_image().get_data().hex_encode().sha256_text()
				if hashes.has(h):
					defeitos.append("%s/%s/%s: imagem repetida de %s" % [c[0],c[2],boca,hashes[h]])
				hashes[h]="%s/%s/%s" % [c[0],c[2],boca]
			if not await Capture.save_view(world,"%s/dialogo_%s_%s_%s.png" % [folder,c[0],c[2] if c[2]!="" else "neutro",boca]):
				return false
			n+=1
			d.skip=true
			for i in range(6):
				await world.get_tree().process_frame
	print("M18_DIALOGOS_TOTAL defeitos=",defeitos.size()," quadros=",n)
	for e in defeitos:
		print("M18_DIALOGOS_DEFEITO ",e)
	return defeitos.is_empty()
