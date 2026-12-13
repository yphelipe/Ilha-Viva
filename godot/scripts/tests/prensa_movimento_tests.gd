extends SceneTree
## A bancada usa sprites e regras reais. O estoque e o local são de teste.
const F = preload("res://scripts/sim/farm_sim.gd")
const Q = F.Queijaria
const W = preload("res://scripts/world/world_view.gd")
var s := F.new()
var w := W.new()
var v := w.oficios
var falhas := 0
var checks := 0

func _init() -> void:
	call_deferred("rodar")

func verificar(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error(msg)

func situar(c: Vector2i) -> void:
	s.loc = "fazenda"
	s.pos = F._centro(c + Vector2i.DOWN)
	s.facing = "cima"
	s.tool_idx = F.Defs.TOOLS.find("mao")
	w.mostrar_local(s.loc)
	w.atualizar(0.0)

func agir(fase: String) -> void:
	var r := s.usar()
	verificar(r.ok and Q.estado(s) == fase,"ação real "+fase)
	v.atualizar(s,true)

func guardar() -> Dictionary:
	return JSON.parse_string(JSON.stringify(s.para_dict()))

func carregar(d: Dictionary, y: int) -> void:
	verificar(s.de_dict(d) == "", "recarga")
	v.atualizar(s,true)
	verificar(v.curso == null and v.fuso.position.y == y and v.queijo.position.y == -26,"sem repetição na recarga")

func exercitar(dt: float) -> void:
	var antes := guardar()
	var t: Tween = v.curso
	verificar(t != null and t.is_valid(),"transição iniciou")
	if t == null:
		return
	t.pause()
	var minimo := v.fuso.position.y
	var alturas := {}
	var contato := false
	while t.get_total_elapsed_time() < 0.60:
		var segue := t.custom_step(dt)
		v.atualizar(s,true)
		var y := v.fuso.position.y
		minimo = minf(y,minimo)
		alturas[y] = true
		contato = contato or (y == -24 and v.queijo.position.y == -26)
		verificar(t == v.curso and y == roundf(y) and v.queijo.position.y == roundf(v.queijo.position.y),"posição inteira e animação única")
		verificar(y >= -24 and y <= -16 and v.queijo.visible,"curso físico")
		if not segue:
			break
	verificar(minimo == -24 and contato and v.fuso.position.y == -17 and alturas.size()>=6,"abre, apoia e aperta")
	verificar(guardar()==antes,"movimento não altera a partida")

func rodar() -> void:
	s.inv.merge({"madeira":2,"pedra":1,"queijo_fresco":2},true)
	root.add_child(w)
	w.iniciar(s)
	situar(Q.PRENSA)
	verificar(v.lenha.visible and not v.bancada.visible,"antes da montagem")
	agir("livre")
	var livre := guardar()
	verificar(v.fuso.position.y == -16 and not v.queijo.visible and v.curso==null,"instalação sem lote")
	for taxa in [30,60,120]:
		carregar(livre,-16)
		agir("curando")
		verificar(s.inv.queijo_fresco==1 and not s.usar().ok,"não repetir o gasto")
		exercitar(1.0/taxa)
	var cura := guardar()
	carregar(livre,-16)
	carregar(cura,-17)
	carregar(livre,-16)
	agir("curando")
	if v.curso != null:
		v.curso.custom_step(0.15)
		var interrompida: Tween = v.curso
		carregar(cura,-17)
		verificar(not interrompida.is_valid(),"recarga no mesmo dia interrompe o gesto")
	s.dormir(false)
	situar(Q.PRENSA)
	verificar(v.fuso.position.y == -19 and v.curso==null,"uma noite")
	s.dormir(false)
	situar(Q.PRENSA)
	verificar(v.fuso.position.y == -24 and v.curso==null,"prensa pronta")
	var eixo: Sprite2D = v.fuso.get_child(0)
	var ponta := eixo.get_global_transform_with_canvas()*Vector2(2,1)
	verificar(v.toque_fuso(ponta) and not v.toque_fuso(ponta+Vector2(10,0)),"toque no fuso pronto")
	var pronto := guardar()
	agir("cesta")
	var cesta := guardar()
	verificar(not v.queijo.visible and v.curso!=null and not s.usar().ok,"retirada única")
	if v.curso != null:
		v.curso.custom_step(0.14)
		verificar(v.fuso.position.y == -20,"recolhimento pela metade")
		v.curso.custom_step(0.20)
		verificar(v.fuso.position.y == -16 and guardar()==cesta,"repouso, sem entrega extra")
	carregar(pronto,-24)
	carregar(cesta,-16)
	carregar(pronto,-24)
	agir("cesta")
	v.atualizar(s,false)
	v.atualizar(s,true)
	verificar(v.fuso.position.y == -16 and v.curso==null,"troca de cena cancela o curso")
	situar(Q.LOJA)
	agir("livre")
	verificar(s.prog.stats[Q.TOTAL]==1 and v.curso==null,"venda não anima o fuso")
	w.queue_free()
	await process_frame
	print("PRENSA_MOVIMENTO checks=",checks," falhas=",falhas)
	if falhas==0:
		print("PRENSA_MOVIMENTO_OK")
	quit(int(falhas>0))
