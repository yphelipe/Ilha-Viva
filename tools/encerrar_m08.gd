extends RefCounted
## Usar depois das verificações. O driver Dummy também mantém referências
## à trilha e ao último efeito na thread de áudio após o fim da caminhada.
static func liberar(jogo:Node, aguardar_driver:bool=false) -> void:
	var arvore:=jogo.get_tree()
	for voz:AudioStreamPlayer in jogo.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	# Com --fixed-fps o tempo de jogo pode passar antes de o mixer
	# receber o stop. A prova de fachadas precisa manter o passo da câmera.
	var limite:=Time.get_ticks_msec()+350
	await arvore.create_timer(0.35).timeout
	if aguardar_driver:
		while Time.get_ticks_msec()<limite:
			OS.delay_msec(5)
			await arvore.process_frame
	jogo.queue_free()
	await arvore.process_frame
	await arvore.process_frame
