extends SceneTree
## Positivos, negativos, conservação de itens, migração, persistência e toque nativo.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Despensa = preload("res://scripts/ui/despensa.gd")
var checks: int = 0
var falhas: int = 0

func check(c: bool, m: String) -> void:
	checks += 1
	if not c:
		falhas += 1
		push_error("FALHA: " + m)

func _init() -> void:
	call_deferred("rodar")

func toque(tela: Node, nome: String) -> void:
	var b = tela.find_child(nome, true, false)
	check(b != null and not b.disabled, "controle acessível: " + nome)
	if b == null or b.disabled:
		return
	var e := InputEventScreenTouch.new()
	e.index = 0
	e.pressed = true
	b.gui_input.emit(e)

func total(s: Object, id: String) -> int:
	return int(s.inv.get(id, 0)) + int(s.despensa.get(id, 0)) + int(s.remessa.get(id, 0))

func rodar() -> void:
	var s = FarmSim.new()
	s.clima_forcado = "sol"
	var antes: Dictionary = s.para_dict()
	check(not s.transferir_despensa("semente_nabo", 1, true).ok and s.para_dict() == antes, "bloqueia acesso remoto")
	s.loc = "casa"
	s.pos = FarmSim._centro(Vector2i(12,9))
	s.facing = "dir"
	check(s.contexto().tipo == "despensa", "contexto na pegada do móvel")
	antes = s.para_dict()
	check(s.usar().ok and s.para_dict() == antes, "abrir não modifica recursos")
	for q in [0, -1, 1.5, "1", 13, 2147483648.0]:
		check(not s.transferir_despensa("semente_nabo", q, true).ok and s.para_dict() == antes, "quantidade inválida sem efeito: " + str(q))
	check(not s.transferir_despensa("fantasma", 1, true).ok and s.para_dict() == antes, "item desconhecido recusado")
	check(s.transferir_despensa("semente_nabo", 4, true).ok, "guardar quatro sementes")
	check(s.inv.semente_nabo == 8 and s.despensa.semente_nabo == 4 and total(s,"semente_nabo") == 12, "conservação das sementes")
	check(s.transferir_despensa("semente_nabo", 1, false).ok and s.inv.semente_nabo == 9 and s.despensa.semente_nabo == 3, "retira uma semente")
	s.inv.ovo = 3
	check(s.transferir_despensa("ovo", 2, true).ok, "guardar ovos")
	check(not s.pode_cozinhar("omelete"), "cozinha não usa ovos guardados")
	check(int(s.remessa_disponiveis().get("ovo", 0)) == 1, "remessa exclui despensa")
	var path := "user://qa_despensa_v5.json"
	check(s.salvar(path), "salva estoque doméstico")
	var l = FarmSim.new()
	check(l.carregar(path) == "" and l.para_dict() == s.para_dict(), "reabre mochila, remessa e despensa integralmente")
	check(int(l.para_dict().versao) == Defs.SAVE_VERSION_PLANTAS, "schema atual (mapa com planta revisada = v10)")
	var v4: Dictionary = s.para_dict()
	v4.versao = 4
	v4.erase("revisoes_salas")
	v4.erase("despensa")
	v4.erase("manejo_solo")
	var migra = FarmSim.new()
	check(migra.de_dict(v4) == "" and migra.despensa.is_empty() and migra.inv == s.inv, "v4 migra sem alterar itens")
	var original: Dictionary = l.para_dict()
	for bad in [5, {"ovo": -1}, {"ovo": "2"}, {"ovo": 0.5}, {"fantasma": 1}]:
		var d: Dictionary = original.duplicate(true)
		d.despensa = bad
		check(l.de_dict(d) != "" and l.para_dict() == original, "save inválido não modifica estado: " + str(bad))
	var ausente: Dictionary = original.duplicate(true)
	ausente.erase("despensa")
	check(l.de_dict(ausente) != "" and l.para_dict() == original, "v5 exige despensa")
	l.dormir(false)
	check(l.despensa.ovo == 2 and l.despensa.semente_nabo == 3, "virada de dia preserva estoque")
	# Fixture de UI: todas as categorias com itens, inclusive os insumos.
	l.loc = "casa"
	l.pos = FarmSim._centro(Vector2i(12,9))
	l.facing = "dir"
	for id in Defs.ITENS:
		l.inv[id] = 2
	var n0: int = total(l, "semente_nabo")
	var ui: CanvasLayer = Despensa.new()
	root.add_child(ui)
	ui.abrir(l, ThemeDB.fallback_font)
	await process_frame
	toque(ui, "modo")
	toque(ui, "guardar_semente_nabo")
	check(int(l.inv.semente_nabo) == 0 and total(l,"semente_nabo") == n0, "toque guarda pilha inteira")
	toque(ui, "modo")
	toque(ui, "retirar_semente_nabo")
	check(l.inv.semente_nabo == 1 and total(l,"semente_nabo") == n0, "toque retira unidade")
	check(ui.pagina == 0 and ui.find_child("guardar_adubo", true, false) != null and ui.find_child("retirar_semente_nabo", true, false) != null, "duas grades: mochila (guardar) e casa (retirar) com todas as categorias")
	toque(ui, "guardar_adubo")
	check(l.despensa.adubo == 1 and l.inv.adubo == 1, "insumo armazenado por toque")
	toque(ui, "fechar")
	await process_frame
	check(not is_instance_valid(ui) or ui.is_queued_for_deletion(), "menu liberado")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("DESPENSA_TESTES checks=", checks, " falhas=", falhas)
	if falhas == 0:
		print("DESPENSA_TESTES_OK")
	quit(0 if falhas == 0 else 1)
