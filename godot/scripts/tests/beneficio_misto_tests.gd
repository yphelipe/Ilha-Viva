extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const B = preload("res://scripts/sim/obras_prop.gd")
const Tx = preload("res://scripts/sim/estoque_tx.gd")
const Cal = preload("res://scripts/sim/calendario_vila.gd")
const UI = preload("res://scripts/ui/beneficio_ui.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool, msg: String) -> void:
	checks+=1
	if not ok:
		falhas+=1
		push_error(msg)

func _init() -> void:
	call_deferred("rodar")

func apontar(s: Object) -> void:
	s.loc="fazenda"
	s.pos=F._centro(Vector2i(45,10))
	s.facing="cima"
	s.tool_idx=D.TOOLS.find("mao")

func nova() -> Object:
	var s=F.new()
	s.clima_forcado="sol"
	s.day=3
	s.gold=480
	s.inv.madeira=10
	s.inv.pedra=6
	s.loc="fazenda"
	s.pos=F._centro(Vector2i(46,9))
	s.facing="cima"
	check(B.encomendar(s,"reforma_cabana").ok,"reforma contratada")
	for _i in range(3):
		s.dormir(false)
	apontar(s)
	check(B.ben_acesso(s)=="","acesso físico à casa reformada")
	return s

func click(ui: Node,id: String) -> void:
	var b: Button=ui.find_child(id,true,false)
	check(b!=null and not b.disabled,"botão "+id)
	if b!=null and not b.disabled:
		b.pressed.emit()

func rodar() -> void:
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(480,270)
	var s=nova()
	s.inv.mandioca=3
	s.inv.leite=2
	s.selecionados={"inv":{"mandioca":{"selecionado":2}}}
	var pre: Dictionary=s.para_dict().duplicate(true)
	for ruim in [{},{"farinha":0},{"farinha":1.5},{"farinha":true},{"fantasma":1},{"farinha":1,"queijo_fresco":2},["farinha"],{"farinha":"1"}]:
		check(not B.ben_iniciar_misto(s,ruim).ok and s.para_dict()==pre,"plano inválido é atômico")
	s.inv.leite=1
	pre=s.para_dict().duplicate(true)
	var p: Dictionary=B.ben_plano_misto(s,{"farinha":1,"queijo_fresco":1})
	check(not p.ok and p.get("faltam",{}).get("leite",0)==1,"falta explícita no lote misto")
	check(not B.ben_iniciar_misto(s,{"farinha":1,"queijo_fresco":1}).ok and s.para_dict()==pre,"não reserva metade")
	s.inv.leite=2
	pre=s.para_dict().duplicate(true)
	s.facing="baixo"
	check(not B.ben_iniciar_misto(s,{"farinha":1,"queijo_fresco":1}).ok,"não produzir longe do gatilho")
	s.facing="cima"
	check(s.para_dict()==pre,"recusa não altera estado")
	p=B.ben_plano_misto(s,{"queijo_fresco":1,"farinha":1})
	check(p.ok and p.reserva=={"mandioca":3,"leite":2} and p.saidas=={"farinha":2,"queijo_fresco":1},"plano de duas receitas")
	check(s.para_dict()==pre,"consulta pura")
	var ui=UI.new()
	root.add_child(ui)
	ui.abrir(s,ThemeDB.fallback_font)
	var salvos: Array=[0]
	ui.salvar_pedido.connect(func()->void:salvos[0]+=1)
	await process_frame
	click(ui,"bancadas_misto")
	click(ui,"misto_mais_farinha")
	click(ui,"misto_mais_queijo_fresco")
	check(s.para_dict()==pre and salvos[0]==0,"rascunho por toques reais não consome")
	click(ui,"misto_confirmar")
	check(s.beneficio.size()==2 and s.inv.mandioca==0 and s.inv.leite==0 and s.selecionados.is_empty(),"reserva atômica preserva qualidade")
	check(salvos[0]==1,"solicita save após reserva")
	check(B.ben_prontos(s)==0 and Cal.info(s,s.day+1).producao=={"farinha":2,"queijo_fresco":1},"calendário lê as saídas reais")
	check(Cal.marcas(Cal.info(s,s.day+1)).contains("B"),"marca da bancada")
	var pre_fila: Dictionary=s.para_dict().duplicate(true)
	check(not B.ben_recolher_selecao(s,[0]).ok and s.para_dict()==pre_fila,"não coleta antecipadamente")
	var salvo=F.new()
	check(salvo.de_dict(JSON.parse_string(JSON.stringify(pre_fila)))=="" and salvo.beneficio==s.beneficio,"recarga da fila")
	s.dormir(false)
	apontar(s)
	ui._gerenciar()
	s.inv.queijo_fresco=Tx.MAX_PILHA
	pre=s.para_dict().duplicate(true)
	check(not B.ben_recolher(s).ok and s.para_dict()==pre,"coleta conjunta ainda é atômica")
	for ruim in [[0,0],[-1],[2],[false],["0"],[],[0.5]]:
		check(not B.ben_recolher_selecao(s,ruim).ok and s.para_dict()==pre,"seleção inválida é atômica")
	var fi: int=-1
	for i in range(s.beneficio.size()):
		if s.beneficio[i].r=="farinha":
			fi=i
	check(fi>=0,"farinha encontrada")
	if fi>=0:
		var antiga: Array=s.beneficio.duplicate(true)
		click(ui,"bancada_recolher_"+str(fi))
		check(s.beneficio.size()==1 and s.beneficio[0].r=="queijo_fresco" and s.inv.farinha==2 and salvos[0]==2,"coleta seletiva libera uma vaga")
		var atual: Dictionary=s.para_dict().duplicate(true)
		ui._recolher_slot(fi,antiga)
		check(s.para_dict()==atual,"callback obsoleto não coleta outra bancada")
	check(Cal.info(s,s.day).producao=={"queijo_fresco":1},"calendário acompanha pendência")
	pre=s.para_dict().duplicate(true)
	check(not B.ben_recolher_selecao(s,[0]).ok and s.para_dict()==pre,"saída cheia continua pronta")
	s.inv.queijo_fresco=0
	ui._gerenciar()
	click(ui,"bancada_recolher_0")
	check(s.beneficio.is_empty() and s.inv.queijo_fresco==1 and salvos[0]==3,"último lote coletado após espaço")
	check(s.prog.stats.get("beneficiou_farinha",0)==2 and s.prog.stats.get("beneficiou_queijo_fresco",0)==1,"descobertas só contam saídas recebidas")
	check(Cal.info(s,s.day).producao.is_empty() and not B.ben_recolher(s).ok,"sem coleta repetida")
	ui.queue_free()
	await process_frame
	# Regressão de integração: técnica de Vola deve valer em qualquer caminho.
	var s2: Object = nova()
	s2.inv.mandioca=5
	var pre2: Dictionary=s2.para_dict().duplicate(true)
	var plano2: Dictionary=B.ben_plano_misto(s2,{"farinha":2})
	check(not plano2.ok and plano2.reserva.mandioca==6 and s2.para_dict()==pre2,"sem técnica dois lotes custam seis")
	s2.prog.stats["beneficiou_farinha"]=4
	pre2=s2.para_dict().duplicate(true)
	plano2=B.ben_plano_misto(s2,{"farinha":2})
	check(plano2.ok and plano2.reserva.mandioca==5 and B.ben_motivo(s2,"farinha",2)=="" and s2.para_dict()==pre2,"prévia mista e simples aplicam Vola sem mutação")
	check(B.insumo(s2,"fuba","milho",2)==6,"aprendizado de farinha não reduz milho")
	var ui2=UI.new()
	root.add_child(ui2)
	ui2.abrir(s2,ThemeDB.fallback_font)
	await process_frame
	click(ui2,"bancadas_misto")
	click(ui2,"misto_mais_farinha")
	click(ui2,"misto_mais_farinha")
	check(s2.para_dict()==pre2 and ui2.confirmacao.reserva.mandioca==5,"rascunho de duas farinhas usa débito correto")
	click(ui2,"misto_confirmar")
	check(s2.inv.mandioca==0 and s2.beneficio.size()==2,"lote misto consome cinco e ocupa duas vagas")
	ui2.queue_free()
	await process_frame
	print("BENEFICIO_MISTO checks=",checks," falhas=",falhas)
	if falhas==0:
		print("BENEFICIO_MISTO_OK")
	quit(int(falhas>0))
