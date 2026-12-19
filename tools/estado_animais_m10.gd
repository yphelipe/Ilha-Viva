extends SceneTree
## Regressões do contrato de encomenda. Os valores preparados para os limites
## de vaga e as falhas de disco ficam separados da partida pelo controle.
const F = preload("res://scripts/sim/farm_sim.gd")
var falhas := 0
var verificacoes := 0
var gravacoes := 0
var arquivo := "user://m10_animais_%d.json" % OS.get_process_id()

func _init() -> void:
	call_deferred("rodar")

func conferir(ok: bool, caso: String) -> void:
	verificacoes += 1
	if not ok:
		falhas += 1
		printerr("M10 FALHOU ", caso)

func balcao(s: Object) -> void:
	s.loc = "mercearia"
	s.pos = F._centro(Vector2i(6, 8))
	s.facing = "cima"
	s.minute = 600

func nova(modo: String, avatar: String) -> Object:
	var s := F.nova_carreira_configurada(F.Perfis.criar(modo, "classico", true))
	s.avatar = avatar
	balcao(s)
	return s

func celeiro(s: Object) -> void:
	s.obras.celeiro = {"estado": "pronta", "lote": "sul_a", "pedido": 1, "pronta": 1}
	s._sincroniza_gado()

func guardar(s: Object) -> bool:
	gravacoes += 1
	return s.salvar(arquivo)

func recusa(s: Object, previa: Dictionary, motivo: String) -> void:
	var antes: Dictionary = s.para_dict().duplicate(true)
	var log_antes: Array = s.log.duplicate()
	var n := gravacoes
	var r: Dictionary = s.pagar_animal(previa, "mercearia", guardar.bind(s))
	conferir(not r.ok and r.motivo == motivo, "recusa %s, recebido %s" % [motivo, r])
	conferir(gravacoes == n and s.log == log_antes and s.para_dict() == antes, "sem efeito nem gravação em " + motivo)

func cotacao_e_entrega(modo: String, avatar: String) -> void:
	var s := nova(modo, avatar)
	var antes: Dictionary = s.para_dict().duplicate(true)
	var g: Dictionary = s.previa_animal("galinha")
	var z: Dictionary = s.previa_animal("zebu")
	conferir(g.preco == 300 and g.saldo == 250 and g.falta == 50 and g.abrigo == "Galinheiro" and g.vagas == 4 and g.racao == 1, "prévia da galinha")
	conferir(z.preco == 1100 and z.saldo == 250 and z.falta == 850 and z.abrigo == "Celeiro" and z.vagas == 0 and z.racao == 2, "prévia do zebu")
	conferir(s.para_dict() == antes and not g.ok and not z.ok and not s.previa_animal("racao").ok, "consultar sem confirmar deixa a carreira intacta")
	recusa(s, g, "sem_moedas")
	recusa(s, z, "sem_moedas")
	recusa(s, {}, "pedido_alterado")
	s.gold = 4000
	recusa(s, g, "pedido_alterado")
	recusa(s, s.previa_animal("zebu"), "sem_celeiro")
	celeiro(s)
	g = s.previa_animal("galinha")
	s.minute = 1200
	recusa(s, g, "loja_fechada")
	s.minute = 600
	s.pos = F._centro(Vector2i(8, 11))
	recusa(s, g, "longe_do_atendimento")
	balcao(s)
	var n := gravacoes
	for id in ["galinha", "zebu"]:
		var p: Dictionary = s.previa_animal(id)
		var saldo: int = s.gold
		conferir(p.ok and p.prazo == 1 and p.chegada == s.day + 1 and p.falta == 0, "um amanhecer " + id)
		conferir(s.pagar_animal(p, "mercearia", guardar.bind(s)).ok and s.gold == saldo - p.preco, "um débito " + id)
		recusa(s, p, "pedido_alterado") # Sobraram vagas e saldo para uma compra deliberada.
		var depois: Dictionary = s.previa_animal(id)
		conferir(depois.ok and depois.reservadas == 1 and depois.pendentes == 1 and depois.vagas == p.vagas - 1, "reserva " + id)
	conferir(gravacoes == n + 2 and s.prog.stats.gasto_animal == 1400 and s.gold == 2600, "dois pagamentos e dois saves")
	var pedidos := {"galinha": 1, "zebu": 1}
	var v := F.new()
	conferir(v.carregar(arquivo) == "" and v.avatar == avatar and v.entregas == pedidos and v.galinhas == 0 and v.gado.is_empty(), "reabrir na véspera " + modo)
	v.dormir(false)
	conferir(v.ultima_entrega == pedidos and v.entregas.is_empty() and v.gold == 2600, "amanhecer sem novo débito")
	conferir(v.galinhas == 1 and v.aves.size() == 1 and v.bando.birds.size() == 1 and v.bando.birds[0].home == v.bando.acesso, "ave ligada à portinhola")
	conferir(v.gado.size() == 1 and v.gado[0].alim == v.day and v.gado[0].id == 0 and v.rebanho.donos[0].ativo and not v.rebanho.donos[1].ativo, "zebu adquirido no pasto")
	conferir(v.rebanho.animais.size() == 2 and v.rebanho.pontos_abrigo.size() == 2 and v.rebanho.pontos_abrigo == v._celulas_abrigo_celeiro(), "celeiro certo, fauna ambiente intacta")
	conferir(v.carregar(arquivo) == "" and v.ultima_entrega.is_empty() and v.entregas == pedidos and v.gado.is_empty(), "voltar à véspera não repete o aviso")
	v.dormir(false)
	conferir(v.salvar(arquivo) and s.carregar(arquivo) == "" and s.entregas.is_empty() and s.ultima_entrega.is_empty(), "reabrir depois da entrega")
	s.dormir(false)
	conferir(s.gado.size() == 1 and s.galinhas == 1 and s.gold == 2600 and s.prog.stats.entrega == 1 and s.ultima_entrega.is_empty(), "não repete pedido nem cobrança " + avatar)

func ultima_vaga(cria_primeiro: bool) -> void:
	var s := nova("vida_livre", "masculino")
	s.gold = 5000
	celeiro(s)
	s.gado = [F.Gado.novo(0, s.day, true)]
	s.gado[0].afeto = 8
	s.gado[0].carinho = s.day
	s.galinhas = 2
	s.aves = F.Aves.ajustar([], 2)
	s.alimentadas = 2
	s.pintos = [1]
	s.pintos_alimentados = 1
	s.inv.ovo = 1
	s._reconstruir_bando()
	var g: Dictionary = s.previa_animal("galinha")
	var z: Dictionary = s.previa_animal("zebu")
	conferir(g.vagas == 1 and z.vagas == 1 and g.ok and z.ok, "uma vaga além de adultas e crias")
	if not cria_primeiro:
		conferir(s.pagar_animal(g, "mercearia", guardar.bind(s)).ok and s.pagar_animal(s.previa_animal("zebu"), "mercearia", guardar.bind(s)).ok, "reservar últimas vagas")
	s.loc = "fazenda"
	s.pos = F._centro(Vector2i(18, 8))
	s.tool_idx = F.Defs.TOOLS.find("mao")
	if cria_primeiro:
		conferir(s.contexto().tipo == "chocar" and s.usar().ok and s.chocando.size() == 1, "ninho reserva última vaga")
	else:
		conferir(s.contexto().tipo != "chocar" and s.inv.ovo == 1, "não choca na vaga encomendada")
	conferir(F.Bercario.agir(s, "Iniciar criação") == cria_primeiro, "gestação e pedido não competem pela baia")
	balcao(s)
	for id in ["galinha", "zebu"]:
		var p: Dictionary = s.previa_animal(id)
		conferir(not p.ok and p.vagas == 0 and p.reservadas == 1 and p.pendentes == int(not cria_primeiro), "última vaga " + id)
		recusa(s, p, "galinheiro_cheio" if id == "galinha" else "baias_cheias")
		var ruim: Dictionary = s.para_dict().duplicate(true)
		ruim.entregas[id] = p.pendentes + 1
		conferir(F.validar(ruim) != "", "save com reserva excedente " + id)
	conferir(s.salvar(arquivo) and s.carregar(arquivo) == "", "reservas recuperadas")
	if not cria_primeiro:
		s.dormir(false)
		conferir(s.galinhas + s.pintos.size() == 4 and s.gado.size() == 2 and s.gado[1].id == 1 and s.gold == 3600, "lota uma vez, sem perder cria")
		balcao(s)
		recusa(s, s.previa_animal("galinha"), "galinheiro_cheio")
		recusa(s, s.previa_animal("zebu"), "baias_cheias")

func falha_de_gravacao() -> void:
	var s := nova("historia", "feminino")
	s.gold = 2000
	celeiro(s)
	conferir(s.comprar("madeira").ok and s.comprar("zebu").ok, "outros pedidos antes da falha")
	# _ev também pode conceder dinheiro e itens ou enfileirar cenas neste instante.
	s.prog.stats.merge({"entrou_casa": 1, "lavrar": 3, "plantar": 3, "regar": 3, "ovos": 1})
	var antes: Dictionary = s.para_dict().duplicate(true)
	var eventos: Array = s.log.duplicate()
	conferir(s.salvar(arquivo), "save válido anterior")
	var falhar := func() -> bool:
		conferir(s.entregas.galinha == 1 and s.prog.cumprida("galinheiro"), "falha após débito e prêmio")
		return s.salvar(arquivo + "/caminho_invalido")
	var r: Dictionary = s.pagar_animal(s.previa_animal("galinha"), "mercearia", falhar)
	conferir(not r.ok and r.motivo == "falha_save" and s.log == eventos and s.para_dict() == antes, "reverte inclusive estoque, missões e prêmios")
	conferir(s.carregar(arquivo) == "" and s.entregas == antes.entregas and s.gold == antes.ouro, "save anterior íntegro")

func rodar() -> void:
	cotacao_e_entrega("historia", "feminino")
	cotacao_e_entrega("vida_livre", "masculino")
	ultima_vaga(true)
	ultima_vaga(false)
	falha_de_gravacao()
	var legado := F.new()
	legado.gold = 600
	conferir(legado.pagar_animal(legado.previa_animal("galinha"), "geral", Callable()).ok and legado.comprar("galinha").ok, "catálogo antigo e duas compras intencionais")
	conferir(legado.salvar(arquivo) and legado.carregar(arquivo) == "" and legado.entregas.galinha == 2, "legado mantém total de aves encomendadas")
	legado.dormir(false)
	conferir(legado.galinhas == 4 and legado.gold == 0, "legado entrega sem saldo restante")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	print("ESTADO_ANIMAIS_M10_OK" if not falhas else "ESTADO_ANIMAIS_M10_FALHOU", " verificacoes=", verificacoes, " falhas=", falhas)
	quit(int(falhas > 0))
