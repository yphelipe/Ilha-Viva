extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const Tx = preload("res://scripts/sim/estoque_tx.gd")
const Caixa = preload("res://scripts/ui/remessa.gd")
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
	check(t.de_dict(JSON.parse_string(JSON.stringify(s.para_dict()))) == "", "reabrir lotes")
	return t

func rodar() -> void:
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(960,540)
	await process_frame
	var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
	s.tool_idx = 3
	s.loc = "fazenda"
	s.pos = F._centro(Vector2i(8,12))
	s.facing = "baixo"
	for saude in [79, 80, 90]:
		s.soil[s.alvo()] = {"lavrado":true, "molhado":false, "cultura":"nabo", "idade":4, "saude_solo":saude}
		check(s.contexto().rotulo.contains("selecionado") == (saude >= 80) and s.usar().ok, "seleção no canteiro")
	check(s.inv.nabo == 3 and s.selecionados == {"inv":2}, "dois selecionados e um normal")
	s.loc = "casa"
	s.pos = F._centro(Vector2i(12,9))
	s.facing = "dir"
	check(s.transferir_despensa("nabo",2,true).ok and s.selecionados == {"inv":1,"despensa":1}, "guarda normal antes do selecionado")
	s = reabrir(s)
	var d: Dictionary = s.para_dict()
	check(d.versao == 19, "schema condicional")
	for invalido in [{"inv":2},{"inv":0},{"despensa":1.5},{"remessa":1},{"x":1},true,{},null]:
		var ruim := d.duplicate(true)
		ruim.nabo_selecionado = invalido
		check(s.de_dict(ruim) != "" and s.para_dict() == d, "recusa divergência de graus")
	check(s.transferir_despensa("nabo",1,false).ok and s.selecionados.inv == 1, "retira normal")
	s.inv.ovo = 1
	s.pos = F._centro(Vector2i(12,6))
	s.facing = "cima"
	check(s.cozinhar("ensopado").ok and s.selecionados == {"despensa":1}, "cozinha consome ambos sem criar bônus")
	s.pos = F._centro(Vector2i(12,9))
	s.facing = "dir"
	check(s.transferir_despensa("nabo",1,false).ok and s.selecionados == {"inv":1}, "recupera selecionado")
	s = reabrir(s)
	check(s.presentear("teo","nabo").ok and s.selecionados.is_empty(), "presente não deixa grau órfão")
	s.energy = 1
	check(s._receber("nabo",1,true) and s.comer("nabo").ok and s.selecionados.is_empty(), "consumo elimina marca")
	s.loc = "fazenda"
	s.pos = F._centro(Vector2i(4,11))
	s.facing = "cima"
	s.day = 13
	s.minute = 700
	s.inv.nabo = 20
	s.selecionados.inv = 7
	s.mercado.nabo = 5
	var antes: Dictionary = s.para_dict()
	var base: int = s.valor_item("nabo",18)
	var oferta: int = s.cotar_remessa({"nabo":18})
	check(oferta == base + (base - s.valor_item("nabo",13))/10 and oferta > base and s.para_dict() == antes, "preço na feira, curva única e consulta pura")
	var caixa = Caixa.new()
	root.add_child(caixa)
	caixa.abrir(s, ThemeDB.fallback_font)
	caixa._definir("nabo",18)
	await process_frame
	var visivel := false
	for linha in caixa.corpo.get_children():
		if linha is Label:
			check(linha.size.x < 192, "preço e graus não sobrepõem botões")
		if linha is Label and linha.text.contains("5 sel. (+10%)"):
			visivel = linha.size.x <= 192
	check(visivel and caixa.total_lbl.text.contains(str(oferta)) and s.para_dict() == antes, "rascunho mostra selecionados e valor sem mutação")
	if OS.get_environment("MM22C_OUT") != "" and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("MM22C_OUT") + "/qualidade.png")
	caixa.fechar_menu()
	await process_frame
	check(s.configurar_remessa({"nabo":18}).ok and s.selecionados == {"inv":2,"remessa":5}, "move cinco selecionados")
	check(s.configurar_remessa({"nabo":17}).ok and s.selecionados.remessa == 5, "retirada normal primeiro")
	check(s.configurar_remessa({"nabo":18}).ok and s.cotar_remessa(s.remessa) == oferta, "ida e volta sem arbitragem")
	s = reabrir(s)
	var ouro: int = s.gold
	var vendido: int = s.prog.stats.get("ouro_vendido",0)
	s.dormir(false)
	check(s.gold >= ouro + oferta and s.prog.stats.ouro_vendido == vendido + oferta and s.mercado.nabo == 11, "liquidação e saturação por identidade")
	check(s.selecionados == {"inv":2} and s.remessa.is_empty(), "só graus vendidos saem")
	for n in range(6):
		for especial in range(n+1):
			for q in range(n+1):
				s.inv.nabo = n
				s.despensa = {}
				s.selecionados = {"inv":especial} if especial else {}
				var tx := Tx.lotes(s, ["inv","despensa"], [{"nabo":q},{}], [{},{"nabo":q}], true)
				check(tx.ok and s.selecionados_em("despensa","nabo") == maxi(0,q-n+especial) and s.selecionados_em("inv","nabo") + s.selecionados_em("despensa","nabo") == especial and Tx.graus_validos(s.selecionados,s), "conservação de graus")
	print("QUALIDADE checks=", checks," falhas=",falhas)
	if falhas == 0:
		print("QUALIDADE_OK")
	quit(int(falhas > 0))
