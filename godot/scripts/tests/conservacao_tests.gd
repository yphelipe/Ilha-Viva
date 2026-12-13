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

func _pomar_e_ninho() -> void:
	var s = F.new()
	s.day = 68
	s.loc = "fazenda"
	s.pos = F._centro(Vector2i(27,4))
	s.tool_idx = D.TOOLS.find("mao")
	s.facing = "cima"
	check(s.contexto().tipo == "colher_fruta" and s.nivel("coleta") == 0, "pomar no alcance")
	s.inv.laranja = MAX - 1
	var antes: Dictionary = s.para_dict()
	check(s.usar().motivo == "limite_quantidade" and s.para_dict() == antes, "duas laranjas exigem espaço para todo o lote")
	s = reabrir(s)
	check(s.fruta_disponivel("pomar1") and s.inv.laranja == MAX - 1, "a recarga preserva a safra recusada")
	s.inv.laranja -= 1
	check(s.usar().ok and s.inv.laranja == MAX and s.xp.coleta == 3, "colhe exatamente uma vez no limite")
	s = reabrir(s)
	check(not s.fruta_disponivel("pomar1") and not s.usar().ok and s.xp.coleta == 3, "reabertura sem fruta ou XP em dobro")
	# Uma data impossível não deve impedir a próxima safra nem alterar a partida aberta.
	var salvo: Dictionary = s.para_dict()
	for errado in [69, -1, 0, 1.5, true, "68", INF]:
		var d := salvo.duplicate(true)
		d.flores.pomar1 = errado
		check(s.de_dict(d) != "" and s.para_dict() == salvo, "dia de coleta inválido recusado antes da carga " + str(errado))
	var antigo := salvo.duplicate(true)
	antigo.erase("flores")
	check(F.validar(antigo) == "", "partida sem histórico de coleta continua compatível")
	var fracao := salvo.duplicate(true)
	fracao.alimentadas = 1.5
	check(s.de_dict(fracao) != "" and s.para_dict() == salvo, "fração de ave alimentada recusada sem mutação")
	s.pos = F._centro(Vector2i(18,8))
	s.ovos_prontos = 2
	s.inv.ovo = MAX - 1
	check(not s.usar().ok, "coleta parcial de ovos recusada")
	s = reabrir(s)
	check(s.ovos_prontos == 2 and s.inv.ovo == MAX - 1, "ovos guardados no ninho na reabertura")
	s.inv.ovo -= 1
	check(s.usar().ok and s.ovos_prontos == 0 and s.inv.ovo == MAX, "ovos cabem após liberar espaço")
	s = reabrir(s)
	check(s.ovos_prontos == 0 and s.inv.ovo == MAX, "ninho não duplica a coleta ao reabrir")

func rodar() -> void:
	_pomar_e_ninho()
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
	s.composto.pronto = 0
	s.ovos_prontos = 2
	s.inv.ovo = MAX-1
	antes = s.para_dict()
	check(s.contexto().tipo == "ovos" and not s.usar().ok and s.para_dict() == antes, "ninho intacto")
	s.gado = [G.novo(0,1,false)]
	s.gado[0].leite = 1
	s.inv.leite = MAX
	antes = s.para_dict()
	check(not s._usar_zebu("ordenhar_zebu", {"zebu":0}).ok and s.para_dict() == antes, "leite não retirado")
	s = F.new()
	s.day = 13
	s.minute = 700
	s.inv.nabo = 1
	s.gold = F.MAX_OURO
	antes = s.para_dict()
	check(s.concurso_inscrever("nabo").motivo == "limite_quantidade" and s.para_dict() == antes, "concurso sem inscrição nem débito")
	s = F.new()
	s.day = 31
	s.loc = "fazenda"
	s.tool_idx = D.TOOLS.find("mao")
	var alvos := {"colher_flor":"flor", "colher_fruta":"laranja"}
	for y in range(s.lay.h):
		for x in range(s.lay.w):
			var c := Vector2i(x,y)
			if s.lay.flor_em(c) == "" and s.lay.fruta_em(c) == "":
				continue
			s.pos = F._centro(c - Vector2i.DOWN)
			s.facing = "baixo"
			var tipo: String = s.contexto().tipo
			if alvos.has(tipo):
				s.inv[alvos[tipo]] = MAX
				antes = s.para_dict()
				check(s.usar().motivo == "limite_quantidade" and s.para_dict() == antes, "coleta preservada " + tipo)
				alvos.erase(tipo)
	check(alvos.is_empty(), "flor e laranja exercitadas")
	for o in s.lay.objects:
		if String(o.id).begins_with("toco_s") and o.has("recurso"):
			s.pos = F._centro(Vector2i(int(o.x), int(o.y)+1))
			s.facing = "cima"
			s.tool_idx = D.TOOLS.find("machado")
			s.inv.madeira = MAX-1
			antes = s.para_dict()
			check(s.usar().motivo == "limite_quantidade" and s.para_dict() == antes, "toco, energia e XP preservados")
			break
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
