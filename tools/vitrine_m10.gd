extends "carreira_m10.gd"
## Limites de compra por toque sobre uma CÓPIA da carreira junto à Lúcia.
## M10_RETORNO aponta para o arquivo que carreira_m10.gd deixou em M10_SLOTS.
## Alteramos saldo, obra e reservas só para ensaiar os limites da interface.
## Em janela, M10_OUT opcional produz capturas 1:1 nos dois formatos.
## Sem janela use M10_LARGURA=480 ou 585 para fixar a área lógica do jogo.

var largura: int
var concluidas := 0
var legiveis := 0

func conferir_rotulos(p: Control) -> void:
	var caixa := p.get_global_rect()
	assert(root.get_visible_rect().encloses(caixa))
	var usados: Array[Rect2] = []
	for n: Control in p.get_children():
		if n is Label or n is Button:
			var r := n.get_global_rect()
			assert(caixa.encloses(r), str([n.name, caixa, r]))
			if n is Label:
				assert(n.get_visible_line_count() == n.get_line_count(), str([n.name, n.text]))
			for anterior in usados:
				assert(not r.intersects(anterior), str([n.name, r, anterior]))
			usados.append(r)
	legiveis += 1

func ficha(id: String, caso: String, capacidade: int, livres: int, dica: String):
	var preco := 300 if id == "galinha" else 1100
	var pendentes := int(s.entregas.get(id, 0))
	var bloqueado := livres == 0 or s.gold < preco
	assert(capacidade == livres + pendentes)
	tocar(m.touch.rect_a.get_center())
	await process_frame
	var antes := s.para_dict().duplicate(true)
	var arquivo := FileAccess.get_sha256(slot)
	for i in 4:
		if m.find_child("tile_" + id, true, false) != null: break
		await escolher("seguinte")
	var tile: Button = m.find_child("tile_" + id, true, false)
	assert(tile.dados.has("icone") and not tile.disabled)
	if id == "zebu":
		var pose: AtlasTexture = tile.dados.icone
		var img := pose.atlas.get_image()
		if img.is_compressed(): assert(img.decompress() == OK)
		assert(Rect2(img.get_used_rect()) == pose.region, "A silhueta deve caber inteira no slot")
	await botao(tile)
	await process_frame
	var p: Control = m.find_child("previa_animal", true, false)
	assert(p and p.is_visible_in_tree())
	conferir_rotulos(p)
	assert(p.get_node("destino").text == ("Galinheiro" if id == "galinha" else "Celeiro"))
	assert(p.get_node("saldo").text == "Saldo    %d moedas" % s.gold)
	assert(p.get_node("preco").text == "Preço    %d moedas" % preco)
	assert(p.get_node("vagas").text == "Vagas livres    %d de %d" % [livres, capacidade])
	assert(p.get_node("reservadas").text == "Reservas    %d" % pendentes)
	assert("Amanhã" in p.get_node("prazo").text)
	var orientacao: String = p.get_node("orientacao").text
	if s.gold < preco:
		assert(p.get_node("falta").text == "Faltam %d moedas" % (preco - s.gold))
	else:
		assert(p.get_node("troco").text == "Após pagar    %d moedas" % (s.gold - preco))
	if not dica.is_empty():
		assert(dica in orientacao, orientacao)
	var pagar: Button = p.get_node("confirmar_animal")
	assert(pagar.disabled == bloqueado and pagar.text == "Pagar %d moedas" % preco)
	await registrar("%d_%s_%s" % [largura, id, caso])
	var alvo := pagar.get_global_rect().get_center()
	if bloqueado:
		tocar(alvo)
		tocar(alvo)
		await process_frame
		await process_frame
		assert(p.is_visible_in_tree() and not m.find_child("recibo_animal", true, false))
		await escolher("cancelar_animal")
	else:
		assert(caso == "ultima" and livres == 1)
		await escolher("cancelar_animal")
		assert(s.para_dict() == antes and FileAccess.get_sha256(slot) == arquivo)
		await item(id)
		tocar(alvo)
		tocar(alvo)
		await process_frame
		await process_frame
		assert(m.find_child("recibo_animal", true, false))
		assert(s.gold == antes.ouro - preco and s.entregas[id] == capacidade)
		assert(s.previa_animal(id).vagas == 0 and Farm.validar(s.para_dict()).is_empty())
		var salvo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(slot))
		assert(salvo.ouro == s.gold and salvo.entregas[id] == capacidade)
		await escolher("voltar_animal")
	if bloqueado:
		assert(s.para_dict() == antes and FileAccess.get_sha256(slot) == arquivo)
	await escolher("fechar")
	assert(not m.tela_aberta)
	concluidas += 1
	print("M10_VITRINE ", largura, " ", id, " ", caso, " vagas=", livres, "/", capacidade, " bloqueado=", bloqueado, " saldo=", antes.ouro, "→", s.gold)

func rodar():
	filme = ""
	if DisplayServer.get_name() == "headless":
		root.size = Vector2i(int(OS.get_environment("M10_LARGURA")), 270)
		assert(root.size.x in [480,585])
		await process_frame
	slot = "user://vitrine_m10_%d.json" % OS.get_process_id()
	var origem := OS.get_environment("M10_RETORNO")
	var hash_origem := FileAccess.get_sha256(origem)
	assert(not hash_origem.is_empty())
	await retomar(origem)
	largura = int(root.get_visible_rect().size.x)
	assert(largura in [480, 585] and root.get_visible_rect().size.y == 270, str(root.get_visible_rect()))
	assert(s.contexto().tipo == "catalogo" and s.obras.celeiro.estado == "pronta")
	assert(s.galinhas == 0 and s.gado.is_empty() and s.vagas_galinheiro == 6 and s.entregas.is_empty())
	var saldo := s.gold
	s.gold = 250
	await ficha("galinha", "saldo", 6, 6, "")
	await ficha("zebu", "saldo", 2, 2, "")
	s.gold = saldo
	var obra: Dictionary = s.obras.celeiro
	s.obras.erase("celeiro")
	s._sincroniza_gado()
	await ficha("zebu", "sem_celeiro", 0, 0, "Bento")
	s.obras.celeiro = obra
	s._sincroniza_gado()
	for id in ["galinha", "zebu"]:
		var capacidade := 6 if id == "galinha" else 2
		s.gold = maxi(saldo, 2200) # Ainda há moedas para comprar quando o abrigo lota.
		s.entregas = {id: capacidade - 1}
		await ficha(id, "ultima", capacidade, 1, "Última vaga")
		await ficha(id, "lotado", capacidade, 0, "lotado")
	assert(FileAccess.get_sha256(origem) == hash_origem)
	await preload("encerrar_m08.gd").liberar(m)
	assert(concluidas == 7 and legiveis == 7)
	print("M10_VITRINE_OK ", largura, "x270 ", avatar, " 7 fichas, toques=", toques)
	quit()
