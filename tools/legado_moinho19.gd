extends "rotas_oito_ilha.gd"
## qa_legado_moinho19.sh produz três saves naturais com o código real
## da revisão anterior. A revisão seguinte abre somente cópias via Continuar.
const PORTA := Vector2i(75,7)
const RUA := Vector2i(75,8)
const MOEGA := Vector2i(10,7)
const CAMPOS := ["carreira","dia","ouro","inv","energia","agua","solo","entregas","obras","galinhas","aves","gado","silo","vagas","ovos","pintos","chocando"]
var diretorio := OS.get_environment("SAVES19")
var gravar := OS.get_environment("LEGADO19") == "gravar"
var inicial:Dictionary
var arquivos := 0

func preservar():
	var agora:Dictionary=JSON.parse_string(JSON.stringify(s.para_dict()))
	for chave in CAMPOS:
		assert(agora.has(chave) and agora[chave]==inicial[chave],str([chave,agora.get(chave),inicial.get(chave)]))
	assert(s.day==72 and s.avatar==avatar and s.carreira.modo==modo and s.gold==252)
	assert(s.galinhas==1 and s.bando.birds.size()==1 and s.gado.size()==1 and s.rebanho.donos[0].ativo)
	assert(s.inv.semente_nabo==12 and s.inv.pedra==2 and s.entregas.is_empty())
	assert(s._pe_livre(s.pos) and s.lay.mundo.destinos.size()==50)

func carregar(nome:String,local:String):
	if m!=null and is_instance_valid(m):
		await preload("encerrar_m08.gd").liberar(m)
	var origem:=diretorio.path_join(nome+".json")
	var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(origem))
	if inicial.is_empty():inicial=d
	slot="user://legado19_%s_%d.json"%[nome,OS.get_process_id()]
	assert(not FileAccess.file_exists(slot))
	assert(DirAccess.copy_absolute(origem,ProjectSettings.globalize_path(slot))==OK)
	await iniciar()
	assert(m.pausado and m.titulo!=null)
	for b:Button in m.titulo.find_children("*","Button",true,false):
		if b.text=="Continuar":
			await botao(b)
			break
	s=m.sim
	assert(not m.pausado and s.loc==local and s.loc==d.loc)
	assert(s.pos.is_equal_approx(Vector2(d.pos[0],d.pos[1])) and s.facing==d.facing,str([nome,s.pos,d.pos,s.facing,d.facing]))
	preservar()
	arquivos+=1
	print("LEGADO19_ABRIU ",avatar," ",controle," ",nome," ",s.loc," pe=",s.pos," sha256=",FileAccess.get_sha256(origem))
	await passar(3)

func guardar(nome:String):
	var destino:=diretorio.path_join(nome+".json")
	assert(gravar and not FileAccess.file_exists(destino))
	preservar()
	assert(m._salvar_sessao())
	assert(DirAccess.copy_absolute(ProjectSettings.globalize_path(slot),destino)==OK)
	print("LEGADO19_GRAVOU ",nome," ",s.loc," pe=",s.pos," sha256=",FileAccess.get_sha256(destino))

func ponte_vila():
	for x in [42,43]:
		assert(via.has(Vector2i(x,20)) or via.has(Vector2i(x,21)),str(via))
	ponte+=1

func chegar():
	await ferramenta("mao")
	await sair()
	dia_rota=s.day
	await placa(1,"guiar",polo(1))
	ponte_vila()
	await placa(2,"moinho",RUA)
	preservar()
	assert(s.celula()==RUA and s.lay.sala_aberta("moinho",s.minute))

func entrar_moinho():
	var p:Dictionary=s.lay.portal_sala("moinho")
	assert(s.loc=="fazenda" and s.celula()==p.retorno and p.retorno==RUA)
	assert(p.portas.has(PORTA) and s.lay.bloqueada(PORTA+Vector2i.UP))
	await andar(PORTA,"moinho",p.entrada)
	await andar(Vector2i(3,7),"moinho",Vector2i(3,7))
	await andar(MOEGA,"moinho",MOEGA)
	await frente()
	assert(s.alvo()==MOEGA+Vector2i.UP and not s._pe_livre(Farm._centro(s.alvo())))
	assert(s.contexto().tipo=="ler" and "Moega" in s.contexto().rotulo,str(s.contexto()))
	tocar(m.touch.rect_a.get_center())
	await passar(6)
	assert(m.hud.leitura.is_visible_in_tree() and s.contexto().texto in m.hud.leitura.text)
	preservar()

func voltar():
	var p:Dictionary=s.lay.portal_sala("moinho")
	assert(s.loc=="moinho" and s.celula()==MOEGA)
	await andar(Vector2i(3,7),"moinho",Vector2i(3,7))
	await andar(p.entrada,"moinho",p.entrada)
	await andar(p.saidas[0],"fazenda",RUA)
	assert(m.trajeto.pontos.is_empty())
	preservar()

func rodar():
	assert(avatar in ["masculino","feminino"] and controle in ["analogico","toque"])
	assert(diretorio.is_absolute_path())
	root.size=Vector2i(585,270)
	await process_frame
	seed(1912)
	await carregar("casa","casa")
	await chegar()
	if gravar:guardar("rua")
	else:await carregar("rua","fazenda")
	await entrar_moinho()
	if gravar:guardar("moega")
	else:
		await carregar("moega","moinho")
		preservar()
		await voltar()
		await entrar_moinho()
		await recarregar(false)
		await voltar()
		await placa(1,"guiar",polo(1))
		await placa(0,"guiar",polo(0))
		ponte_vila()
		await andar(Vector2i(7,7),"casa",s.lay.portal_sala("casa").entrada)
		await recarregar(false)
		preservar()
		assert(arquivos==3 and recargas==2 and ponte==2 and s.loc=="casa")
	assert(Arte.faltando.is_empty(),str(Arte.faltando))
	print("LEGADO19_OK ",avatar," ",controle," arquivos=",arquivos," recargas=",recargas," travessias=",ponte," celulas_rua=",celulas," quadros_rua=",quadros," toques=",toques," local=",s.loc," galinhas=",s.galinhas," gado=",s.gado.size()," ouro=",s.gold)
	await preload("encerrar_m08.gd").liberar(m)
	quit()
