extends "rota36.gd"
## Ensaio visual separado. Não é a prova econômica desde a criação.
func comparar_hud(nome:String):
	await super.comparar_hud(nome)
	var texturas:PackedStringArray=[]
	for k in preload("res://scripts/art.gd")._cache:
		if k.begins_with("sprites/oficio_pesqueiro_"):
			var tex=preload("res://scripts/art.gd")._cache[k]
			assert(tex!=null and tex.resource_path=="res://art/"+k+".png")
			texturas.append(k.get_file().trim_prefix("oficio_pesqueiro_"))
	texturas.sort()
	print("TEXTURAS_ACUMULADAS ",nome," ",texturas.size()," ",",".join(texturas))
	if nome=="repouso": assert(texturas.size()==20)

func rodar():
	s=F.nova_carreira("classico")
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://estados.json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.5).timeout
	if s.loc=="casa": await sair()
	await trecho(Vector2i(31,10))
	s.facing="baixo"
	for espera in [610,730]:
		esperar(espera)
		await quadros(5)
		assert(s.Mares.alta(s)==(espera==730) and s._pe_livre(s.pos))
		assert(s.contexto().tipo=="pescar" and s.contexto().ok)
		analogico(Vector2.DOWN)
		await quadros(6)
		soltar()
		assert(s.celula()==Vector2i(31,10))
		await comparar_hud("alta" if s.Mares.alta(s) else "baixa")
	var linha:=Pesca.new()
	m.add_child(linha)
	linha.abrir(s,m.fonte,Vector2(504,200))
	linha.set_process(false)
	linha._comeca_duelo()
	for peixe in ["carpa","truta","bagre"]:
		linha.duelo.iniciar(peixe,0,0,57)
		linha.ctl.queue_redraw()
		await comparar_hud(peixe)
	linha.queue_free()
	await trecho(Vector2i(18,8))
	s.vagas_galinheiro=8
	await mirar()
	await comparar_hud("ampliado")
	esperar(1190)
	for i in 200: passo()
	assert(m.world.varanda.pontos.galinheiro.janela.is_visible_in_tree())
	await comparar_hud("noite")
	await entrar("aviario",9)
	await quadros(20)
	print("POLEIRO ",s.bando.birds)
	for ave in s.bando.birds: assert(ave.abrigada)
	for i in s.galinhas:
		var corpo:Node2D=m.world._galinhas[i].no
		assert(corpo.is_visible_in_tree() and corpo.z_index>0)
	assert(m.world.varanda.pontos.has("galinheiro"))
	await comparar_hud("repouso")
	await rua()
	print("ESTADOS_OK")
	await encerrar()
	quit()
