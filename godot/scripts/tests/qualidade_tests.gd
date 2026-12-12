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

func nabos(fontes: Dictionary) -> Dictionary:
	var graus := {}
	for fonte in fontes:
		graus[fonte] = {"nabo":{"selecionado":fontes[fonte]}}
	return graus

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
		check(s.contexto().rotulo.contains("+10%") == (saude >= 80) and s.usar().ok, "seleção no canteiro")
	check(s.inv.nabo == 3 and s.selecionados == nabos({"inv":2}), "dois selecionados e um normal")
	s.loc = "casa"
	s.pos = F._centro(Vector2i(12,9))
	s.facing = "dir"
	check(s.transferir_despensa("nabo",2,true).ok and s.selecionados == nabos({"inv":1,"despensa":1}), "guarda normal antes do selecionado")
	s = reabrir(s)
	var d: Dictionary = s.para_dict()
	check(d.versao == 21, "schema condicional")
	for invalido in [{"inv":2},{"inv":0},{"despensa":1.5},{"remessa":1},{"x":1},true,{},null]:
		var ruim := d.duplicate(true)
		ruim.erase("qualidade")
		ruim.versao = 19
		ruim.nabo_selecionado = invalido
		check(s.de_dict(ruim) != "" and s.para_dict() == d, "recusa divergência de graus")
	check(s.transferir_despensa("nabo",1,false).ok and s.selecionados_em("inv","nabo") == 1, "retira normal")
	s.inv.ovo = 1
	s.pos = F._centro(Vector2i(12,6))
	s.facing = "cima"
	check(s.cozinhar("ensopado").ok and s.selecionados == nabos({"despensa":1}), "cozinha consome ambos sem criar bônus")
	s.pos = F._centro(Vector2i(12,9))
	s.facing = "dir"
	check(s.transferir_despensa("nabo",1,false).ok and s.selecionados == nabos({"inv":1}), "recupera selecionado")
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
	s.selecionados = nabos({"inv":7})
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
	check(caixa.total_lbl.text.contains("+%d de seleção" % (oferta-base)),"diferença do grau em moedas")
	check(visivel and caixa.total_lbl.text.contains(str(oferta)) and s.para_dict() == antes, "rascunho mostra selecionados e valor sem mutação")
	if OS.get_environment("MM22C_OUT") != "" and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("MM22C_OUT") + "/qualidade.png")
	caixa.fechar_menu()
	await process_frame
	check(s.configurar_remessa({"nabo":18}).ok and s.selecionados == nabos({"inv":2,"remessa":5}), "move cinco selecionados")
	check(s.configurar_remessa({"nabo":17}).ok and s.selecionados_em("remessa","nabo") == 5, "retirada normal primeiro")
	check(s.configurar_remessa({"nabo":18}).ok and s.cotar_remessa(s.remessa) == oferta, "ida e volta sem arbitragem")
	s = reabrir(s)
	var ouro: int = s.gold
	var vendido: int = s.prog.stats.get("ouro_vendido",0)
	s.dormir(false)
	check(s.gold >= ouro + oferta and s.prog.stats.ouro_vendido == vendido + oferta and s.mercado.nabo == 11, "liquidação e saturação por identidade")
	check(s.selecionados == nabos({"inv":2}) and s.remessa.is_empty(), "só graus vendidos saem")
	for n in range(6):
		for especial in range(n+1):
			for q in range(n+1):
				s.inv.nabo = n
				s.despensa = {}
				s.selecionados = nabos({"inv":especial}) if especial else {}
				var tx := Tx.lotes(s, ["inv","despensa"], [{"nabo":q},{}], [{},{"nabo":q}], true)
				check(tx.ok and s.selecionados_em("despensa","nabo") == maxi(0,q-n+especial) and s.selecionados_em("inv","nabo") + s.selecionados_em("despensa","nabo") == especial and Tx.graus_validos(s.selecionados,s), "conservação de graus")
	seis_culturas()
	manejo()
	legados()
	print("QUALIDADE checks=", checks," falhas=",falhas)
	if falhas == 0:
		print("QUALIDADE_OK")
	quit(int(falhas > 0))

const Obras = preload("res://scripts/sim/obras_prop.gd")
const Defs = preload("res://scripts/sim/defs.gd")

func seis_culturas() -> void:
	var s = F.new()
	s.tool_idx = 3
	s.pos = F._centro(Vector2i(8,12))
	s.facing = "baixo"
	var plano := {}
	for id in Defs.CROPS:
		var dados: Dictionary = Defs.CROPS[id]
		s.day = 1 + int(dados.estacoes[0]) * Defs.DIAS_ESTACAO
		for saude in [79,80,100]:
			s.soil[s.alvo()] = {"lavrado":true,"molhado":false,"cultura":id,"idade":dados.dias,"saude_solo":saude}
			check(s.contexto().rotulo.contains("+10%") == (saude >= 80) and s.usar().ok,"limiar "+id)
		check(s.inv[id] == 3 and s.selecionados_em("inv",id) == 2,"graus "+id)
		plano[id] = 2
	s.day = 13
	s.minute = 700
	s.pos = F._centro(Vector2i(4,11))
	s.facing = "cima"
	var oferta := 0
	for id in plano:
		var base: int = s.valor_item(id,2)
		oferta += base + (base - s.valor_item(id,1))/10
		check(s.selecao_prevista(plano,id) == 1,"previsão individual "+id)
	check(s.cotar_remessa(plano) == oferta and s.configurar_remessa(plano).ok,"cesta mista")
	s = reabrir(s)
	var antes: Dictionary = s.para_dict()
	for lote in [null,{},false,{"x":1},{"selecionado":2},{"selecionado":0},{"selecionado":true},{"selecionado":0.5},{"normal":1,"selecionado":1}]:
		var ruim := antes.duplicate(true)
		ruim.qualidade.inv.milho = lote
		check(s.de_dict(ruim) != "" and s.para_dict() == antes,"grau inválido")
	for mapa in [null,{},{"x":{"nabo":{"selecionado":1}}},{"inv":{}},{"inv":{"semente_nabo":{"selecionado":1}}}]:
		var ruim := antes.duplicate(true)
		ruim.qualidade = mapa
		check(s.de_dict(ruim) != "" and s.para_dict() == antes,"fonte ou produto inválido")
	s.dormir(false)
	check(s.prog.stats.ouro_vendido == oferta and s.remessa.is_empty(),"liquidação mista")
	for id in plano:
		check(s.selecionados_em("inv",id) == 1 and s.inv[id] == 1,"sobra "+id)
	s.loc = "casa"
	s.pos = F._centro(Vector2i(12,6))
	s.facing = "cima"
	check(s._receber("tomate",1) and s.cozinhar("sopa_tomate").ok and not s.selecionados.inv.has("tomate") and not s.selecionados.inv.has("nabo"),"sopa de dois cultivos")
	s.loc = "mercearia"
	s.pos = F._centro(Vector2i(4,8))
	s.minute = 600
	s.pedido = {"item":"milho","qtd":1,"dia":14,"prazo":18,"feito":false,"morador":"lucia"}
	check(s.entregar_pedido("lucia").ok and not s.selecionados.inv.has("milho"),"pedido consome o grau")
	s = F.new()
	s.day = 13
	s.minute = 700
	check(s._receber("nabo",1,true) and s.concurso_inscrever("nabo").ok and s.selecionados.is_empty(),"concurso sem grau órfão")

func legados() -> void:
	var s = F.new()
	s.inv.nabo = 3
	s.despensa.nabo = 1
	s.remessa.nabo = 2
	var original := {"inv":2,"despensa":1,"remessa":1}
	s.selecionados = nabos(original)
	for versao in [19,20]:
		if versao == 20:
			s.day = 7
			s.obras.reforma_cabana = {"estado":"pronta","lote":"","pedido":3,"pronta":6}
			s = reabrir(s)
			s.pos = F._centro(Vector2i(45,10))
			s.facing = "cima"
			s.inv.mandioca = 5
			check(s._receber("mandioca",1,true) and Obras.ben_iniciar(s,"farinha",2).ok and s.selecionados == nabos(original),"máquina consome selecionado")
			s.inv.truta = 2147483647
			s.vizinhos.amizades.teo.pontos = 300
			s._eventos_amizade()
		var novo: Dictionary = s.para_dict()
		var d := novo.duplicate(true)
		d.versao = versao
		d.erase("qualidade")
		d.nabo_selecionado = original
		var t = F.new()
		check(t.de_dict(JSON.parse_string(JSON.stringify(d))) == "" and t.para_dict() == novo,"migra v%d" % versao)
		if versao == 20:
			check(t.beneficio.size() == 2 and t.prog.premios == ["teo_amigo"],"preserva fila e prêmio")
		d.qualidade = null
		check(t.de_dict(d) != "" and t.para_dict() == novo,"recusa esquemas misturados")

func manejo() -> void:
	const Solo = preload("res://scripts/sim/manejo_solo.gd")
	for id in Defs.CROPS:
		for saude in [38,50,56,68,79,80,100]:
			var lote := {"lavrado":true,"idade":0,"cultura":id,"saude_solo":saude,"ultima_cultura":"milho"}
			var p := Solo.planejar(lote,id)
			var noites := 0
			while lote.idade < Defs.CROPS[id].dias:
				Solo.regar(lote)
				lote.adubado = noites < p.doses
				Solo.noite(lote,0,"sol")
				noites += 1
			check(noites == p.noites and (Solo.saude(lote) >= 80) == p.possivel,"previsão "+id)
			var antes := Solo.saude(lote)
			Solo.colher(lote,id)
			check(antes - Solo.saude(lote) == p.perda and p.perda == (8 if id == "milho" else 4),"rotação "+id)
