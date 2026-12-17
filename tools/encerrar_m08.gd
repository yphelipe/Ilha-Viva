extends RefCounted
## Usar depois das verificações. O driver Dummy também mantém referências
## à trilha e ao último efeito na thread de áudio após o fim da caminhada.
static func liberar(jogo:Node) -> void:
	var arvore:=jogo.get_tree()
	for voz:AudioStreamPlayer in jogo.find_children("*","AudioStreamPlayer",true,false):
		voz.stop()
		voz.stream=null
	await arvore.create_timer(0.35).timeout
	jogo.queue_free()
	await arvore.process_frame
	await arvore.process_frame
