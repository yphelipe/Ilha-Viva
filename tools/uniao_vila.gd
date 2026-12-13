extends "semana_vila_mm50.gd"
## Regressão dirigida. Estoque, gotejo e posições preparados. Os toques do
## quadro passam pela janela e o menu grava pela função de saída do editor.
const Menu=preload("res://scripts/ui/menu_jogo.gd")
const Piso=preload("res://scripts/sim/passagens_roca.gd")
const I=F.Irrigacao
const PEDRAS:=[73,72,72,72,72,72]
var gravacoes:=0
var casos:=0

func plantar_vaso(via:int):
	# Na MM52 não existe vaso. A leitura pela MM54 não deve inventar um.
	if not ResourceLoader.exists("res://scripts/sim/janela.gd"):
		return
	var j=load("res://scripts/sim/janela.gd")
	var cu:="tomate" if via==1 else "abobora"
	s.inv[cu]=1
	s.loc="casa"
	s.pos=F._centro(Vector2i(7,4))
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.facing="cima"
	assert(j.agir(s,via-1,"vazio",cu)=="")
	assert(j.estado(s,via-1)=="regado")

func verificar_vaso(via:int,etapa:int):
	var j=load("res://scripts/sim/janela.gd")
	var i:=via-1
	var cu:="tomate" if via==1 else "abobora"
	assert(j.estado(s,1-i)=="vazio")
	if OS.get_environment("UNIAO_ORIGEM")=="legado":
		assert(j.estado(s,i)=="vazio" and j.total(s)==0)
		return
	assert(j.cultura(s,i)==cu)
	assert(j.estado(s,i)==["regado","seco","pronto"][etapa])
	if etapa==0: return
	s.loc="casa"
	s.pos=F._centro(Vector2i(7,4))
	s.tool_idx=F.Defs.TOOLS.find("mao")
	s.facing="cima"
	var antes:=V.avancos(s.prog.stats)
	var item:String=F.Defs.CROPS[cu].semente_item
	var n:int=s.inv.get(item,0)
	var estado:String=j.estado(s,i)
	assert(j.agir(s,i,estado,cu)=="")
	assert(j.agir(s,i,estado,cu)!="")
	assert(s.inv.get(item,0)==n+(3 if etapa==2 else 0))
	assert(V.avancos(s.prog.stats)==antes and j.total(s)==etapa-1)

func conferir_diario():
	var antes:=s.para_dict().duplicate(true)
	var menu:=Menu.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("diario")
	var btn:Button=menu.find_child("abrir_semana_diario",true,false)
	assert(btn!=null and not btn.disabled)
	btn.pressed.emit()
	await process_frame
	assert(menu.aba=="semana" and menu.find_child("semana_prensa",true,false)!=null)
	assert(menu.find_child("semana_secador",true,false)!=null and s.para_dict()==antes)
	menu.fechar_menu()
	await process_frame

# O segundo processo não herda nenhum objeto de simulação.
func arquivo(via:int)->String:
	return "user://mm54_teste_uniao_via%d.json"%via

func remover(path:String):
	for sufixo in ["",".bak",".tmp"]:
		var completo:=ProjectSettings.globalize_path(path+sufixo)
		if FileAccess.file_exists(completo):
			assert(DirAccess.remove_absolute(completo)==OK)

func desenhar_e_reabrir():
	var path:=arquivo(casos+1)
	assert(not FileAccess.file_exists(path),"Teste requer diretório de dados isolado")
	var menu:=Menu.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu.gravar_caminhos=func():
		gravacoes+=1
		return s.salvar(path)
	menu._ir("caminhos")
	for id in ["padrao_1","piso_6_12"]:
		var b:Button=menu.corpo.get_node(id)
		var toque:=InputEventScreenTouch.new()
		toque.pressed=true
		toque.position=b.size*0.5
		b.gui_input.emit(toque)
	assert(Piso.ler(s)==PEDRAS)
	menu.fechar_menu()
	await process_frame
	var novo:=F.new()
	assert(gravacoes==casos+1 and novo.carregar(path)=="")
	assert(novo.prog.stats==s.prog.stats and novo.inv==s.inv and novo.energy==s.energy)
	assert(novo.irrigacao.agua==6 and Piso.ler(novo)==PEDRAS)
	assert(Q.estado(novo)=="curando" and V.estado(novo)=="ativo")
	s=novo

func partida(via:int):
	root.content_scale_size=Vector2i(480 if via==1 else 585,270)
	root.size=root.content_scale_size*2
	s=F.nova_carreira_configurada(F.Perfis.criar("historia" if via==1 else "vida_livre","classico",true))
	s.avatar="feminino" if via==1 else "masculino"
	s.prog.melhorias.irrigacao=1
	s.inv.merge({"madeira":6,"pedra":3},true)
	plantar_vaso(via)
	s.inv.merge({"nabo":8} if via==1 else {"carpa":8,"flor":4},true)
	quadro()
	await abrir()
	await tocar("semana_troca")
	await tocar("troca_opcao_"+str(via))
	await tocar("troca_confirmar")
	await tocar("troca_voltar")
	await tocar("semana_rota_2")
	q.queue_free()
	await process_frame
	assert(s.prog.stats[V.VIA]==via and s.inv.milho==2 and s.inv.queijo_fresco==1)
	var mao:=F.Defs.TOOLS.find("mao")
	var antes:int=s.energy
	usar(I.BICA,false,mao)
	assert(s.irrigacao.agua==6 and s.energy==antes-2)
	usar(Q.PRENSA,false,mao)
	usar(Q.PRENSA,false,mao)
	usar(S.ESQ,true,mao)
	usar(S.DIR,true,mao)
	usar(S.ESQ,true,mao)
	await desenhar_e_reabrir()
	casos+=1

func retomar(via:int):
	root.content_scale_size=Vector2i(480 if via==1 else 585,270)
	root.size=root.content_scale_size*2
	s=F.new()
	assert(s.carregar(arquivo(via))=="")
	assert(s.avatar==("feminino" if via==1 else "masculino"))
	assert(s.prog.stats[V.VIA]==via and s.irrigacao.agua==6 and Piso.ler(s)==PEDRAS)
	assert(Q.estado(s)=="curando" and V.estado(s)=="ativo")
	verificar_vaso(via,0)
	await conferir_diario()
	var mao:=F.Defs.TOOLS.find("mao")
	for i in 2:
		s.dormir(false)
		verificar_vaso(via,i+1)
		usar(S.ESQ,true,mao)
		if i==0:
			usar(S.ESQ,true,mao)
			reabrir()
	usar(Q.PRENSA,false,mao)
	usar(Q.LOJA,false,mao)
	assert(V.estado(s)=="premio" and V.avancos(s.prog.stats)==[1,2])
	quadro()
	var saldo:int=s.inv.racao
	await abrir()
	await tocar("semana_premio_2")
	var texto:=bilhete("bento","Queijo","ração")
	q.queue_free()
	await process_frame
	assert(s.inv.racao==saldo+8 and not V.retirar(s,2))
	# No primeiro dia da outra semana, o bilhete antigo e a troca ocupam
	# o mesmo cabeçalho. Verificar os retângulos e os dois destinos por toque.
	for i in 5: s.dormir(false)
	quadro()
	reabrir()
	assert(V.estado(s)=="livre" and s.irrigacao.agua==6 and Piso.ler(s)==PEDRAS)
	var anterior:=s.para_dict().duplicate(true)
	await abrir()
	var troca:Button=q.painel.get_node("semana_troca")
	var carta:Button=q.painel.get_node("semana_bilhete")
	var voltar:Button=q.painel.get_node("semana_voltar")
	for a in [troca,carta,voltar]:
		for b in q.painel.get_children():
			if a!=b and b.visible:
				assert(not a.get_rect().intersects(b.get_rect()),str([a.name,b.name,a.get_rect(),b.get_rect()]))
	await tocar("semana_troca")
	assert(not q.painel.has_node("troca_confirmar") and not q.painel.has_node("troca_opcao_1"))
	await tocar("troca_voltar")
	await tocar("semana_bilhete")
	assert(bilhete("bento","Queijo","ração")==texto)
	assert(not V.trocar(s,via) and not V.trocar(s,3-via) and not V.retirar(s,2))
	assert(s.para_dict()==anterior and s.inv.racao==saldo+8)
	remover(arquivo(via))
	q.queue_free()
	await process_frame
	casos+=1

func rodar():
	var fase:=OS.get_environment("UNIAO_MM54")
	if fase not in ["gravar","retomar"] or OS.get_environment("UNIAO_ORIGEM") not in ["legado","atual"]:
		push_error("Use tools/test_uniao_vila.sh para isolar os dois processos.")
		quit(1)
		return
	for via in [1,2]:
		if fase=="gravar":
			await partida(via)
		else:
			await retomar(via)
	var contadores:=[casos,gravacoes,recargas,salvos]
	var esperado:=[2,2,0,4] if fase=="gravar" else [2,0,4,2]
	if contadores!=esperado:
		push_error(str([fase,contadores,esperado]))
		quit(1)
		return
	print("UNIAO_MM54_OK ",fase," partidas=",casos," gravacoes_editor=",gravacoes," recargas_adicionais=",recargas," toques_quadro=",toques)
	quit(0)
