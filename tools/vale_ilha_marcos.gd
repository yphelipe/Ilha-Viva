extends SceneTree
## godot --headless --path godot -s ../tools/vale_ilha_marcos.gd
## Ensaio dirigido de contato, sinalização e estados no mundo real do Godot.
## Posições e materiais de teste. A viagem por controles fica em rotas_oito_ilha.
const F = preload("res://scripts/sim/farm_sim.gd")
const World = preload("res://scripts/world/world_view.gd")
const Obras = preload("res://scripts/sim/obras_prop.gd")
const RIO := [
	[Vector2i(11,42),"vs_nascente0","oficio_pesqueiro_papiro"],
	[Vector2i(13,48),"vs_curva0","oficio_rota_junco"],
	[Vector2i(20,51),"vs_foz1","oficio_mangue_bambuzal"],
]
var s: Object
var w: World
var falhas := 0
var casos := 0

func _init() -> void:
	call_deferred("rodar")

func conferir(ok: bool, dado: Variant) -> void:
	casos += 1
	if not ok:
		falhas += 1
		push_error(str(s.avatar, " ", dado))

func em_frente(c: Vector2i) -> void:
	s.pos = F._centro(c+Vector2i.DOWN)
	s.facing = "cima"
	s.tool_idx = F.Defs.TOOLS.find("mao")
	conferir(s._pe_livre(s.pos) and s.alvo()==c and s.lay.bloqueada(c), c)

func marco(c: Vector2i, tipo: String) -> Texture2D:
	em_frente(c)
	var id: String = s.lay.objeto_em(c)
	var ctx: Dictionary = s.contexto()
	conferir(ctx.ok and ctx.tipo==tipo, [id,ctx])
	var sp: Sprite2D = w.objetos_nodes[id].get_child(-1)
	var r := sp.get_rect()
	r.position += sp.global_position
	conferir(sp.is_visible_in_tree() and sp.get_meta("tipo")=="placa",id)
	conferir(sp.global_scale==Vector2.ONE and r.position==r.position.round(),id)
	conferir(r.has_point(F._centro(c)) and r.end.y==(c.y+1)*World.T,[id,r])
	return sp.texture

func retomar(maduros: int) -> void:
	# A mesma cena deve reagir à desserialização sem remontar o cenário.
	var d: Dictionary = s.para_dict()
	conferir(s.de_dict(JSON.parse_string(JSON.stringify(d)))=="" and s.para_dict()==d, "recarga")
	w.atualizar(0.0)
	for i in RIO.size():
		var alvo: Node2D = w.objetos_nodes[RIO[i][1]]
		var p := alvo.get_node_or_null(RIO[i][2]) as Sprite2D
		conferir(p!=null and p.is_visible_in_tree()==(i<maduros),[RIO[i],maduros])

func recuperar() -> void:
	em_frente(Vector2i(44,44))
	conferir(s.contexto().tipo=="conhecer_vale" and s.usar().ok, "início no varal")
	s.inv.madeira = 6
	for i in RIO.size():
		em_frente(RIO[i][0])
		s.tool_idx = F.Defs.TOOLS.find("regador")
		s.clima = "sol"
		s.water = 3
		conferir(s.contexto().tipo=="recuperar_margem" and s.usar().ok,RIO[i])
		conferir(s.contexto().tipo=="ler" and s.water==0 and s.inv.madeira==4-2*i, "consumo")
		retomar(i)
		s.dormir(false)
		s.loc = "fazenda"
		em_frente(RIO[i][0])
		retomar(i+1)

func lote() -> void:
	em_frente(Vector2i(16,32))
	s.gold = 2000
	s.inv.madeira = 40
	s.inv.pedra = 30
	s.vagas_galinheiro = 6
	conferir(Obras.encomendar(s, "celeiro", "sul_b").ok,"obra no lote central")
	w.atualizar(0.0)
	var n := w.objetos_nodes
	conferir(not n.placa_lote_b.visible and n.placa_obra_b.visible, "catálogo recolhido")
	for i in 4:
		s.dormir(false)
	s.loc = "fazenda"
	w.atualizar(0.0)
	conferir(not n.placa_lote_b.visible and not n.placa_obra_b.visible and n.celeiro_sul_b.visible, "entrega")

func pasto() -> void:
	for x in [17,18,19,27,28,29]:
		var c := Vector2i(x,38)
		s.pos = F._centro(c)
		conferir(s._pe_livre(s.pos) and s.lay.bloqueada(c+Vector2i.UP), ["cerca",x])
		for passo in 5:
			s.mover(Vector2.UP, 0.05, 64.0)
		conferir(s.celula()==c and not s._pe_livre(s.pos+Vector2.UP), ["travessa",x])
	# Do eixo da estrada ao pomar, entre a mangueira e a placa do rancho.
	s.pos = F._centro(Vector2i(24,34))
	for rumo in [Vector2.DOWN,Vector2.UP]:
		var fim: Vector2 = s.pos + rumo * 5 * World.T
		for passo in 25:
			s.mover(rumo, 0.05, 64.0)
			conferir(s._pe_livre(s.pos), ["corredor",s.pos])
		conferir(s.pos.distance_to(fim)<0.02, ["travessia",s.pos,fim])

func rodar() -> void:
	for av in ["feminino","masculino"]:
		var modo := "historia" if av=="feminino" else "vida_livre"
		s = F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		s.avatar = av
		s.day = 11
		s.minute = 610
		w = World.new()
		root.add_child(w)
		w.iniciar(s)
		w.atualizar(0.0)
		var meio := marco(Vector2i(16,32),"obra")
		for x in [6,32]:
			conferir(marco(Vector2i(x,32),"obra")!=meio, "catálogo do lote central")
		var seta := marco(Vector2i(25,38),"ler")
		for ponto in RIO:
			conferir(marco(ponto[0],"ler")!=seta,"seta exclusiva do cruzamento")
		pasto()
		recuperar()
		lote()
		w.free()
	print("VALE_ILHA casos=", casos, " falhas=", falhas)
	quit(1 if falhas else 0)
