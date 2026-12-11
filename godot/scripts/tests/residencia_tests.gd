extends SceneTree
## Presenca, movimento e interacao do mesmo NPC em sua casa.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const WorldView = preload("res://scripts/world/world_view.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Pegada = preload("res://scripts/sim/pegada.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

## MM20: contato de borda em célula compartilhada não é sobreposição física.
## Exercita todos os lugares de atividade das duas residências reais.
func _contato_sem_reposicionar() -> void:
	var casos: int = 0
	var s=FarmSim.new()
	s.clima="chuva"
	s.minute=360.0
	for sala in ["teo", "oficina"]:
		s.loc=sala
		var spec: Dictionary=s.lay.sala_dados(sala).residente
		var id: String=String(spec.id)
		for xy in spec.lugares:
			var c:=Vector2i(int(xy[0]),int(xy[1]))
			var np: Vector2=FarmSim._centro(c)
			for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				s.vizinhos.estado[id].presente=false
				s.vizinhos.estado[id].casa={"pos":np,"facing":"baixo","caminho":[],"alvo":Vector2i(-1,-1),"espera":0.0}
				var origem: Vector2=FarmSim._centro(c+dir)
				var distancia: float=10.25 if dir.x!=0 else 5.25
				var alvo: Vector2=np+Vector2(dir)*distancia
				var livre: bool=true
				for k in range(65):
					if not s._pe_livre(origem.lerp(alvo,float(k)/64.0)):
						livre=false
						break
				if not livre:
					continue
				s.pos=alvo
				var ocupadas: Array=s._celulas_do_pe()
				if not Pegada.conflita(Pegada.humano(np),ocupadas):
					continue
				casos+=1
				check(s._pe_livre(s.pos) and not Pegada.humano(s.pos).intersects(Pegada.humano(np)), "aproximação sem contato físico "+sala)
				s.tick_mundo(0.1)
				var r: Dictionary=s.vizinhos.residente(sala)
				check(not r.is_empty() and np.distance_to(Vector2(r.pos))<=Moradores.VEL*0.1+0.01, "tick não reaplica spawn "+sala+" "+str(c)+" "+str(dir))
				check(s._pe_livre(s.pos), "não sobrepõe jogador depois do tick")
	check(casos>=23,"exercita no mínimo os 23 casos geométricos diagnosticados")

	# A espera por ocupação conservadora não pode virar desaparecimento ou
	# impedir o morador de retomar o trajeto quando a passagem fica livre.
	s=FarmSim.new()
	s.clima="chuva"
	s.loc="teo"
	s.minute=600.0
	var np: Vector2=FarmSim._centro(Vector2i(8,4))
	s.vizinhos.estado.teo.casa={"pos":np,"facing":"baixo","caminho":[],"alvo":Vector2i(-1,-1),"espera":0.0}
	s.pos=np+Vector2(-10.25,0)
	var anterior: Vector2=np
	for i in range(10):
		s.tick_mundo(0.1)
		var p: Vector2=s.vizinhos.residente("teo").pos
		check(anterior.distance_to(p)<=Moradores.VEL*0.1+0.01 and s._pe_livre(s.pos), "espera sem salto ou colisão")
		anterior=p
	s.pos=FarmSim._centro(Vector2i(4,7))
	for i in range(40):
		s.tick_mundo(0.1)
		var p: Vector2=s.vizinhos.residente("teo").pos
		check(anterior.distance_to(p)<=Moradores.VEL*0.1+0.01, "retoma rota sem salto")
		anterior=p
	check(s.vizinhos.residente("teo").cell==Vector2i(7,5),"passagem liberada: retoma atividade prevista")


func rodar() -> void:
	_contato_sem_reposicionar()
	var s=FarmSim.new()
	s.clima="chuva"
	s.minute=360.0
	s.loc="teo"
	s.pos=FarmSim._centro(Vector2i(4,7))
	s.tick_mundo(0.1)
	var r: Dictionary=s.vizinhos.residente("teo")
	check(not r.is_empty() and r.id=="teo" and not s.vizinhos.presente("teo"),"Teo em casa quando chove, sem duplicata externa")
	check(r.cell==Vector2i(8,4) and s.bloqueada(r.cell),"presenca em piso livre, celula bloqueia jogador")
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
	check(mov and maior<=3.41 and r.cell==Vector2i(7,5),"caminha em casa ate mesa (sem salto, %.2f px)" % maior)
	s.pos=FarmSim._centro(Vector2i(7,6))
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
	check(n.visible and n.position==Vector2(s.vizinhos.residente("teo").pos).round(),"renderer interno segue estado real")
	check(not w._atendentes.has("teo"),"nao cria copia de atendente para Teo")
	w.queue_free()
	await process_frame
	# Um save anterior podia ocupar a nova celula de residencia.
	var legado: Dictionary=s.para_dict()
	legado.pos=[FarmSim._centro(Vector2i(8,4)).x,FarmSim._centro(Vector2i(8,4)).y]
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
