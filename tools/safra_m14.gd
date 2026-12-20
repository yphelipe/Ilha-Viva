extends "rota_baunilha.gd"
## Reúne a compra no balcão e a prova de cultivo da Encosta.
## Compara duas escolhas sobre o mesmo arquivo sem somar as receitas.
func pressionar(nome:String):
	var botao:Button=m.find_child(nome,true,false)
	assert(botao and botao.is_visible_in_tree() and not botao.disabled,nome)
	for baixo in [true,false]:
		var ev:=InputEventMouseButton.new()
		ev.button_index=MOUSE_BUTTON_LEFT
		ev.position=botao.get_global_rect().get_center()
		ev.pressed=baixo
		root.push_input(ev,true)
	await quadros(6)

func sementes():
	await trecho(Vector2i(50,18))
	esperar(485)
	await entrar("mercearia",8)
	await eixo(Vector2.LEFT,7)
	await mirar()
	acao()
	await quadros(8)
	var saldo:int=s.gold
	await pressionar("tile_semente_milho")
	await comparar("janela")
	await pressionar("voltar_semente")
	assert(s.gold==saldo and not s.inv.get("semente_milho",0))
	await pressionar("item_semente_milho")
	assert(s.gold==saldo-140 and s.inv.semente_milho==5)
	await pressionar("fechar")
	reabrir()
	await eixo(Vector2.RIGHT,8)
	await rua()
	print("M14_SEMENTES ",s.avatar," saldo=",s.gold)

func simples():
	await trecho(Vector2i(58,28))
	await entrar("padaria",13)
	await eixo(Vector2.UP,10)
	await eixo(Vector2.LEFT,12)
	await eixo(Vector2.UP,6)
	await eixo(Vector2.LEFT,3)
	assert(s.celula()==Vector2i(3,6))
	await eixo(Vector2.RIGHT,9)
	await limite()
	await usar_broa("assar")
	assert(B.estado(s,B.FORNO)==1 and not s.inv.get("fuba",0))
	await aguardar(B.FORNO)
	lotacao("broa")
	# O relógio de prova avança em passos fixos. O aviso usa tempo de parede.
	await create_timer(1.2).timeout
	await mirar()
	assert(s.contexto().op=="tirar")
	await comparar("simples")
	await usar_broa("tirar")
	await eixo(Vector2.RIGHT,12)
	await eixo(Vector2.DOWN,10)
	await eixo(Vector2.RIGHT,16)
	await rua()
	await trecho(Vector2i(52,18))
	analogico(Vector2.RIGHT)
	await quadros(3)
	soltar()
	await quadros(8)
	var antes:int=s.gold
	var preco:int=s.contexto().preco
	await usar_broa("vender")
	assert(preco>0 and s.gold==antes+preco and s.inv.mel_serra==1 and not s.inv.get("broa",0))
	assert(s.contexto().tipo!="broa")
	print("M14_VENDA_SIMPLES ",s.avatar," valor=",preco)

func rodar():
	var modo:="historia" if OS.get_environment("ROTA_AVATAR")=="masculino" else "vida_livre"
	s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.avatar=OS.get_environment("ROTA_AVATAR")
	arquivo="user://receitas_"+s.avatar+".json"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	if s.loc=="casa":await sair()
	await sementes()
	await horta()
	await encosta()
	await amanhecer()
	await mel()
	await amanhecer()
	assert(s.inv.milho==3 and s.inv.mel_serra==1 and s.inv.baunilha==1)
	await moagem()
	assert(s.inv.fuba==2 and s.loc=="fazenda")
	var bifurcacao:=arquivo+".moagem"
	assert(s.salvar(bifurcacao))
	var saldo:int=s.gold
	await simples()
	assert(s.carregar(bifurcacao)=="" and s.gold==saldo and s.inv.fuba==2 and s.inv.mel_serra==1)
	m.world.redesenhar()
	await quadros(12)
	await padaria()
	assert(s.loc=="fazenda" and s.celula()==CASA and s.prog.stats[Orquidea.PAGO]==7)
	print("M14_SAFRA_OK ",s.avatar," ",modo," passos=",passos," dia=",s.day," ouro=",s.gold)
	await encerrar()
	quit()
