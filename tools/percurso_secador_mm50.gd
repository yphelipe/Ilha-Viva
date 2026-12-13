extends "percurso_queijaria_mm50.gd"
## godot --headless --path godot -s "$PWD/tools/percurso_secador_mm50.gd"
## Partida nova com insumos de teste. Do portão de casa até o rancho,
## depois obra, milho e laranja sem alterar a posição ou o relógio.

func conferir_save():
	assert(m._salvar_sessao())
	var salvo:=F.new()
	assert(salvo.carregar(m.save_path)=="" and salvo.inv==s.inv)
	assert(salvo.prog.stats==s.prog.stats and salvo.celula()==s.celula())
	assert(S.estado(salvo)==S.estado(s) and S.receita(salvo)==S.receita(s))

func cais():
	await guiar(S.ESQ+Vector2i.UP)
	assert(s.guia.indicar(s)=="Chegou · Mão para baixo")
	assert(m.world.mares_view.secador.is_visible_in_tree())
	var p:Vector2=s.pos
	andar(Vector2i.DOWN,2)
	var limite:Vector2=s.pos
	andar(Vector2i.DOWN,1)
	assert(s.pos==limite and s.celula()==S.ESQ+Vector2i.UP and s._pe_livre(s.pos))
	andar(Vector2i.UP,1,limite.y-p.y)
	assert(s.pos.distance_to(p)<0.01 and s.facing=="cima")
	contatos+=1

func rodar():
	await abrir({"madeira":4,"pedra":2,"milho":1,"laranja":1})
	await guiar(Q.RANCHO+Vector2i.DOWN)
	await cais()
	assert(S.estado(s)=="inicio")
	acionar(S.ESQ,"base")
	assert(s.inv.madeira==2 and s.inv.pedra==1 and m.world.mares_view.tablado.is_visible_in_tree())
	andar(Vector2i.RIGHT)
	acionar(S.DIR,"livre")
	assert(s.inv.madeira==0 and s.inv.pedra==0 and m.world.mares_view.cobertura.is_visible_in_tree())
	andar(Vector2i.LEFT)
	acionar(S.ESQ,"secando")
	assert(s.inv.milho==0 and s.inv.laranja==1 and S.receita(s)=="milho")
	assert(m.world.mares_view.milho.is_visible_in_tree())
	conferir_save()
	await dormir_em_casa(1)
	await cais()
	assert(m.world.mares_view.racao.is_visible_in_tree() and s.inv.racao==0)
	acionar(S.ESQ,"livre")
	assert(s.inv.racao==18 and S.ciclos(s)==1)
	andar(Vector2i.RIGHT)
	acionar(S.DIR,"secando")
	assert(s.inv.laranja==0 and S.receita(s)=="laranja" and m.world.mares_view.laranjas.is_visible_in_tree())
	conferir_save()
	await dormir_em_casa(1)
	await cais()
	assert(m.world.mares_view.saca.is_visible_in_tree() and s.inv.get("adubo",0)==0)
	# A guia termina no lado esquerdo. O lote da direita não pode sair dali.
	var p:Vector2=m.world.get_global_transform_with_canvas()*(Vector2(S.ESQ*16)+Vector2(8,8))
	tocar(p)
	assert(s.contexto().tipo=="secador_info" and S.estado(s)=="pronto" and S.ciclos(s)==1)
	assert(s.inv.get("adubo",0)==0)
	andar(Vector2i.RIGHT)
	acionar(S.DIR,"livre")
	assert(S.ciclos(s)==2 and acoes==6 and s.day==3 and contatos==4)
	assert(s.inv.racao==18 and s.inv.adubo==2)
	conferir_save()
	await encerrar()
	print("PERCURSO_SECADOR_MM50_OK passos=",passos," quadros=",quadros," acoes=",acoes," contatos=",contatos," avatar=",s.avatar," tela=",root.size)
	quit()
