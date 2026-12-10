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

func rodar() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(P.CAMINHO))
	check(P.validar(d) == "", "catálogo válido")
	var qtd: int = 0
	for id in P.MORADORES:
		qtd += d.moradores[id].size()
	check(qtd == 36, "26 ofertas anteriores e 10 novas")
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
