extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const D = preload("res://scripts/sim/defs.gd")
const E = preload("res://scripts/sim/estoques_lojas.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const Catalogo = preload("res://scripts/ui/catalogo.gd")
var checks: int = 0
var falhas: int = 0

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func entrada(es: Array, id: String) -> Dictionary:
	for e in es:
		if String(e.id) == id:
			return e
	return {}

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(E.CAMINHO))
	check(E.validar_catalogo(raw) == "", "catálogo autoral válido")
	var ruim: Dictionary = raw.duplicate(true)
	ruim.limites_diarios.racao = 1
	check(E.validar_catalogo(ruim) != "", "não racionar alimentação dos animais")
	ruim = raw.duplicate(true)
	ruim.limites_diarios.madeira = 1.5
	check(E.validar_catalogo(ruim) != "", "limite fracionário recusado")
	ruim = raw.duplicate(true)
	ruim.desbloqueios.zebu.condicoes = [{"tipo":"codigo_arbitrario"}]
	check(E.validar_catalogo(ruim) != "", "condição desconhecida recusada")
	var s = F.nova_carreira_configurada(Perfis.criar("vida_livre","classico"))
	s.gold = 5000
	s.loc = "oficina"
	s.pos = F._centro(Vector2i(12,5))
	s.facing = "cima"
	s.minute = 600.0
	check(s.estoque_restante("madeira") == 8 and s.estoque_restante("racao") == -1, "materiais limitados, ração livre")
	check(s.estoque_restante("semente_nabo") == -1, "sementes livres")
	var antes: Dictionary = s.para_dict()
	check(int(entrada(s.catalogo_oficina(),"madeira").get("estoque_restante",-1)) == 8 and s.para_dict() == antes, "consulta do estoque sem mutação")
	check(s.comprar_servico("madeira","oficina").ok and s.estoque_restante("madeira") == 7, "compra no balcão consome um lote")
	for i in range(7):
		check(s.comprar("madeira").ok, "catálogo geral usa o mesmo estoque")
	check(s.gold == 5000 - 8 * 72 and int(s.entregas.get("madeira",0)) == 32, "cobrança e quantidade dos oito lotes")
	check(s.estoque_restante("madeira") == 0 and s.estoque_restante("pedra") == 8, "estoques independentes por item")
	antes = s.para_dict()
	check(not s.comprar("madeira").ok and s.comprar("madeira").motivo == "estoque_esgotado" and s.para_dict() == antes, "esgotado não cobra nem altera save")
	check(bool(entrada(s.catalogo_oficina(),"madeira").get("desabilitado",false)), "estoque vazio desabilita entrada")
	check(int(antes.versao) == D.SAVE_VERSION_ESTOQUE and F.validar(antes) == "", "save v14 preserva compras do dia")
	var salvo: Variant = JSON.parse_string(JSON.stringify(antes))
	var t = F.new()
	check(t.de_dict(salvo) == "" and t.estoque_restante("madeira") == 0 and t.entregas == s.entregas, "reabrir não restaura estoque antes da hora")
	for erro in [{"madeira":9},{"madeira":1.5},{"racao":2},{}]:
		var invalido: Dictionary = antes.duplicate(true)
		invalido.compras_lojas = erro
		check(t.de_dict(invalido) != "" and t.estoque_restante("madeira") == 0, "save inválido não altera estoque")
	var legado = F.new()
	legado.gold = 5000
	check(legado.estoque_restante("madeira") == -1 and legado.comprar("madeira").ok and not legado.para_dict().has("compras_lojas"), "partida legada mantém comércio anterior")
	t.dormir(false)
	check(t.estoque_restante("madeira") == 8 and t.compras_lojas.is_empty() and int(t.inv.get("madeira",0)) == 32, "amanhecer repõe e entrega uma vez")
	check(F.validar(t.para_dict()) == "" and not t.para_dict().has("compras_lojas"), "sem histórico diário desnecessário")
	var z = F.nova_carreira_configurada(Perfis.criar("vida_livre","classico"))
	z.gold = 5000
	check(bool(entrada(z.catalogo_mercearia(),"zebu").get("desabilitado",false)), "mercearia explica celeiro ainda bloqueado")
	check(z.comprar("zebu").motivo == "sem_celeiro" and z.gold == 5000, "desbloqueio checado na transação")
	z.obras["celeiro"] = {"estado":"pronta","lote":"sul_a","pedido":1,"pronta":1}
	check(not bool(entrada(z.catalogo_mercearia(),"zebu").get("desabilitado",false)) and z.comprar("zebu").ok, "celeiro pronto libera encomenda")
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(480,270)
	var cat = Catalogo.new()
	root.add_child(cat)
	cat.abrir(s,ThemeDB.fallback_font,"oficina")
	cat.pagina = ceili(float(s.catalogo_oficina().size()) / cat.POR_PAG) - 1
	cat._monta("")
	await process_frame
	var b: Node = cat.find_child("item_madeira",true,false)
	check(b != null and b.disabled and String(b.text).contains("esgotado"), "UI: estoque vazio visível, sem botão de compra")
	cat.queue_free()
	await process_frame
	print("ESTOQUES_LOJAS checks=%d falhas=%d" % [checks,falhas])
	if falhas == 0:
		print("ESTOQUES_LOJAS_OK")
	quit(0 if falhas == 0 else 1)
