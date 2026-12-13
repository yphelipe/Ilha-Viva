extends SceneTree
## Dois avatares, doze anotações e recargas. Horário e clima controlados.
## Todo deslocamento usa o guia e a física do jogo.
const F = preload("res://scripts/sim/farm_sim.gd")
const C = preload("res://scripts/sim/cancoes_ilha.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const T = preload("res://scripts/sim/trajeto_toque.gd")
const G = preload("res://scripts/sim/guia_mundo.gd")
const M = preload("res://scripts/main.gd")
const R = preload("res://scripts/ui/menu_jogo.gd")
var passos := 0
const D := 0.05
func _init() -> void:
	call_deferred("rodar")
func ir(s:Object,id:String) -> bool:
	s.guia.definir(s,id)
	s.tool_idx = F.Defs.TOOLS.find("mao")
	s.guia.caderno = "cancoes"
	var traj:=T.new()
	for i in 3000:
		if C.perto(s,id):
			return true
		if traj.pontos.is_empty():
			var instrucao: String = s.guia.indicar(s)
			if instrucao.count(" · ")>=2:
				var vetor:Vector2i=G.RUMOS.find_key(instrucao.get_slice(" · ",1))
				traj.planejar(s,s.celula()+vetor)
		var antes: Vector2 = s.pos
		traj.avancar(s,Vector2.ZERO,D)
		s.avancar_minutos(D*s.minutos_por_segundo())
		s.tick_mundo(D)
		passos+=1
		if s.pos.distance_to(antes)>70*D+0.001 or s.loc!="fazenda" or not s._pe_livre(s.pos):
			push_error("Movimento anormal "+id+" "+str(s.pos))
			return false
	return false

func rodar() -> void:
	for avatar in ["feminino","masculino"]:
		var sim = F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
		sim.avatar=avatar
		var m:=M.new()
		m.save_path="user://campo46_"+avatar+".json"
		assert(sim.salvar(m.save_path))
		root.add_child(m)
		m.set_process(false)
		await process_frame
		assert(m._escolher_titulo(true))
		var s=m.sim
		print("SAIDA ",avatar," ",s.loc," ",s.celula())
		assert(s.loc=="fazenda")
		var n:=0
		for id in ["pomar","praca","nascente","lago","enseada","clareira"]:
			var ficha: Dictionary = C.LOCAIS[id]
			s.minute=maxf(s.minute,ficha.inicio*60)
			s.clima="nublado" if id=="nascente" else "sol"
			s.clima_forcado=s.clima
			assert(ir(s,id))
			n+=1
			print("CHEGADA ",avatar," ",id," ",s.celula()," minuto=",s.minute," ",C.estado(s,id))
			assert(C.estado(s,id)=="Anotar")
			m._process(D)
			m._abrir_menu()
			var menu:R=null
			for filho in m.get_children():
				if filho is R and not filho.is_queued_for_deletion():
					menu=filho
			assert(menu!=null and menu.aba=="cancoes" and menu._local_cancao==id)
			menu.corpo.get_node("cancao_acao").pressed.emit()
			assert(C.total(s)==n)
			menu.corpo.get_node("cancao_ouvir").pressed.emit()
			for x in 20:
				m._process(D)
			assert(m.audio.musica_alvo=="canto_"+id)
			menu.fechar_menu()
			await process_frame
			assert(not m.pausado and m.audio.cancioneiro=="")
			for x in 12:
				m._process(D)
			assert(not m.audio.musica_alvo.begins_with("canto_"))
			var relido := F.new()
			assert(relido.carregar(m.save_path)=="" and C.total(relido)==n)
		for player in m.audio.get_children():
			if player is AudioStreamPlayer:
				player.stop()
		await create_timer(0.32).timeout
		m.queue_free()
		await process_frame
		print("CADERNO_COMPLETO ",avatar," ",C.total(s))
	await create_timer(0.48).timeout
	print("VIAGEM_OK quadros=",passos)
	quit()
