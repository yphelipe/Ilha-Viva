extends "rota_cabo.gd"

func cruzar_ate(dir:Vector2,col:int):
	analogico(dir)
	for i in 70:
		await quadros(1)
		assert(s._pe_livre(s.pos))
		if (s.pos.x-col*16-8)*dir.x>=-1: break
	soltar()
	assert(s.celula().x==col,str(s.pos))
	await quadros(4)

func atravessar():
	await trecho(Vector2i(100,42))
	await cruzar_ate(Vector2.LEFT,95)
	for dir in [Vector2.UP,Vector2.DOWN]:
		analogico(dir)
		await quadros(18)
		soltar()
		assert(s.celula().y==(41 if dir.y<0 else 42) and s._pe_livre(s.pos),str(s.pos))
		var borda:Vector2=s.pos
		analogico(dir)
		await quadros(5)
		soltar()
		assert(s.pos==borda)
		print("LATERAL ",s.pos)
	assert(m.world.fibras.guarda.is_visible_in_tree())
	await comparar("ponte")
	conferir_save()
	var pe:Vector2=s.pos
	await encerrar()
	m=Main.new()
	await continuar_slot()
	assert(pe.distance_to(s.pos)<0.1)
	await cruzar_ate(Vector2.LEFT,90)
	await comparar("cabeceira")
	await cruzar_ate(Vector2.RIGHT,100)
	assert(s.celula().x==100)
	print("PONTE_OK ",s.avatar)

const B=F.Fibras
const K:=Vector2i(101,42)
const G:=Vector2i(85,42)
const C:=Vector2i(73,48)

func reabrir():
	conferir_save()
	var local:String=s.loc
	var antes:int=B.fase(s)
	await encerrar()
	m=Main.new()
	await continuar_slot()
	assert(s.loc==local and antes==B.fase(s) and s._pe_livre(s.pos))

func ver_diario_fibras(id:String):
	m._abrir_menu("diario")
	await quadros(5)
	var menu=m.get_child(-1)
	assert(B.pista(s) in menu.status.text)
	await gravar(id)
	menu.fechar_menu()
	await quadros(8)

func conversar(id:String,f:int,alvo:int,proximo:int):
	var kanto:=id=="kanto"
	var base:=6 if kanto else 7
	await eixo(Vector2.RIGHT,alvo)
	await eixo(Vector2.UP,7)
	await mirar()
	for i in 260:
		if s.contexto().tipo=="falar_"+id: break
		await quadros(1)
	assert(s.contexto().tipo=="falar_"+id and B.fase(s)==f,str(s.contexto()))
	assert(not s._pe_livre(s.kanto.pos if kanto else s.bako.pos))
	acao()
	await quadros(6)
	var dlg=m.get_child(-1)
	assert(dlg is Conversa and dlg.retrato.texture and dlg.id==id)
	var btn=dlg.opcoes.get_node("trocar_fibras")
	var inicio:int=s.inv.get("adubo",0)
	if f==B.TROCAR:
		# A prova negativa ocorre numa cópia isolada do save, sem alterar a partida.
		conferir_save()
		var copia=F.new()
		assert(copia.carregar(arquivo)=="")
		copia.kanto.pos=s.kanto.pos
		copia.inv.adubo=2147483646
		var st:Dictionary=copia.prog.stats.duplicate()
		assert("espaço" in B.conversar(copia,id,f,copia.day))
		assert(copia.inv.adubo==2147483646 and copia.prog.stats==st)
		st.erase("fibra_seca")
		assert(not B.validar(st,s.day))
		print("FIBRAS_LIMITE_OK ",s.avatar)
	btn.pressed.emit()
	btn.pressed.emit()
	await quadros(8)
	dlg.texto.visible_ratio=1
	assert(B.fase(s)==proximo and btn.disabled,dlg.texto.text)
	assert(s.inv.get("adubo",0)==inicio+(3 if f==B.TROCAR else 0))
	await comparar(id+"_"+str(f))
	dlg.fechar_menu()
	await quadros(9)
	conferir_save()
	await eixo(Vector2.DOWN,8)
	await eixo(Vector2.LEFT,base)
	await rua()

func executar(f:int,depois:int):
	await mirar()
	var ctx:Dictionary=s.contexto()
	assert(ctx.get("etapa")==f,str(ctx))
	acao()
	acao()
	await quadros(12)
	assert(not B.usar(s,ctx).ok and B.fase(s)==depois,str(s.contexto()))
	conferir_save()
	print("FIBRAS_ETAPA ",s.day," ",f," -> ",depois)

func galpao(f:int):
	await trecho(G)
	await entrar("secagem",8)
	await eixo(Vector2.RIGHT,10)
	await eixo(Vector2.UP,7)
	await mirar()
	var v=m.world.fibras
	var pendurar:=f==B.PENDURAR
	assert(v.seco.is_visible_in_tree()!=pendurar and not v.umido.visible)
	await comparar("vazio" if pendurar else "pronto")
	if not pendurar and OS.has_environment("FIBRA_SLOT"):
		conferir_save()
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("FIBRA_SLOT"))==OK)
	await executar(f,B.MOLHADA if pendurar else B.AULA)
	assert(not v.seco.visible and v.umido.visible==pendurar)
	if pendurar:
		await comparar("umido")
		await reabrir()
		await ver_diario_fibras("diario")
	await eixo(Vector2.DOWN,8)
	await eixo(Vector2.LEFT,7)
	await rua()

func rodar():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://fibras_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	if s.loc=="casa": await sair()
	await mapa("ponte_fibras")
	await atravessar()
	await trecho(K)
	await entrar("tinturaria",8)
	await conversar("kanto",B.CONVITE,15,B.CORTAR)
	await trecho(Vector2i(87,42))
	await comparar("bifurcacao")
	await mapa("juncal")
	await trecho(B.JUNCO+Vector2i.DOWN)
	await comparar("junco")
	await executar(B.CORTAR,B.PENDURAR)
	await comparar("broto")
	await galpao(B.PENDURAR)
	await dormir()
	await sair()
	await mapa("secagem")
	await galpao(B.RETIRAR)
	await mapa("trancado")
	await trecho(C)
	await comparar("varanda")
	await entrar("trancado",8)
	if OS.has_environment("FIBRA_SLOT"):
		conferir_save()
		assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(arquivo),OS.get_environment("FIBRA_SLOT")+".bako.json")==OK)
	await comparar("bako")
	await conferir_marcha()
	await conversar("bako",B.AULA,10,B.REPOUSO)
	await dormir()
	await sair()
	await trecho(C)
	await entrar("trancado",8)
	await eixo(Vector2.LEFT,3)
	await eixo(Vector2.UP,7)
	await executar(B.TRANCAR,B.TROCAR)
	await comparar("faixa")
	await reabrir()
	await eixo(Vector2.DOWN,8)
	await eixo(Vector2.RIGHT,7)
	await rua()
	await trecho(K)
	await entrar("tinturaria",8)
	await conversar("kanto",B.TROCAR,15,B.AMANHA)
	await reabrir()
	assert(s.prog.stats[B.TOTAL]==1)
	await dormir()
	await sair()
	assert(B.fase(s)==B.CONVITE)
	print("FIBRAS_OK ",s.avatar," ",s.day," ",s.inv.get("adubo",0))
	await encerrar()
	quit()

# Prova com instâncias visíveis na tela. Não basta que o arquivo exista no APK.
func comparar(nome:String):
	await super.comparar(nome)
	var presentes:Array[String]=[]
	for classe in ["Sprite2D","TextureRect"]:
		for node in m.find_children("*",classe,true,false):
			if not node.is_visible_in_tree() or node.texture==null: continue
			var caminho:String=node.texture.resource_path
			if not (caminho.ends_with("_enseada_fibras.png") or caminho.begins_with("res://art/sprites/r92_secagem_") or caminho.begins_with("res://art/sprites/r92_trancado_") or caminho.get_file() in ["r92_varanda_bako.png","r92_brisa.png"]): continue
			var local:Rect2=node.get_rect() if classe=="Sprite2D" else Rect2(Vector2.ZERO,node.size)
			var tela:Rect2=node.get_global_transform_with_canvas()*local
			if root.get_visible_rect().intersects(tela) and caminho not in presentes:
				presentes.append(caminho)
	preload("prova_piso_pixel.gd").registrar(m,s,root.get_visible_rect(),presentes,"_enseada_fibras.png")
	print("FIBRAS_VISTA ",nome," ",JSON.stringify(presentes))

# Bako faz a ida e a volta sem intervenção do teste. A posição do pé
# é medida no alfa de cada textura, inclusive quando o ciclo é espelhado.
func conferir_marcha():
	var v=m.world.fibras
	var poses:Dictionary={}
	for n_zoom in [1,2]:
		root.size=Vector2i(576,270)*n_zoom
		await process_frame
		await quadros(6)
		m.world.camera.force_update_scroll()
		var vistos:Dictionary={}
		var ciclo:Dictionary={}
		var filme:=OS.get_environment("BAKO_FILME") if n_zoom==2 else ""
		for i in 250:
			var antes:Vector2=s.bako.pos
			await quadros(1)
			var sp:Sprite2D=v.pose
			var tex:Texture2D=sp.texture
			assert(sp.is_visible_in_tree() and root.get_visible_rect().has_point(sp.get_global_transform_with_canvas()*Vector2(12,16)))
			assert(s._pe_livre(s.pos) and not s._pe_livre(s.bako.pos))
			var recurso:=tex.resource_path
			if s.bako.andando:
				assert(sp.flip_h==(s.bako.pos.x>antes.x))
				ciclo[str(sp.flip_h)+recurso]=true
			var primeira:=not vistos.has(recurso)
			if primeira or filme!="":
				await process_frame
				await RenderingServer.frame_post_draw
				var im:=root.get_texture().get_image()
				assert(im.get_size()==root.size)
				if filme!="": assert(im.save_png(filme.path_join("%04d.png"%i))==OK)
				if primeira:
					var caixa:=tex.get_image().get_used_rect()
					assert(sp.position.y+caixa.end.y==0 and caixa.size.y in [29,30],str(caixa))
					var nome:=recurso.get_file().trim_suffix("_enseada_fibras.png")
					assert(im.save_png(saida.path_join("p_"+nome+"_"+str(n_zoom)+"x.png"))==OK)
					vistos[recurso]=true
					poses[nome]=recurso
		assert(ciclo.size()==10 and vistos.size()==9,str(vistos))
	for nome in poses:
		print("FIBRAS_VISTA p_",nome," ",JSON.stringify([poses[nome]]))
	print("BAKO_OK ",s.avatar," poses=",poses.size()," lados=2")
	root.size=Vector2i(1170,540)
	await process_frame
	await quadros(5)
