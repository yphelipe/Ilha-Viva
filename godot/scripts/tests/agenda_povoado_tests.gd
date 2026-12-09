extends SceneTree
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Quadro = preload("res://scripts/ui/quadro_povoado.gd")
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func frente(s: Object, c: Vector2i, loc: String) -> void:
	s.loc=loc
	s.pos=FarmSim._centro(c)
	s.facing="cima"

func rodar() -> void:
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(480,270)
	await process_frame
	var s=FarmSim.new()
	s.minute=600.0
	frente(s,Vector2i(60,19),"fazenda")
	check(s._pe_livre(s.pos) and s.contexto().tipo=="quadro", "quadro fisico acessivel")
	var antes: Dictionary=s.para_dict()
	check(s.usar().ok and s.agenda_povoado().pedido.is_empty() and s.para_dict()==antes, "consulta sem pedido e sem mutacao")
	for id in ["teo","lucia","bento"]:
		s.vizinhos._ganha(id,100)
	var donos: Dictionary={}
	for semana in range(12):
		s.day=1+7*semana
		s._atualiza_pedido()
		var p: Dictionary=s.pedido_ativo()
		check(not p.is_empty() and FarmSim.valida_pedido(p)=="", "contrato valido em toda semana")
		var dono: String=s.dono_pedido(p)
		donos[dono]=true
		var copia: Dictionary=p.duplicate(true)
		s._atualiza_pedido()
		check(s.pedido==copia, "consulta nao troca contrato ativo")
		s.pedido.feito=true
	check(donos.size()==3,"rotacao inclui os tres moradores")
	# Pedidos de inverno nao exigem colheita de flores; pericias respeitadas.
	for dia in range(85,113):
		s.day=dia
		for id in ["teo","lucia","bento"]:
			var p: Dictionary=s._gera_pedido(id)
			check(not p.is_empty() and String(p.item) not in ["flor","tomate","nabo","sopa_tomate"],"pedido possivel no inverno")
	s.day=8
	s.pedido={"item":"ovo","qtd":4,"dia":8,"prazo":14,"feito":false,"morador":"lucia"}
	s.inv.ovo=5
	s.gold=1000
	frente(s,Vector2i(60,19),"fazenda")
	antes=s.para_dict()
	var ag: Dictionary=s.agenda_povoado()
	check(ag.pedido.morador=="lucia" and ag.pedido.tem==5 and ag.pedido.dias_restantes==6 and s.para_dict()==antes,"agenda verdadeira e somente leitura")
	var q=Quadro.new()
	root.add_child(q)
	q.abrir(s,ThemeDB.fallback_font)
	await process_frame
	check(q.find_child("pedido",true,false)!=null and q.find_child("feira",true,false)!=null,"quadro renderiza pedido e feira")
	check(String(q.find_child("pedido",true,false).text).contains("Lúcia"),"nome correto do solicitante")
	check(q.painel.size.x<=480 and q.painel.size.y<=270,"painel cabe no viewport")
	q.fechar_menu()
	await process_frame
	check(not s.entregar_pedido("lucia").ok and s.para_dict()==antes,"quadro nao permite entrega remota")
	var t=FarmSim.new()
	check(t.de_dict(antes)=="" and t.pedido==s.pedido,"save v9 preserva solicitante opcional")
	var ruim: Dictionary=antes.duplicate(true)
	ruim.pedido.morador="inexistente"
	var base: Dictionary=t.para_dict()
	check(t.de_dict(ruim)!="" and t.para_dict()==base,"solicitante invalido recusado atomicamente")
	frente(t,Vector2i(8,7),"oficina")
	check(not t.entregar_pedido("bento").ok,"morador errado nao recebe pedido")
	frente(t,Vector2i(4,8),"mercearia")
	t.minute=1200.0
	check(not t.entregar_pedido("lucia").ok,"mercearia fechada nao recebe")
	t.minute=600.0
	var pts: int=int(t.vizinhos.amizades.lucia.pontos)
	var recompensa: int=FarmSim.recompensa_pedido(t.pedido)
	check(t.contexto().tipo=="conversar","atendimento fisico da Lucia")
	check(t.entregar_pedido("lucia").ok and t.inv.ovo==1 and t.gold==1000+recompensa,"entrega consome e paga uma vez")
	check(int(t.vizinhos.amizades.lucia.pontos)==pts+Defs.PEDIDO_AMIZADE,"amizade vai para a solicitante")
	check(not t.entregar_pedido("lucia").ok,"pedido entregue nao duplica")
	t.pedido={"item":"ovo","qtd":1,"dia":8,"prazo":14,"feito":false,"morador":"bento"}
	frente(t,Vector2i(8,7),"oficina")
	check(t.entregar_pedido("bento").ok,"Bento recebe na bancada")
	# Regressao de saves anteriores: sem dono continua Teo, sem mutar o formato.
	var legado: Dictionary=antes.duplicate(true)
	legado.pedido.erase("morador")
	var antigo=FarmSim.new()
	check(antigo.de_dict(legado)=="" and antigo.dono_pedido(antigo.pedido)=="teo" and not antigo.pedido.has("morador"),"pedido legado preservado")
	print("AGENDA_POVOADO checks=%d falhas=%d" % [checks,falhas])
	print("AGENDA_POVOADO_OK" if falhas==0 else "AGENDA_POVOADO_FALHA")
	quit(1 if falhas>0 else 0)
