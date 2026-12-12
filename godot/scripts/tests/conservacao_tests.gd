extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const D = preload("res://scripts/sim/defs.gd")
const G = preload("res://scripts/sim/gado.gd")
const MAX = preload("res://scripts/sim/estoque_tx.gd").MAX_PILHA
const SLOT := "user://mm22c_teste.json"
var checks := 0
var falhas := 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error(msg)

func _init() -> void:
	call_deferred("rodar")

func reabrir(s):
	var t = F.new()
	check(s.salvar(SLOT) and t.carregar(SLOT) == "", "reabrir " + F.validar(s.para_dict()))
	return t

func rodar() -> void:
	var s = F.new()
	var inicial: Dictionary = s.para_dict()
	for ruim in [true, "1", -1, 1.5, NAN, INF, MAX + 1, null]:
		for campo in ["inv", "remessa", "despensa", "entregas", "ouro", "amizades", "pedido"]:
			var d := inicial.duplicate(true)
			match campo:
				"ouro": d.ouro = F.MAX_OURO + 1 if ruim is int and ruim > MAX else ruim
				"amizades": d.amizades.teo.pontos = ruim
				"pedido": d.pedido = {"item":"nabo","qtd":ruim,"dia":1,"prazo":3,"feito":false}
				"entregas": d.entregas.racao = ruim
				_: d[campo].nabo = ruim
			check(s.de_dict(d) != "" and s.para_dict() == inicial, "recusa atômica " + campo + str(ruim))
	for campo in ["inv","despensa","remessa","entregas"]:
		var d := inicial.duplicate(true)
		d[campo].fantasma = 1
		check(s.de_dict(d) != "" and s.para_dict() == inicial, "id desconhecido " + campo)
	s.inv.racao = MAX
	var antes: Dictionary = s.para_dict()
	check(not s.comprar("racao", true).ok and s.para_dict() == antes, "balcão sem cobrança")
	check(s.comprar("racao").ok, "encomenda")
	var pago: int = s.gold
	s.dormir(false)
	check(s.day == 2 and s.entregas.racao == 6 and s.ultima_entrega.is_empty(), "entrega adiada")
	s = reabrir(s)
	s.inv.racao -= 6
	s.dormir(false)
	check(s.inv.racao == MAX and s.entregas.is_empty() and s.gold == pago, "entrega sem cobrar novamente")
	s = reabrir(s)
	s.inv.racao -= 6
	s.dormir(false)
	check(s.inv.racao == MAX-6, "sem duplicar entrega")
	s = F.new()
	s.inv.truta = MAX
	s.vizinhos.amizades.teo.pontos = 300
	pago = s.gold
	s._eventos_amizade()
	check(s.inv.carpa == 1 and s.prog.premios == ["teo_amigo"] and s.gold == pago, "prêmio composto indivisível")
	var fila: Dictionary = s.para_dict()
	check(fila.versao == 18 and s.prog.historia_pendente("teo_amigo"), "cena independente")
	for ids in [["teo_amigo","teo_amigo"], ["teo_proximo"], ["fantasma"], [], true]:
		var adulterado := fila.duplicate(true)
		adulterado.premios = ids
		check(s.de_dict(adulterado) != "" and s.para_dict() == fila, "fila inválida")
	s = reabrir(s)
	s.dormir(false)
	check(s.gold == pago and s.prog.premios.size() == 1, "prêmio continua bloqueado")
	s.inv.truta -= 3
	s.dormir(false)
	s = reabrir(s)
	s._eventos_amizade()
	s.dormir(false)
	check(s.inv.truta == MAX-1 and s.gold == pago+100 and s.prog.premios.is_empty(), "prêmio pago uma vez")
	s = F.new()
	s.prog.missoes_ok = ["chegada","lavrar","plantar","regar"]
	s.inv.racao = MAX
	s._ev("ovos")
	s = reabrir(s)
	check(s.prog.premios.has("galinheiro"), "direito de missão salvo")
	s.inv.racao -= 5
	s.dormir(false)
	s._ev("ovos")
	check(s.inv.racao == MAX-1 and s.prog.premios.is_empty(), "missão única")
	s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
	s.prog.somar("colher",1)
	s.dormir(false)
	s.dormir(false)
	s.inv.adubo = MAX
	antes = s.para_dict()
	check(not s.ler_carta("lucia_colheita").ok and s.para_dict() == antes, "anexo bloqueado")
	s = reabrir(s)
	s.inv.adubo -= 2
	check(s.ler_carta("lucia_colheita").nova and not s.ler_carta("lucia_colheita").nova and s.inv.adubo == MAX-1, "anexo único")
	s = F.new()
	s.inv.nabo = MAX
	s.loc = "fazenda"
	s.pos = F._centro(Vector2i(8,12))
	s.facing = "baixo"
	s.tool_idx = 3
	s.soil[s.alvo()] = {"lavrado":true,"molhado":false,"cultura":"nabo","idade":D.CROPS.nabo.dias}
	antes = s.para_dict()
	check(s.usar().motivo == "limite_quantidade" and s.para_dict() == antes, "colheita conserva planta, energia, solo e XP")
	s.inv[s.peixe_da_linha()] = MAX
	antes = s.para_dict()
	check(not s.pescar_resolver(true).ok and s.para_dict() == antes, "peixe permanece na lagoa")
	check(s.presentear("teo","nabo").ok, "presente aceito")
	antes = s.para_dict()
	check(not s.presentear("teo","nabo").ok and s.para_dict() == antes, "recusa sem perda")
	s.pos = F._centro(Vector2i(18,8))
	s.facing = "cima"
	s.composto.pronto = 2
	s.inv.adubo = MAX-1
	antes = s.para_dict()
	check(not s.recolher_composto().ok and s.para_dict() == antes, "composto inteiro")
	s.gado = [G.novo(0,1,false)]
	s.gado[0].leite = 1
	s.inv.leite = MAX
	antes = s.para_dict()
	check(not s._usar_zebu("ordenhar_zebu", {"zebu":0}).ok and s.para_dict() == antes, "leite não retirado")
	s = F.new()
	s.remessa.nabo = MAX
	s.gold = F.MAX_OURO
	s.dormir(false)
	check(s.remessa.get("nabo") == MAX and s.gold == F.MAX_OURO, "preserva remessa sem espaço para crédito")
	s.gold = 0
	s.dormir(false)
	check(s.remessa.is_empty() and s.gold > MAX and F.validar(s.para_dict()) == "", "venda grande recarregável")
	print("CONSERVACAO checks=", checks, " falhas=", falhas)
	if falhas == 0:
		print("CONSERVACAO_OK")
	quit(int(falhas > 0))
