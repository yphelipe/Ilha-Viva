extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const C = preload("res://scripts/sim/cooperativa_vila.gd")
const Q = preload("res://scripts/ui/quadro_povoado.gd")
const Tx = preload("res://scripts/sim/estoque_tx.gd")
var checks := 0
var falhas := 0
func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		falhas+=1
		push_error(msg)

func _init() -> void:
	call_deferred("rodar")

func apontar(s: Object) -> bool:
	s.loc="fazenda"
	s.tool_idx=D.TOOLS.find("mao")
	s.minute=600
	for o in s.lay.objects:
		if o.id!="vquadro":
			continue
		for g in o.gatilhos:
			var alvo := Vector2i(int(o.x)+int(g.dx),int(o.y)+int(g.dy))
			for dir in D.DIRS:
				s.pos=F._centro(alvo-Vector2i(D.DIRS[dir]))
				s.facing=String(dir)
				if C.acesso(s):
					return true
	return false

func click(q: Node,nome: String) -> void:
	var b: Button=q.find_child(nome,true,false)
	check(b!=null and not b.disabled,"botão "+nome)
	if b!=null and not b.disabled:
		b.pressed.emit()

func rodar() -> void:
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(480,270)
	var s=F.new()
	s.inv.nabo=5
	s.inv.tomate=2
	s.inv.flor=3
	s.selecionados={"inv":{"nabo":{"selecionado":4}}}
	var inicial: Dictionary=s.para_dict().duplicate(true)
	check(not C.doar(s,"horta",0,0) and s.para_dict()==inicial,"não doar remotamente")
	check(apontar(s),"acesso ao quadro real")
	check(not C.trocar(s,"horta"),"troca ainda bloqueada")
	check(C.motivo_doar(s,"horta",0,1)=="Faltam itens","alternativa sem estoque")
	var antes: Dictionary=s.para_dict().duplicate(true)
	var q=Q.new()
	root.add_child(q)
	q.abrir(s,ThemeDB.fallback_font)
	var salvos: Array=[0]
	q.salvar_pedido.connect(func()->void: salvos[0]+=1)
	await process_frame
	click(q,"abrir_cooperativa")
	await process_frame
	check(q.find_child("coop_doar_0_0",true,false)!=null,"coop aberta no quadro")
	click(q,"coop_doar_0_0")
	check(s.para_dict()==antes and salvos[0]==0,"primeiro toque apenas confirma")
	click(q,"coop_doar_0_0")
	check(s.inv.nabo==2 and s.selecionados_em("inv","nabo")==2 and salvos[0]==1,"entrega real conserva qualidade")
	check(C.total(s.prog.stats,"horta")==1,"uma de três entregas")
	s.inv.mandioca=2
	check(not C.doar(s,"horta",0,1) and s.inv.mandioca==2,"não cobrar alternativa depois da entrega")
	click(q,"coop_doar_1_1")
	click(q,"coop_doar_1_1")
	click(q,"coop_doar_2_0")
	click(q,"coop_doar_2_0")
	check(C.concluido(s.prog.stats,"horta") and salvos[0]==3,"três contribuições em opções distintas")
	var sem_espaco: Dictionary=s.para_dict().duplicate(true)
	s.inv.semente_nabo=Tx.MAX_PILHA-4
	var cheio: Dictionary=s.para_dict().duplicate(true)
	check(not C.trocar(s,"horta") and s.para_dict()==cheio,"saída cheia não consome entrada")
	s.inv.semente_nabo=sem_espaco.inv.semente_nabo
	q._cooperativa()
	click(q,"coop_trocar")
	check(s.inv.nabo==2,"troca pede confirmação")
	click(q,"coop_trocar")
	check(s.inv.nabo==0 and s.inv.semente_nabo==int(sem_espaco.inv.semente_nabo)+5 and s.selecionados.is_empty() and salvos[0]==4,"troca atômica")
	check(not C.trocar(s,"horta") and C.faltam_dias(s,"horta")==7,"intervalo de sete dias")
	var saved: Dictionary=JSON.parse_string(JSON.stringify(s.para_dict()))
	var novo=F.new()
	check(novo.de_dict(saved).is_empty() and C.concluido(novo.prog.stats,"horta"),"persistência")
	novo.day=7
	novo.inv.nabo=2
	check(apontar(novo) and not C.trocar(novo,"horta"),"ainda indisponível no dia 7")
	novo.day=8
	check(apontar(novo) and C.trocar(novo,"horta"),"nova troca no dia 8")
	novo.day=13
	novo.minute=600
	check(not C.acesso(novo),"feira suspende serviço")
	var ruim: Dictionary=saved.duplicate(true)
	ruim.progresso.stats.erase(C.chave("horta",0)+"_dia")
	check(not F.new().de_dict(ruim).is_empty(),"rejeita entrega sem data")
	ruim=saved.duplicate(true)
	ruim.progresso.stats[C.chave("horta",1)]=3
	check(not F.new().de_dict(ruim).is_empty(),"rejeita opção fora do catálogo")
	ruim=saved.duplicate(true)
	ruim.progresso.stats[C.ultima_chave("reserva")]=1
	check(not F.new().de_dict(ruim).is_empty(),"rejeita troca sem projeto")
	check(C.validar({},1),"save antigo sem campos")
	q.queue_free()
	print("COOPERATIVA_VILA checks=",checks," falhas=",falhas)
	if falhas==0:
		print("COOPERATIVA_VILA_OK")
	quit(int(falhas>0))
