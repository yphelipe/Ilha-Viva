extends SceneTree
## Presenca, movimento e interacao do mesmo NPC em sua casa.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const WorldView = preload("res://scripts/world/world_view.gd")
const Defs = preload("res://scripts/sim/defs.gd")
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func rodar() -> void:
	var s=FarmSim.new()
	s.clima="chuva"
	s.minute=360.0
	s.loc="teo"
	s.pos=FarmSim._centro(Vector2i(4,5))      # MM15-A: planta continua 7x7 (origem 58,5)
	s.tick_mundo(0.1)
	var r: Dictionary=s.vizinhos.residente("teo")
	check(not r.is_empty() and r.id=="teo" and not s.vizinhos.presente("teo"),"Teo em casa quando chove, sem duplicata externa")
	check(r.cell==Vector2i(2,2) and s.bloqueada(r.cell),"presenca em piso livre, celula bloqueia jogador")
	check(not s.lay.sala_bloqueada(r.cell,"teo"),"sem colisor fantasma em movel")
	var antes: Vector2=r.pos
	s.minute=600.0
	var mov: bool=false
	var maior: float=0.0
	for i in range(30):
		s.tick_mundo(0.1)
		r=s.vizinhos.residente("teo")
		maior=maxf(maior,antes.distance_to(Vector2(r.pos)))
		mov=mov or bool(r.andando)
		check(not s.lay.sala_bloqueada(r.cell,"teo") and r.cell not in s._celulas_do_pe(),"caminhada sem atravessar moveis/jogador")
		antes=r.pos
	check(mov and maior<=3.41 and r.cell==Vector2i(3,3),"caminha em casa ate o centro da planta (sem salto, %.2f px)" % maior)
	s.pos=FarmSim._centro(Vector2i(3,4))
	s.facing="cima"
	check(s.contexto().tipo=="conversar" and s.contexto().morador=="teo","conversa com NPC real em casa")
	s.pedido={"item":"ovo","qtd":1,"dia":1,"prazo":7,"feito":false}
	s.inv.ovo=2
	var ouro: int=s.gold
	var premio: int=FarmSim.recompensa_pedido(s.pedido)
	check(s.entregar_pedido("teo").ok and s.gold==ouro+premio and s.inv.ovo==1,"pedido pode ser entregue presencialmente em casa")
	check(not s.entregar_pedido("teo").ok,"sem recompensa duplicada")
	# A cena usa o MESMO no, nao cria outro Teo fixo.
	var w=WorldView.new()
	root.add_child(w)
	w.iniciar(s)
	w.mostrar_local("teo")
	w.atualizar(0.0)
	var n: Node2D=w._moradores["teo"].no
	var org: Vector2=Vector2(s.lay.portal_continuo("teo").origem)      # MM15-A: mesmo mundo do exterior (soma da origem da planta)
	check(n.visible and n.position==(Vector2(s.vizinhos.residente("teo").pos)+org).round(),"renderer interno segue estado real (coordenada de mundo)")
	check(not w._atendentes.has("teo"),"nao cria copia de atendente para Teo")
	w.queue_free()
	await process_frame
	# Um save anterior podia ocupar a nova celula de residencia.
	var legado: Dictionary=s.para_dict()
	legado.pos=[FarmSim._centro(Vector2i(2,2)).x,FarmSim._centro(Vector2i(2,2)).y]
	var t=FarmSim.new()
	check(t.de_dict(legado)=="" and t._pe_livre(t.pos),"save v9 em celula de residencia preserva pe livre")
	check(t.vizinhos.residente("teo").cell not in t._celulas_do_pe(),"residencia evita sobreposicao ao carregar")
	# Saida ao sol: a porta exterior ocupada nao gera morador dentro do jogador.
	t.loc="fazenda"
	t.clima="sol"
	t.minute=480.0
	t.pos=FarmSim._centro(Vector2i(60,11))
	t.tick_mundo(0.1)
	check(not t.vizinhos.presente("teo") and not t.vizinhos.residente("teo").is_empty(),"espera porta exterior livre antes de sair")
	t.pos=FarmSim._centro(Vector2i(7,9))
	t.tick_mundo(0.1)
	check(t.vizinhos.presente("teo") and t.vizinhos.residente("teo").is_empty(),"sai pela porta, sem duas presencas")
	# Falha de caminho ate a porta nao deve fazer NPC desaparecer no meio do mapa.
	var e: Dictionary=t.vizinhos.estado.teo
	e.pos=FarmSim._centro(Vector2i(60,12))
	t.lay._block[Vector2i(60,11)]="casa_teo"
	t.minute=1200.0
	t.tick_mundo(0.1)
	check(t.vizinhos.presente("teo") and e.pos==FarmSim._centro(Vector2i(60,12)),"retorno sem rota espera, nao some")
	t.lay._block.erase(Vector2i(60,11))
	for i in range(12):
		t.tick_mundo(0.1)
	check(not t.vizinhos.presente("teo") and not t.vizinhos.residente("teo").is_empty(),"retorno pela porta restaura presenca interna")
	print("RESIDENCIA checks=%d falhas=%d" % [checks,falhas])
	print("RESIDENCIA_OK" if falhas==0 else "RESIDENCIA_FALHA")
	quit(1 if falhas>0 else 0)
