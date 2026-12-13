extends SceneTree
## Contratos declarativos autorais: dados válidos, desbloqueios e viabilidade sazonal.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/pedidos_catalogo.gd")
const C = preload("res://scripts/sim/condicoes_mundo.gd")
const O = preload("res://scripts/sim/obras_prop.gd")
const D = preload("res://scripts/sim/defs.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
var checks: int = 0
var falhas: int = 0

func check(v: bool, msg: String) -> void:
	checks += 1
	if not v:
		falhas += 1
		print("FALHA: ", msg)

func tem(ofertas: Array, item: String) -> bool:
	for e in ofertas:
		if String(e.item) == item:
			return true
	return false

func _init() -> void:
	call_deferred("rodar")

# O jogador aprende uma técnica, prepara o prato e pode receber uma encomenda na estação.
func testar_estacao(est: int, dono: String, tecnica: String, prato: String, ingredientes: Array) -> void:
	var s = F.nova_carreira_configurada(Perfis.criar("vida_livre","classico"))
	s.day = est * D.DIAS_ESTACAO + 8
	s.minute = 600
	s.loc = "casa"
	s.facing = "cima"
	s.pos = F._centro(Vector2i(12,6))
	s.tool_idx = D.TOOLS.find("mao")
	for pericia in D.PERICIAS:
		s.xp[pericia] = D.XP_NIVEL[4]
	for id in ingredientes:
		s.inv[id] = 1
	s.inv[prato] = 1
	check(not tem(P.ofertas(s,dono),prato),"ter produto não ensina a técnica "+tecnica)
	s.inv.erase(prato)
	check(s.cozinhar(tecnica).ok and s.inv.get(prato,0)==1,"preparo "+tecnica)
	for i in 4:
		s.day = i * D.DIAS_ESTACAO + 8
		check(tem(P.ofertas(s,dono),prato)==(i==est),"oferta sazonal "+tecnica)
	s.day = est * D.DIAS_ESTACAO + 8
	s.vizinhos._ganha(dono,100)
	# A ordem dos pedidos varia por dia. Testar uma seleção do catálogo real.
	for dia in range(est * D.DIAS_ESTACAO+8,(est+1)*D.DIAS_ESTACAO+1):
		s.day = dia
		s.pedido = {}
		s._atualiza_pedido()
		if s.pedido.get("item","")==prato:
			break
	check(s.pedido.get("item","")==prato and s.dono_pedido(s.pedido)==dono,"contrato sorteado "+tecnica)
	if s.pedido.get("item","")!=prato:
		return
	var outro = F.new()
	check(outro.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))=="" and outro.pedido==s.pedido,"retoma pedido "+tecnica)
	var antes: int = outro.gold
	var premio: int = F.recompensa_pedido(outro.pedido)
	check(not outro.entregar_pedido(dono).ok and outro.gold==antes,"sem entrega remota")
	outro.loc="mercearia" if dono=="lucia" else "oficina"
	outro.pos=F._centro(Vector2i(4,8) if dono=="lucia" else Vector2i(8,7))
	outro.facing="cima"
	check(outro.entregar_pedido(dono).ok and outro.inv.get(prato,0)==0 and outro.gold==antes+premio,"entrega exata "+tecnica)
	var fim = F.new()
	check(fim.de_dict(JSON.parse_string(JSON.stringify(outro.para_dict())))=="" and fim.pedido.get("feito",false),"entrega persistente "+tecnica)
	fim.inv[prato]=1
	check(not fim.entregar_pedido(dono).ok and fim.gold==antes+premio and fim.inv[prato]==1,"sem prêmio duplo "+tecnica)

func rodar() -> void:
	testar_estacao(0,"lucia","omelete_roca","omelete",["ovo","nabo"])
	testar_estacao(1,"bento","bolinho_raiz","bolinho_bagre",["bagre","milho"])
	testar_estacao(2,"bento","truta_pomar","molho_peixe",["truta","laranja","abobora"])
	testar_estacao(3,"lucia","caldo_canoa","caldo_peixe",["carpa","mandioca"])
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(P.CAMINHO))
	check(P.validar(d) == "", "catálogo válido")
	var qtd: int = 0
	for id in P.MORADORES:
		qtd += d.moradores[id].size()
	var convites := 0
	for id in P.MORADORES:
		convites += d.moradores[id].filter(func(p): return p.id.begins_with("convite_")).size()
	check(qtd == 52 and convites == 12, "36 ofertas anteriores, quatro sazonais e doze convites")
	var ruim: Dictionary = d.duplicate(true)
	ruim.moradores.teo[0].condicoes = [{"tipo":"executar_codigo"}]
	check(P.validar(ruim) != "", "regra desconhecida recusada")
	ruim = d.duplicate(true)
	ruim.moradores.teo[0].qtd = 2.5
	check(P.validar(ruim) != "", "quantidade fracionária recusada")
	var s = F.nova_carreira_configurada(Perfis.criar("vida_livre", "classico"))
	s.day = 85
	s.galinhas = 0
	s.gold = 0
	s.inv.clear()
	check(not s.pedido_viavel("ovo", 5) and not s.pedido_viavel("leite", 2), "sem animais não promete ovos/leite")
	check(not s.pedido_viavel("carpa", 2), "sem vara não promete peixe")
	check(not s.pedido_viavel("abobora", 2), "inverno sem abóbora")
	check(not tem(P.ofertas(s, "lucia"), "ovo"), "oferta de ovos bloqueada")
	s.inv.ovo = 5
	check(s.pedido_viavel("ovo", 5) and tem(P.ofertas(s, "lucia"), "ovo"), "produto em estoque pode ser entregue")
	s.inv.clear()
	s.day = 84
	s.gold = 9999
	check(not s.pedido_viavel("abobora", 2), "ciclo de oito dias não cabe no pedido")
	check(not s.pedido_viavel("nabo", 4), "plantio tardio não atravessa inverno")
	s.soil[Vector2i(7,12)] = {"lavrado":true, "molhado":false, "cultura":"abobora", "idade":8}
	s.soil[Vector2i(8,12)] = {"lavrado":true, "molhado":false, "cultura":"abobora", "idade":8}
	check(s.pedido_viavel("abobora", 2), "plantas já maduras viabilizam o pedido")
	s.soil.clear()
	s.day = 15
	s.inv.mandioca = 3
	check(not tem(P.ofertas(s, "lucia"), "farinha"), "obra ainda não construída")
	s.obras["reforma_cabana"] = {"estado":"pronta","lote":"","pedido":3,"pronta":6}
	check(tem(P.ofertas(s, "lucia"), "farinha"), "produto de oficina aparece após desbloqueio")
	# Máquina: capacidade é temporal, não apenas os slots vazios neste instante.
	var cat: Dictionary = O.dados().beneficio.duplicate(true)
	check(O.ben_validar_catalogo(cat) == "", "catálogo de produção válido")
	var cat_ruim: Dictionary = cat.duplicate(true)
	cat_ruim.receitas.farinha.dias = 0
	check(O.ben_validar_catalogo(cat_ruim) != "", "produção instantânea inválida")
	cat_ruim = cat.duplicate(true)
	cat_ruim.receitas.farinha.ing = {"fuba": 1}
	cat_ruim.receitas.fuba.ing = {"farinha": 1}
	check(O.ben_validar_catalogo(cat_ruim) != "", "dependência cíclica recusada")
	cat_ruim = cat.duplicate(true)
	cat_ruim.receitas.farinha.ing = {"mandioca": -1}
	check(O.ben_validar_catalogo(cat_ruim) != "", "ingrediente negativo recusado")
	check(O.ben_validar([{"r": "farinha", "pronto": 15.5}]) != "", "save não trunca prazo fracionário")
	s.inv.mandioca = 9
	check(s.pedido_viavel("farinha", 6, 2), "três lotes em dois dias com dois slots")
	check(not s.pedido_viavel("farinha", 6, 1), "três lotes não cabem em um dia")
	s.beneficio = [{"r":"fuba","pronto":s.day}, {"r":"achard","pronto":s.day+1}]
	var fila_antes: Array = s.beneficio.duplicate(true)
	check(s.pedido_viavel("farinha", 4, 2), "slots liberados por coleta entram no planejamento")
	check(not s.pedido_viavel("farinha", 4, 1), "slot ocupado além do início impede promessa")
	check(s.beneficio == fila_antes and int(s.inv.mandioca) == 9, "planejamento não coleta nem consome")
	s.beneficio = [{"r":"farinha","pronto":s.day}]
	check(s.pedido_viavel("farinha", 2, 0), "produto pronto pode ser entregue hoje")
	s.beneficio = [{"r":"farinha","pronto":s.day+1}]
	check(not s.pedido_viavel("farinha", 2, 0), "produto futuro não pode ser entregue hoje")
	s.beneficio.clear()
	s.inv.mandioca = 3
	var antes: Dictionary = s.para_dict().duplicate(true)
	P.ofertas(s, "lucia")
	check(s.para_dict() == antes, "consulta de ofertas não altera estado")
	s.pedido = {"item":"ovo","qtd":4,"dia":s.day,"prazo":s.day+6,"feito":false,"morador":"lucia"}
	s.vizinhos._ganha("lucia",100)
	var pedido_antes: Dictionary = s.pedido.duplicate(true)
	s._atualiza_pedido()
	check(s.pedido == pedido_antes, "pedido existente preservado")
	var l = F.new()
	l.day = 85
	check(not l._gera_pedido("teo").is_empty(), "legado mantém pedidos válidos")
	print("PEDIDOS_DADOS checks=",checks," falhas=",falhas)
	if falhas == 0:
		print("PEDIDOS_DADOS_OK")
	quit(0 if falhas == 0 else 1)
