extends SceneTree
## M18 expansao: melhorias da propriedade (galinheiro ampliado, despensa da casa). godot --headless --path godot -s res://scripts/tests/melhorias_tests.gd
const Campaign=preload("res://scripts/sim/campaign.gd")
const Save=preload("res://scripts/sim/save_store.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var failures: Array=[]

func check(c: bool,m: String) -> void:
	if not c:
		failures.append(m)
		push_error("FALHA: "+m)

func make():
	return S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})

func wood_up(w,kg: float) -> void:
	var guard: int=0
	while Campaign.qty(w.camp(),"madeira")<kg and guard<120:
		guard+=1
		var best: int=-1
		var bv: float=0.0
		for i in range(w.state.farm.world.cells.size()):
			var v: float=w.state.farm.world.cells[i].soil.get("woodC",0.0)*100.0
			if v>bv:
				bv=v
				best=i
		if best<0 or not w.collect_wood(best).ok:
			break

func _init() -> void:
	await process_frame
	var w=make()
	var c: Dictionary=w.camp()
	# ---- estado inicial e requisitos (NEGATIVOS)
	check(Campaign.max_hens(c)==4 and Campaign.capacity_kg(c)==150.0,"sem melhorias: 4 galinhas e 150 kg")
	var r: Dictionary=w.upgrade("galinheiro_ampliado")
	check(not r.ok and str(r.message).contains("exige"),"NEGATIVO: galinheiro em ruina nao pode ser ampliado (%s)" % r.message)
	r=w.upgrade("inexistente")
	check(not r.ok,"NEGATIVO: melhoria desconhecida")
	r=w.upgrade("despensa_casa")
	check(not r.ok and str(r.message).contains("madeira"),"NEGATIVO: sem madeira a despensa nao inicia (%s)" % r.message)
	check(c.work==null and int(c.money)==500,"falha nao cobra moedas nem inicia obra")
	# ---- despensa: positivo
	wood_up(w,Campaign.UPGRADES.despensa_casa.wood+0.5)
	var wood0: float=Campaign.qty(c,"madeira")
	check(wood0>=5.0,"madeira recolhida para o teste (%.1f)" % wood0)
	var m0: int=int(c.money)
	r=w.upgrade("despensa_casa")
	check(r.ok,"despensa inicia: "+str(r.message))
	check(int(c.money)==m0-80 and absf(Campaign.qty(c,"madeira")-(wood0-5.0))<1e-6,"cobra 80 moedas e 5 kg C de madeira")
	check(c.work!=null and c.work.kind=="upgrade" and Campaign.capacity_kg(c)==150.0,"obra em andamento NAO da o efeito ainda")
	r=w.upgrade("despensa_casa")
	check(not r.ok and str(r.message).contains("obra atual"),"NEGATIVO: duas obras ao mesmo tempo")
	# cancelar devolve 90% das moedas e a madeira
	var rc: Dictionary=Campaign.cancel_work(w.state)
	check(rc.ok and int(c.money)==m0-80+72 and c.work==null,"cancelar devolve 72 de 80 moedas (90%%): saldo %d" % int(c.money))
	check(not Campaign.has_upgrade(c,"despensa_casa") and Campaign.capacity_kg(c)==150.0,"obra cancelada nao entrega a melhoria")
	# refaz e conclui
	r=w.upgrade("despensa_casa")
	check(r.ok,"refaz a despensa: "+str(r.message))
	var guard: int=0
	while c.work!=null and guard<2000:
		guard+=1
		Campaign.progress_work(w.state,10.0)
	check(Campaign.has_upgrade(c,"despensa_casa") and Campaign.capacity_kg(c)==300.0,"despensa concluida: capacidade 300 kg (%.0f)" % Campaign.capacity_kg(c))
	r=w.upgrade("despensa_casa")
	check(not r.ok and str(r.message).contains("já foi"),"NEGATIVO: melhoria duplicada")
	# ---- galinheiro ampliado: precisa do galinheiro reformado; aumenta o teto de galinhas
	c.structures.galinheiro.state="reparado"
	c.money=500
	wood_up(w,8.5)
	r=w.upgrade("galinheiro_ampliado")
	check(r.ok,"galinheiro ampliado inicia com o galinheiro reformado: "+str(r.message))
	check(Campaign.max_hens(c)==4,"antes de concluir: teto 4")
	guard=0
	while c.work!=null and guard<2000:
		guard+=1
		Campaign.progress_work(w.state,10.0)
	check(Campaign.max_hens(c)==8,"galinheiro ampliado: teto 8 galinhas")
	# compra: 5 galinhas passam com a melhoria; 9 nao
	c.money=5000
	c.market.galinha.stock=12.0          # o vendedor tem estoque para o teste (o limite sob teste e o do galinheiro, nao o do vendedor)
	var b5: Dictionary=Campaign.buy(w.state,"galinha",5.0,"melh-5",0)
	check(b5.ok,"comprar 5 galinhas com o galinheiro ampliado: "+str(b5.get("message","")))
	var b9: Dictionary=Campaign.buy(w.state,"galinha",4.0,"melh-9",5)
	check(not b9.ok and str(b9.message).contains("8"),"NEGATIVO: 9a galinha recusada (teto 8): "+str(b9.get("message","")))
	# ---- save/load preserva as melhorias; save antigo (sem 'upgrades') abre com teto base
	var back: Dictionary=JSON.parse_string(JSON.stringify(c))          # o save e JSON: o bloco da campanha volta identico
	check(Campaign.has_upgrade(back,"galinheiro_ampliado") and Campaign.has_upgrade(back,"despensa_casa"),"save/load preserva as duas melhorias")
	check(Campaign.max_hens(back)==8 and Campaign.capacity_kg(back)==300.0,"apos recarregar: teto 8 galinhas e 300 kg")
	var old: Dictionary=c.duplicate(true)
	old.erase("upgrades")
	check(Campaign.max_hens(old)==4 and Campaign.capacity_kg(old)==150.0,"save antigo sem 'upgrades': teto base, sem erro")
	# ---- sprint final: botao de FERRAMENTA separado do botao de contexto; zoom em razao inteira
	var CS=preload("res://scripts/campaign_scene.gd")
	var horta: Array=[{"kind":"talk","label":"Conversar"},{"kind":"plant","label":"Plantar alface"},{"kind":"water","label":"Regar"},{"kind":"sleep","label":"Dormir"}]
	check(CS.pick_tool(horta).kind=="plant","ferramenta do contexto da horta = enxada/plantar")
	check(CS.pick_primary(horta).kind=="talk","botao de acao fica com a acao de contexto (conversar), nao com a ferramenta")
	var so_ferr: Array=[{"kind":"harvest","label":"Colher"},{"kind":"water","label":"Regar"}]
	check(CS.pick_tool(so_ferr).kind=="harvest" and CS.pick_primary(so_ferr).is_empty(),"so ferramentas: botao de acao some, ferramenta mostra Colher")
	check(CS.pick_tool([{"kind":"door","label":"Abrir porta"},{"kind":"sleep","label":"Dormir"}]).is_empty(),"NEGATIVO: porta/dormir nao viram ferramenta")
	check(CS.pick_tool([]).is_empty() and CS.pick_primary([]).is_empty(),"sem acoes: nada aparece")
	check(CS.TOOL_NAMES.plant[0]=="Enxada" and CS.TOOL_NAMES.water[0]=="Regador" and CS.TOOL_NAMES.wood[0]=="Machado" and CS.TOOL_NAMES.fish[0]=="Vara","rotulos das ferramentas")
	var TM=preload("res://scripts/title_menu.gd")
	for win in [Vector2(2340,1080),Vector2(1170,540),Vector2(1920,1080),Vector2(2560,1440)]:
		var sc: float=minf(win.x/640.0,win.y/360.0)
		var d: float=TM.snap_zoom(1.35,win)*sc
		check(absf(d-roundf(d))<0.0001,"zoom 1,35 em %s vira razao inteira (%.3f px de tela por pixel de arte)" % [str(win),d])
		check(absf(1.35*sc-roundf(1.35*sc))>0.005 or win==Vector2(2560,1440),"NEGATIVO: o zoom bruto 1,35 nao era inteiro em %s (%.3f)" % [str(win),1.35*sc])
	# PF-23: plantio/regas devem atingir o canteiro mais próximo.
	var beds: Dictionary={"0":[100,100],"1":[124,100],"2":[200,100]}
	check(CS.nearest_plot(beds,Vector2(123,106))==1,"canteiro vizinho mais proximo vence o primeiro do JSON")
	check(CS.nearest_plot(beds,Vector2(112,106))==0,"empate usa indice menor")
	check(CS.nearest_plot({"1":[124,100],"0":[100,100]},Vector2(112,106))==0,"empate independe da ordem")
	check(CS.nearest_plot(beds,Vector2(400,400))==-1,"fora do alcance nao usa ferramenta")
	check(CS.nearest_plot({},Vector2.ZERO)==-1,"sem canteiros")
	# PF-24: menu cancela gesto, bloqueia toque e nao retoma corrida antiga.
	var ts=preload("res://scripts/touch.gd").new()
	root.add_child(ts)
	ts.move_id=3
	ts.run_id=4
	ts.axis=Vector2.RIGHT
	ts.running=true
	ts.set_blocked(true)
	check(ts.move_id==-1 and ts.run_id==-1 and ts.axis==Vector2.ZERO and not ts.running,"menu cancela movimento e corrida")
	var hits: Array=[0]
	ts.tool_pressed.connect(func(): hits[0]+=1)
	var ev=InputEventScreenTouch.new()
	ev.index=6
	ev.pressed=true
	ev.position=preload("res://scripts/prefs.gd").layout(ts.get_viewport_rect().size).tool
	ts._input(ev)
	check(hits[0]==0,"toque na ferramenta bloqueado enquanto menu esta aberto")
	ts.set_blocked(false)
	ts._input(ev)
	check(hits[0]==1,"ferramenta volta a responder depois de fechar menu")
	# PF-26: todas as culturas do modelo têm escolha explícita; a mesma seleção
	# acompanha o alvo atual e não guarda o índice de um canteiro antigo.
	var choices: Array=[{"kind":"talk"},{"kind":"plant","crop":"lettuce","index":3},{"kind":"plant","crop":"bean","index":3},{"kind":"plant","crop":"carrot","index":3},{"kind":"plant","crop":"tomato","index":3}]
	check(CS.tool_options(choices).size()==4,"quatro culturas selecionaveis, conversa excluida")
	check(CS.pick_tool(choices,"plant:bean").crop=="bean","feijao escolhido explicitamente")
	check(CS.next_tool(choices,"plant:bean").crop=="carrot","troca feijao para cenoura")
	check(CS.next_tool(choices,"plant:tomato").crop=="lettuce","troca circular")
	check(CS.pick_tool([{"kind":"plant","crop":"bean","index":9}],"plant:bean").index==9,"preferencia nao guarda alvo antigo")
	check(CS.pick_tool([{"kind":"water"}],"plant:bean").kind=="water","contexto sem semente usa acao valida")
	check(CS.next_tool([{"kind":"talk"}],"plant:bean").is_empty(),"sem alternativa nao inventa ferramenta")
	var scn=CS.new()
	check(scn.tool_names(choices[3])[1]=="Cenoura","rotulo corresponde a cultura real")
	# O botão de troca tem sinal próprio e não dispara a ferramenta.
	var cycles: Array=[0]
	ts.tool_count=4
	ts.tool_cycle_pressed.connect(func(): cycles[0]+=1)
	var lay: Dictionary=preload("res://scripts/prefs.gd").layout(ts.get_viewport_rect().size)
	ev.position=lay.tool_cycle
	ts._input(ev)
	check(cycles[0]==1 and hits[0]==1,"troca de ferramenta nao executa plantio")
	ts.tool_count=1
	ts._input(ev)
	check(cycles[0]==1,"sem alternativas nao existe toque de troca")
	ts.free()
	# PF-27: timer de obras deriva exclusivamente do estado e mantém limites.
	var CM=preload("res://scripts/campaign_menu.gd")
	check(is_equal_approx(CM.work_fraction({"total":100.0,"remaining":25.0}),0.75),"obra 75% concluida")
	check(CM.work_fraction({"total":100.0,"remaining":120.0})==0.0,"progresso nao negativo")
	check(CM.work_fraction({"total":100.0,"remaining":-2.0})==1.0,"progresso nao excede 100%")
	check(CM.work_time({"remaining":65.0})=="1h 05min no jogo","timer em horas e minutos do jogo")
	check(CM.work_time({"remaining":0.2})=="1 min no jogo","tempo restante arredonda para cima")
	var UK=preload("res://scripts/ui_kit.gd")
	var button: Button=Button.new()
	UK.style_button(button,"tab_on")
	var on: StyleBoxFlat=button.get_theme_stylebox("normal")
	UK.style_button(button,"tab")
	var off: StyleBoxFlat=button.get_theme_stylebox("normal")
	check(on.bg_color!=off.bg_color,"aba selecionada tem estado visual distinto")
	var pressed: StyleBoxFlat=button.get_theme_stylebox("pressed")
	check(pressed.bg_color!=off.bg_color and pressed.border_width_bottom!=off.border_width_bottom,"botao pressionado muda cor e relevo")
	button.free()
	# PF-31: estado visual e estoque correspondem ao alvo escolhido.
	check(CS.plot_caption({"kind":"empty"},"carrot",2.0)=="Canteiro livre • Cenoura: 2 mudas","canteiro livre mostra estoque da muda selecionada")
	check(CS.plot_caption({"kind":"empty"},"tomato",0.0).contains("0 mudas"),"falta de mudas visível antes da ação")
	check(CS.plot_caption({"kind":"ready","crop":"bean"},"",0.0).contains("Pronto para colher"),"colheita pronta explicitada")
	check(CS.plot_caption({"kind":"frozen","crop":"lettuce"},"",0.0).contains("degelo"),"estado congelado tem aviso")
	check(CS.plot_caption({"kind":"growing","crop":"tomato","progress":0.37},"",0.0).contains("37%"),"progresso real do cultivo")
	print("M18_MELHORIAS ",JSON.stringify({"failures":failures.size(),"capacidade":Campaign.capacity_kg(c),"galinhas_max":Campaign.max_hens(c)}))
	if failures.is_empty():
		print("M18_MELHORIAS_OK")
	quit(0 if failures.is_empty() else 1)
