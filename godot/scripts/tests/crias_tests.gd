extends SceneTree
## MM17 | Crescimento juvenil com alimentação e persistência. Sem novas artes.
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const A = preload("res://scripts/sim/aves.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const Obras = preload("res://scripts/sim/obras_prop.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func _init() -> void:
	call_deferred("rodar")

func nova() -> Object:
	var s = F.nova_carreira_configurada(Perfis.criar("vida_livre", "classico"))
	s.clima_forcado = "sol"
	s.gold = 5000
	return s

func coop(s: Object) -> void:
	s.loc = "fazenda"
	s.pos = F._centro(Vector2i(18,8))
	s.facing = "cima"
	s.tool_idx = D.TOOLS.find("mao")

func rodar() -> void:
	# Nutrição pura: nenhum jovem desaparece por falta de ração.
	var idades: Array = [0,0]
	var sem: Dictionary = A.crescer_pintos(idades,0,1,true)
	check(sem.jovens == [0,0] and sem.adultos == 0 and idades == [0,0], "fome pausa crescimento sem alterar entrada")
	var parcial: Dictionary = A.crescer_pintos(idades,1,1,true)
	check(parcial.jovens == [1,0], "alimentação parcial individual")
	var alternado: Dictionary = A.crescer_pintos(parcial.jovens,1,2,true)
	check(alternado.jovens == [1,1], "prioridade alterna no dia seguinte")
	var maduro: Dictionary = A.crescer_pintos([D.DIAS_PINTO-1],1,1,true)
	check(maduro.jovens.is_empty() and maduro.adultos == 1, "promoção única após ciclo completo")
	check(A.crescer_pintos([0],0,1,false).jovens == [1], "regra de carreira legada preservada")

	var s = nova()
	coop(s)
	check(s.contexto().rotulo == "Galinheiro vazio", "galinheiro inicial não informa galinhas inexistentes")
	s.pintos = [D.DIAS_PINTO - 1]
	coop(s)
	s.inv.racao = 0
	var antes: Dictionary = s.para_dict()
	check(s.contexto().tipo == "alimentar" and not s.contexto().ok, "cria sem ração tem aviso físico")
	check(not s.usar().ok and s.para_dict() == antes, "alimentação sem estoque é atômica")
	s.dormir(false)
	check(s.pintos == [D.DIAS_PINTO-1] and s.galinhas == 0 and "crias_sem_racao" in s.log, "noite sem ração não amadurece cria")
	coop(s)
	s.inv.racao = 2
	check(s.contexto().tipo == "alimentar" and s.contexto().ok, "cocho permite alimentar cria mesmo sem adultas")
	check(s.usar().ok and s.pintos_alimentados == 1 and int(s.inv.racao) == 1, "consome exatamente uma porção")
	check(s.racao_pendente_aves() == 0 and not s.usar().ok and int(s.inv.racao) == 1, "não cobra duas vezes")
	check(s.contexto().rotulo.begins_with("Pintinho"), "porta reconhece crias sem adultas")
	s.pos = F._centro(Vector2i(19,8))
	check(s.contexto().rotulo == "Cocho · bando alimentado", "ração das crias não aparece como cocho vazio")
	coop(s)
	var ficha: Dictionary = s.status_crias()
	check(ficha.pintos == 1 and ficha.alimentados == 1 and ficha.noites_ate_adulto == 1, "ficha mostra crescimento e alimentação")
	# Coexistência com v14 (estoque) e roundtrip do JSON.
	check(s.comprar("madeira").ok, "compra material antes de salvar")
	var d: Dictionary = s.para_dict()
	check(int(d.versao) == D.SAVE_VERSION_CRIAS and d.pintos_alimentados == 1 and d.has("compras_lojas"), "v15 preserva estoque e nutrição")
	var t = F.new()
	var j: Variant = JSON.parse_string(JSON.stringify(d))
	check(t.de_dict(j) == "" and t.pintos_alimentados == 1 and t.compras_lojas == s.compras_lojas, "roundtrip mantém porção dada")
	var ruim: Dictionary = d.duplicate(true)
	ruim.pintos_alimentados = 1.5
	check(t.de_dict(ruim) != "" and t.pintos_alimentados == 1, "recusa fração sem mutação")
	ruim = d.duplicate(true)
	ruim.pintos_alimentados = 2
	check(t.de_dict(ruim) != "" and t.pintos_alimentados == 1, "recusa alimentar mais crias que existentes")
	ruim = d.duplicate(true)
	ruim.versao = D.SAVE_VERSION_ESTOQUE
	check(F.validar(ruim) != "", "save antigo não perde cuidado silenciosamente")
	t.dormir(false)
	check(t.galinhas == 1 and t.aves.size() == 1 and t.pintos.is_empty() and t.pintos_alimentados == 0, "cria vira adulta com identidade e sem duplicação")
	check(not t.para_dict().has("pintos_alimentados") and F.validar(t.para_dict()) == "", "novo dia não guarda estado de cuidado antigo")
	t.dormir(false)
	check(t.galinhas == 1, "adulto não é promovido outra vez")
	# Galinhas adultas têm prioridade; silo e mochila compartilham regra.
	var b = nova()
	b.galinhas = 1
	b.aves = A.ajustar([],1)
	b.pintos = [0,0]
	b.alimentadas = 0
	b.inv.racao = 2
	coop(b)
	check(b.usar().ok and b.alimentadas == 1 and b.pintos_alimentados == 1 and int(b.inv.racao) == 0, "ração parcial prioriza adulto")
	b.obras["celeiro"] = {"estado":"pronta","lote":"sul_a","pedido":1,"pronta":1}
	b.silo = 3
	check(Obras.silo_amanhecer(b) == 1 and b.silo == 2 and b.pintos_alimentados == 2, "silo só completa porção faltante")
	check(Obras.silo_amanhecer(b) == 0 and b.silo == 2, "silo não cobra novamente")
	check(int(b.status_gado().racao_diaria) == 3 and int(b.status_gado().faltam_racao) == 0, "previsão inclui as crias")
	b.dormir(false)
	check(b.pintos == [1,1] and b.galinhas == 1 and b.alimentadas == 1 and b.pintos_alimentados == 1 and b.silo == 0, "amanhecer repõe alimentação sem alterar contagem de aves")
	# Incubação existente e capacidade são mantidas.
	var h = nova()
	h.galinhas = 1
	h.aves = A.ajustar([],1)
	h.alimentadas = 1
	h.inv.ovo = 1
	coop(h)
	check(h.contexto().tipo == "chocar" and h.usar().ok and h.chocando == [D.DIAS_CHOCAR] and int(h.inv.ovo) == 0, "incubação ocupa uma vaga")
	for i in range(D.DIAS_CHOCAR):
		h.dormir(false)
	check(h.pintos == [0] and h.chocando.is_empty(), "nascimento não amadurece na mesma noite")
	h.dormir(false)
	check(h.pintos == [0], "recém-nascido aguarda ração para crescer")
	h.gold = 5000
	check(h.comprar("galinha").ok and h.comprar("galinha").ok and not h.comprar("galinha").ok, "cria reserva vaga inclusive contra encomendas")
	# Compatibilidade das partidas não configuradas.
	var leg = F.new()
	leg.pintos = [D.DIAS_PINTO-1]
	leg.dormir(false)
	check(leg.pintos.is_empty() and leg.galinhas == 3 and not leg.para_dict().has("pintos_alimentados"), "legado continua com crescimento anterior")
	print("CRIAS checks=%d falhas=%d" % [checks,falhas])
	if falhas == 0:
		print("CRIAS_OK")
	quit(0 if falhas == 0 else 1)
