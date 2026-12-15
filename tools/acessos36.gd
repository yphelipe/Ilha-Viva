extends "rota36.gd"
## Duas carreiras do spawn ao pomar e de volta, sem reposicionar os pés.
func toque_chao(c:Vector2i):
	m.world.camera.force_update_scroll()
	var p:Vector2=m.world.get_global_transform_with_canvas()*(Vector2(c*16)+Vector2(8,8))
	assert(root.get_visible_rect().has_point(p) and m.touch.seletor_slot.call(p)<0,str([p,c]))
	dedo(p,true)
	dedo(p,false)
	for i in 120:
		await quadros(1)
		assert(s._pe_livre(s.pos))
		if m.trajeto.pontos.is_empty(): break
	await quadros(3)
	print("TOQUE ",c," -> ",s.loc,s.celula(),s.contexto().tipo)
	assert(m.trajeto.pontos.is_empty())

func marcha(d:Vector2,y:int):
	analogico(d)
	for t in 54:
		await quadros(1)
		assert(s._pe_livre(s.pos))
		if s.celula().y==y and (s.pos.y-(y*16+13))*d.y>=0: break
	soltar()
	await quadros(2)
	print("MARCHA ",s.loc,s.pos,s.celula())
	assert(s.celula().y==y)

func ida_volta(x:int,norte:int,sul:int):
	var a:=Vector2i(x,norte)
	var b:=Vector2i(x,sul)
	await trecho(a)
	await toque_chao(b)
	assert(s.celula()==b)
	await toque_chao(a)
	assert(s.celula()==a)
	# Sete pixels fora do eixo. O pé de dez não cabe em dezesseis.
	analogico(Vector2.LEFT)
	await quadros(2)
	soltar()
	await marcha(Vector2.DOWN,sul)
	if x==24:
		analogico(Vector2.RIGHT)
		await quadros(3)
		soltar()
		assert(s.pos.x>395 and s.pos.x<400)
	await marcha(Vector2.UP,norte)
	assert(s.celula()==a)
	conferir_save()

func rodar():
	var modo:="historia" if OS.get_environment("ROTA_AVATAR")=="masculino" else "vida_livre"
	s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://acessos36_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.6).timeout
	if s.loc=="casa": await sair()
	await trecho(CASA)
	await toque_chao(Vector2i(8,7))
	assert(s.loc=="casa")
	await toque_chao(Vector2i(3,4))
	await toque_chao(Vector2i(3,4))
	assert(s.contexto().tipo=="dormir" and s.day==1)
	await comparar_hud("cama_alcance")
	await toque_chao(Vector2i(8,11))
	assert(s.loc=="fazenda" and s.day==1)
	await ida_volta(19,16,20)
	await ida_volta(24,53,57)
	await trecho(CASA)
	analogico(Vector2.LEFT)
	await quadros(2)
	soltar()
	await entrar("casa",6)
	analogico(Vector2.LEFT)
	for t in 28:
		await quadros(1)
		if s.celula().x==5: break
	soltar()
	analogico(Vector2.UP)
	await quadros(2)
	soltar()
	assert(s.contexto().tipo=="dormir" and s.day==1)
	acao()
	await quadros(8)
	assert(s.day==2)
	reabrir()
	analogico(Vector2.RIGHT)
	for t in 40:
		await quadros(1)
		if s.pos.x>=135: break
	soltar()
	await rua()
	assert(s.day==2)
	print("ACESSOS36_OK ",modo," ",s.avatar," toque e analógico, sono confirmado e retorno")
	await encerrar()
	quit()
