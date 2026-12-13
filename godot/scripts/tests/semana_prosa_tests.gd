extends SceneTree
## Cenário dirigido. Posições e contadores de produção preparados.
## Inscrição, resgate, balcões, conversa e arquivo de partida são os reais.
const F=preload("res://scripts/sim/farm_sim.gd")
const V=F.SemanaVila
const Q=F.Queijaria
const S=F.Secador
const D=preload("res://scripts/ui/dialogo.gd")
var s:=F.new()
var concluidos:=0

func _init():
	call_deferred("rodar")

func quadro():
	s.loc="fazenda"
	s.minute=600
	s.pos=F._centro(Vector2i(60,19))
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(V.Coop.acesso(s))

func balcao(id:String):
	s.loc="mercearia" if id=="lucia" else "oficina"
	s.pos=F._centro(Vector2i(4,8) if id=="lucia" else Vector2i(8,7))
	assert(s.contexto().get("morador")==id and s._perto_do_morador(id),str(s.contexto()))

func recarregar():
	var path:="user://semana_prosa_%d.json"%OS.get_process_id()
	assert(s.salvar(path),F.validar(s.para_dict()))
	var novo:=F.new()
	assert(novo.carregar(path)=="")
	assert(s.prog.stats==novo.prog.stats and s.inv==novo.inv)
	s=novo
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func adiar(id:String):
	assert(not s.conversar_com(id).get("semana",false))
	assert(not s.prog.stats.has(V.COMENTARIO))

func caso(rota:int,premio:int):
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	var id:="lucia" if rota==1 else "bento"
	var outro:="bento" if rota==1 else "lucia"
	quadro()
	assert(V.iniciar(s,rota))
	s.day=5
	if rota==1:
		s.prog.stats.merge({"plantar":4,"colher":4},true)
	else:
		s.prog.stats.merge({Q.OBRA:1,Q.ULTIMA:4,Q.TOTAL:1,Q.DESTINO:1,
			S.BASE:1,S.TETO:1,S.TOTAL:2,S.ULTIMO:4},true)
	assert(V.estado(s)=="premio")
	var invalido:=s.para_dict().duplicate(true)
	invalido.progresso.stats[V.COMENTARIO]=s.day
	assert(F.validar(invalido)!="")
	if premio==2:
		V.ao_dormir(s)
		s.day=9
	quadro()
	assert(V.retirar(s,premio))
	recarregar()
	balcao(outro)
	adiar(outro)
	balcao(id)
	adiar(id) # apresentação
	quadro()
	adiar(id) # fora de alcance
	balcao(id)
	s.pedido={"item":"ovo","qtd":1,"morador":id,"feito":false,"dia":s.day,"prazo":s.day}
	adiar(id)
	s.pedido={}
	assert(s.prog.enfileirar_historia("teo_pesca"))
	adiar(id)
	assert(s.prog.concluir_historia("teo_pesca"))
	if rota==1:
		s.prog.stats.nabos_lucia=1
		assert(s.conversar_com(id).texto.contains("folhas") and not s.prog.stats.has(V.COMENTARIO))
	var antes:=s.inv.duplicate()
	var ouro:=s.gold
	var amizade:int=s.vizinhos.amizades[id].pontos
	var dlg:=D.new()
	root.add_child(dlg)
	dlg.abrir(s,ThemeDB.fallback_font,id)
	await process_frame
	await process_frame
	assert(dlg.texto.text==V.REACOES[rota][premio],dlg.texto.text)
	assert(dlg.texto.text.contains("adubo" if premio==1 else "ração"))
	assert(dlg.texto.text.contains("colheitas" if rota==1 else "prensa"))
	assert(dlg.texto.get_line_count()<=2 and dlg.texto.get_rect().end.y<=dlg.opcoes.position.y)
	dlg.queue_free()
	assert(s.prog.stats[V.COMENTARIO]==s.day)
	recarregar()
	balcao(id)
	assert(not s.conversar_com(id).get("semana",false))
	assert(s.inv==antes and s.gold==ouro and s.vizinhos.amizades[id].pontos==amizade)
	for data in [0,4,s.day+1,4.5,"5",true]:
		var dados:=s.para_dict().duplicate(true)
		dados.progresso.stats[V.COMENTARIO]=data
		assert(F.validar(dados)!="")
	s.day=10
	quadro()
	assert(V.iniciar(s,3-rota) and not s.prog.stats.has(V.COMENTARIO))
	balcao(id)
	adiar(id)
	concluidos+=1

func datas_especiais():
	s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	quadro()
	assert(V.iniciar(s,1))
	s.day=5
	s.prog.stats.merge({"plantar":4,"colher":4},true)
	V.ao_dormir(s)
	balcao("lucia")
	adiar("lucia")
	s.day=12
	quadro()
	assert(V.retirar(s,1))
	balcao("lucia")
	s.day=13
	s.vizinhos.novo_dia(s.day)
	assert(s.feira_aberta())
	adiar("lucia")
	s.day=61
	s.vizinhos.novo_dia(s.day)
	assert(F.Moradores.DADOS.lucia.aniversario==[s.estacao(),s.dia_da_estacao()])
	adiar("lucia")
	s.day+=1
	s.vizinhos.novo_dia(s.day)
	var amizade:int=s.vizinhos.amizades.lucia.pontos
	var r:=s.conversar_com("lucia")
	assert(r.get("semana",false) and r.pontos==20 and s.vizinhos.amizades.lucia.pontos==amizade+20)
	assert(s.conversar_com("lucia").pontos==0 and s.vizinhos.amizades.lucia.pontos==amizade+20)
	concluidos+=1

func rodar():
	for rota in [1,2]:
		for premio in [1,2]:
			await caso(rota,premio)
	datas_especiais()
	if concluidos!=5:
		quit(1)
		return
	print("SEMANA_PROSA_OK")
	quit()
