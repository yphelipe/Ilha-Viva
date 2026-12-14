extends SceneTree
## MM17 | Integração dos perfis no jogo, save v11 e seleção real no menu.
const FarmSim = preload("res://scripts/sim/farm_sim.gd")
const Perfis = preload("res://scripts/sim/perfis_carreira.gd")
const Defs = preload("res://scripts/sim/defs.gd")
const Main = preload("res://scripts/main.gd")
const Avatares = preload("res://scripts/sim/avatares.gd")
const Animacoes = preload("res://scripts/world/catalogo_animacoes.gd")
const Apoio = preload("res://scripts/world/apoio_solo.gd")
var checks: int = 0
var falhas: int = 0

func _init() -> void:
	call_deferred("rodar")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error("FALHA: " + msg)

func rodar() -> void:
	var legado = FarmSim.new()
	var v10: Dictionary = legado.para_dict()
	check(v10.versao == 10 and not v10.has("carreira"),"save legado continua v10")
	check(legado.minutos_por_segundo()==Defs.MIN_PER_SECOND and legado.historia_guiada(),"ritmo legado")
	check(FarmSim.nova_carreira_configurada({})==null,"perfil invalido recusado")
	for modo in ["historia","vida_livre"]:
		for dif in ["tranquilo","classico","desafio"]:
			var cfg: Dictionary = Perfis.criar(modo,dif,true)
			var s = FarmSim.nova_carreira_configurada(cfg)
			var esperado: Dictionary = Perfis.inicio(cfg)
			check(s.gold==esperado.ouro and s.inv==esperado.inv and s.galinhas==0,"recursos "+str(cfg))
			check(s.historia_guiada()==(modo=="historia") and "intro" in s.prog.historia_vista,"modo e introducao")
			check(s.minutos_por_segundo()==Perfis.minutos_por_segundo(cfg),"relogio")
			s.tool_idx = Defs.TOOLS.find("enxada")
			check(s.custo_energia("lavrar")==Perfis.custo_energia(cfg,4) and s.custo_pesca()==Perfis.custo_energia(cfg,2),"energia aplicada")
			check(s.preco_venda("nabo")==Perfis.preco_venda(cfg,40),"venda aplicada")
			var before: Dictionary = s.para_dict()
			check(before.versao==11 and before.revisoes_salas=={"teo":4,"secagem":1,"remendos":1,"oficina":1,"mercearia":1} and before.carreira==cfg,"versao perfil e planta")
			check(not s.aplicar_inicio("classico") and s.para_dict()==before,"nao redefine carreira existente")
			var r = FarmSim.new()
			check(r.de_dict(before)=="" and r.para_dict()==before,"roundtrip v11")
			check(r.de_dict(v10)=="" and r.carreira.is_empty() and r.para_dict()==v10,"carregar legado limpa perfil")
			var ruim: Dictionary = before.duplicate(true)
			ruim.carreira.dificuldade="invalida"
			check(r.de_dict(ruim)!="" and r.para_dict()==v10,"perfil invalido atomico")
			ruim=before.duplicate(true)
			ruim.versao=10
			check(r.de_dict(ruim)!="" and r.para_dict()==v10,"recusa downgrade ambiguo")
			# Cotacao da remessa e pagamento usam a mesma regra, sem bonus
			# de feira ficticio provocado pelo multiplicador de dificuldade.
			s.inv.nabo=3
			var valor: int = s.cotar_remessa({"nabo":3})
			s.inv.nabo=0
			s.remessa={"nabo":3}
			var ouro0: int = s.gold
			s.dormir(false)
			check(s.gold==ouro0+valor and int(s.prog.stats.get("ouro_feira",0))==0,"remessa sem bonus ficticio")
	# Cena real: primeira execução, perfil selecionado e confirmação.
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(480,270)
	var caminho: String = "user://mm17_carreira_teste.json"
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	var m = Main.new()
	m.save_path=caminho
	root.add_child(m)
	m.set_process(false)
	await process_frame
	var criacao: Node = null
	for no in m.get_children():
		if no.has_method("selecionar_dificuldade"):
			criacao=no
			break
	check(criacao!=null,"menu real oferece modos e dificuldades")
	if criacao!=null:
		criacao.selecionar_modo("vida_livre")
		criacao.selecionar_dificuldade("desafio")
		criacao.alternar_intro()
		var masculino: Button = criacao.find_child("avatar_masculino", true, false) as Button
		check(masculino != null and not masculino.disabled,"botão masculino ativo na criação real")
		if masculino != null and not masculino.disabled:
			masculino.emit_signal("pressed")
		check(criacao.avatar == "masculino" and criacao.previa.texture == Avatares.previa("masculino"),"seleção e prévia masculinas próprias")
		criacao.confirmar()
		await process_frame
		check(m.sim.carreira==Perfis.criar("vida_livre","desafio",true) and m.sim.gold==150,"confirmacao aplica perfil")
		check(m.world.sim==m.sim and m.hud.sim==m.sim,"mundo e HUD usam nova simulacao")
		check(not m.pausado and m._sessao_pronta,"carreira jogavel sem carta opcional")
		var rec = FarmSim.new()
		check(rec.carregar(caminho)=="" and rec.carreira==m.sim.carreira and rec.gold==150,"save real de nova carreira")
		check(m.sim.avatar == "masculino" and rec.avatar == "masculino","seleção chega ao mundo e ao arquivo de save")
		check(rec.para_dict().versao == Defs.SAVE_VERSION_AVATAR,"save real preserva versão do avatar")
		# Exercita o renderer efetivo, sem simular input Android ou declarar revisão visual.
		for dir in ["baixo","cima","esq","dir"]:
			m.sim.facing = dir
			m.world.atualizar(0.0)
			var tx: Texture2D = m.world.jogador.texture
			var esperado: Texture2D = Animacoes.repouso("fazendeiro_b",dir)
			check(tx != null and tx == esperado and tx != Animacoes.repouso("fazendeira_b",dir),"repouso masculino próprio "+dir)
			if tx != null:
				check(m.world.jogador.offset == Apoio.deslocamento(tx),"apoio físico em repouso "+dir)
			for acao in Avatares.ACOES:
				var duracao: float = m.world.tocar_acao(acao)
				var clip: Dictionary = Animacoes.clip("fazendeiro_b",acao,dir)
				check(not clip.is_empty() and is_equal_approx(duracao, Animacoes.duracao("fazendeiro_b",acao,dir)),"duração do rig masculino "+acao+"/"+dir)
				if not clip.is_empty():
					m.world.atualizar(0.0)
					check(m.world.jogador.texture != null and m.world.jogador.texture == Animacoes.por_indice("fazendeiro_b",acao,dir,0),"quadro inicial masculino "+acao+"/"+dir)
					m.world.atualizar(duracao + 0.01)
					check(not m.world.acao_ativa() and m.world.jogador.texture == esperado,"retorno ao repouso "+acao+"/"+dir)
	m.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(caminho))
	print("CARREIRA_INTEGRACAO checks=%d falhas=%d" % [checks,falhas])
	if falhas==0:
		print("CARREIRA_INTEGRACAO_OK")
	quit(0 if falhas==0 else 1)
