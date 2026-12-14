extends "rota_broa.gd"
## Prova acelerada. Um quadro por décimo de jogo, um a cada 4 décimos na estrada.
## Gerar com FILME_BROA apontando para uma pasta vazia fora do projeto.
var destino_filme:=OS.get_environment("FILME_BROA")
var imagem_broa:=0

func registrar():
	assert(destino_filme!="" and m.hud.visible and m.touch.visible)
	m.world.camera.force_update_scroll()
	await process_frame
	await RenderingServer.frame_post_draw
	var foto_broa:=root.get_texture().get_image()
	assert(foto_broa.get_size()==Vector2i(1170,540))
	assert(foto_broa.save_png(destino_filme.path_join("%04d.png"%imagem_broa))==OK)
	imagem_broa+=1

func quadros(q:int) -> void:
	for i in q:
		await super.quadros(1)
		if n%2==0 and root.size==Vector2i(1170,540) and m.hud.visible and not m.pausado:
			await registrar()

func trecho(fim:Vector2i,travessia:="") -> void:
	assert(travessia.is_empty())
	var guia:=GUIA.new()
	guia.marcar(s,fim)
	for j in 30:
		if s.celula()==fim: break
		var alvo:Vector2i=s.celula()
		for i in 12:
			if alvo==fim: break
			for d:Vector2i in GUIA.RUMOS:
				if guia.distancias.get(alvo+d,-1)==guia.distancias[alvo]-1:
					alvo+=d
					break
		m.trajeto.planejar(s,alvo)
		for i in 140:
			if m.trajeto.pontos.is_empty(): break
			passo()
			if i%4==0: await registrar()
	assert(s.celula()==fim)
	await registrar()

func encerrar():
	var acervo=preload("res://scripts/art.gd")
	assert(acervo.faltando.is_empty(),str(acervo.faltando))
	var chaves:Array=acervo._cache.keys()
	chaves.sort()
	var arquivo_midia:=FileAccess.open(destino_filme.path_join("carregadas.json"),FileAccess.WRITE)
	arquivo_midia.store_string(JSON.stringify(chaves,"\t"))
	arquivo_midia.close()
	print("TEXTURAS_CARREGADAS ",chaves.size())
	await super.encerrar()
