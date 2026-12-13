extends SceneTree
## Percurso real desde a criação. Não reposiciona o jogador nem injeta recursos.
const Main = preload("res://scripts/main.gd")
const QA = preload("res://scripts/tests/qa_play.gd")
const Farm = preload("res://scripts/sim/farm_sim.gd")

func _init() -> void:
	call_deferred("rodar")

func rodar() -> void:
	root.content_scale_size = Vector2i(480,270)
	var m = Main.new()
	m.save_path = "user://abertura_mm23_%d.json" % Time.get_ticks_usec()
	root.add_child(m)
	var qa = QA.new()
	root.add_child(qa)
	qa.main = m
	qa.saida = OS.get_environment("MM23_OUT")
	await process_frame
	var tela: Node
	for filho in m.get_children():
		if filho.has_method("selecionar_dificuldade"):
			tela = filho
	for botao in ["modo_vida_livre","opcao_intro","avatar_masculino","comecar"]:
		qa.ok(qa.h1_pressiona(tela,botao),botao)
	await qa.quadros(3)
	var s = m.sim
	qa.ok(not m.pausado and s.gold == 250 and s.galinhas == 0 and s.avatar == "masculino","abertura clássica")
	var sementes: int = s.inv.semente_nabo
	var energia: int = s.energy
	qa.ok(await qa.caminhar(Vector2i(10,11),"fazenda") and qa.distancia_andada > 0,"caminho ao canteiro")
	await qa.virar("baixo")
	for ferramenta in [0,2,1]:
		var r = await qa.usar_ferramenta(ferramenta)
		qa.ok(r.ok,"uso de ferramenta %d" % ferramenta)
		if ferramenta == 0:
			m._abrir_menu()
			var menu: Node = m.get_child(-1)
			qa.ok(qa.h1_pressiona(menu,"aba_planejar"),"planejamento do canteiro")
			await qa.foto("manejo_mm23")
			qa.ok(qa.h1_pressiona(menu,"abrir_pesca"),"pesqueiros")
			await qa.foto("pesca_mm23")
			qa.ok(qa.h1_pressiona(menu,"voltar_pesca") and qa.h1_pressiona(menu,"abrir_rotas"),"consulta rotas")
			await qa.foto("rotas_mm24")
			qa.ok(qa.h1_pressiona(menu,"rota_barril") and s.guia.destino == "barril","volta ao canteiro com orientação")
			await qa.quadros(3)
	var c := Vector2i(10,12)
	qa.ok(s.soil.has(c) and s.soil[c].cultura == "nabo" and s.soil[c].molhado,"plantio e rega")
	qa.ok(s.inv.semente_nabo == sementes-1 and s.energy < energia and s.gold == 250,"gastos do plantio")
	await qa.foto("abertura_mm23")
	qa.ok(m.hud.lbl_guia.text.begins_with("Barril"),"orientação no HUD")
	var rec = Farm.new()
	qa.ok(m._salvar_sessao() and rec.carregar(m.save_path) == "" and rec.soil.has(c) and rec.soil[c].molhado and rec.soil[c].cultura == "nabo" and rec.inv == s.inv,"reabre carreira")
	# MM30. A partir do primeiro canteiro salvo, a política simula o restante
	# da estação. Só a abertura acima usa controles e deslocamento em cena.
	rec.tool_idx = Farm.Defs.TOOLS.find("mao")
	qa.ok(rec.contexto().get("detalhe_hud","")=="Nabo · 4 noite(s) · Úmido","indicação do canteiro")
	var lab = preload("res://scripts/tests/politica_mm23.gd").new("misto","classico",3030)
	lab.s = rec
	for dia in 28:
		lab.dia()
		qa.ok(lab.erro=="" and lab.s.day==dia+2 and lab.s.gold>=0,"dia %d caixa %d" % [lab.s.day,lab.s.gold])
		if dia%7==6:
			var novo = Farm.new()
			var persistiu: bool = lab.s.salvar(m.save_path) and novo.carregar(m.save_path)==""
			qa.ok(persistiu and novo.day==lab.s.day and novo.gold==lab.s.gold,"disco")
			if not persistiu:
				break
			lab.s = novo
	qa.ok(lab.s.estacao()==1 and lab.s.avatar=="masculino","mesma carreira no verão")
	# O teste avança 28 dias de uma vez, com a música do primeiro dia
	# ainda em execução. Deixar a mistura terminar antes de liberar a cena.
	m.set_process(false)
	for canal in m.audio.get_children():
		if canal is AudioStreamPlayer:
			canal.stop()
	await create_timer(0.35).timeout
	var resultado:=int(qa.falhas > 0)
	qa.queue_free()
	m.queue_free()
	await process_frame
	await process_frame
	if not resultado:
		print("ABERTURA_MM23_OK")
	quit(resultado)
