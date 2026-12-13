extends SceneTree
## Partida em arquivo descartável com HUD e câmera normais.
## MM37_OUT recebe os PNG. Sem a variável, roda a mesma prova sem gravar.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const Main = preload("res://scripts/main.gd")
const SLOT := "user://mm37_percurso.json"
const DT := 0.05
var pasta := OS.get_environment("MM37_OUT")
var m := Main.new()
var s: RefCounted
var indice := 0
var filmar := false
var falhas := 0

func _init() -> void:
	call_deferred("rodar")

func conferir(ok: bool, caso: String) -> void:
	if not ok:
		push_error(caso)
		falhas += 1

func foto(nome: String) -> void:
	if pasta.is_empty() or DisplayServer.get_name()=="headless":
		return
	await process_frame
	await RenderingServer.frame_post_draw
	conferir(m.hud.visible and m.world.foco_camera == null and not m.pausado, "HUD de partida")
	conferir(root.get_texture().get_image().save_png(pasta.path_join(nome+".png"))==OK,nome)

func passo(n: int) -> void:
	for i in n:
		m._process(DT)
		if filmar:
			await foto("quadro%04d"%indice)
			indice += 1

func toque(p: Vector2) -> void:
	for apertado in [true,false]:
		var e := InputEventScreenTouch.new()
		e.index = 3
		e.position = p
		e.pressed = apertado
		m.touch._input(e)

func ponto(c: Vector2i) -> Vector2:
	m.world.camera.force_update_scroll()
	return m.world.get_global_transform_with_canvas() * (Vector2(c*16)+Vector2(8,8))

func andar(x: int,y: int) -> void:
	var alvo := F._centro(Vector2i(x,y))
	for i in 130:
		var d: Vector2 = alvo-s.pos
		if d.length()<0.05:
			break
		m.touch.vetor = (d/(70*DT)).limit_length()
		m.touch.ctl.queue_redraw()
		var antes: Vector2 = s.pos
		await passo(1)
		conferir(antes.distance_to(s.pos)<3.51 and s._pe_livre(s.pos),"passo físico")
		if antes==s.pos:
			break
	m.touch.vetor = Vector2.ZERO
	m.touch.ctl.queue_redraw()
	conferir(alvo.distance_to(s.pos)<0.05,"trajeto até %s parou %s"%[alvo,s.pos])

func agir(c: Vector2i, slot: int, tipo: String) -> void:
	if s.tool_idx != slot:
		toque(m.hud._rect_slot(slot,m.hud.raiz.size).get_center())
	var antes: int = s.energy
	var custo: int = s.custo_energia(tipo)
	var contagem: int = s.log.count(tipo)
	toque(ponto(c))
	if tipo != "plantar":
		conferir(s.energy==antes and m.world.acao_ativa(),"antes do contato "+tipo)
		toque(ponto(c))
	await passo(16)
	conferir(s.alvo()==c and s.energy==antes-custo and s.log.count(tipo)==contagem+1,"ação única %s em %s, pé %s"%[tipo,c,s.pos])

func rodar() -> void:
	if not pasta.is_empty():
		DirAccess.make_dir_recursive_absolute(pasta)
	s = F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
	s.avatar = "feminino"
	conferir(s.soil.is_empty() and s.salvar(SLOT),"carreira nova sem lavoura")
	m.save_path = SLOT
	root.add_child(m)
	m.set_process(false)
	await process_frame
	conferir(m._escolher_titulo(true),"carregar")
	s = m.sim
	s.clima_forcado = "sol"
	s.clima = "sol"
	await passo(3)
	await process_frame
	await foto("inicio")
	filmar = true
	await passo(12)
	await andar(7,11)
	var primeira := Vector2i(7,12)
	await agir(primeira,0,"lavrar")
	await agir(primeira,2,"plantar")
	await agir(primeira,1,"regar")
	await passo(10)
	filmar = false
	await foto("primeiro_nabo")
	# Onze sementes restantes, três larguras, corredores intermediários.
	for linha in [[12,5],[14,4],[16,3]]:
		await andar(s.celula().x,linha[0]-1)
		for x in range(7,7+linha[1]):
			var c := Vector2i(x,linha[0])
			if c==primeira:
				continue
			await andar(x,c.y-1)
			await agir(c,0,"lavrar")
			await agir(c,2,"plantar")
			await agir(c,1,"regar")
	conferir(s.soil.size()==12 and s.inv.semente_nabo==0,"doze sementes iniciais")
	for noite in 4:
		s.dormir(false)
		if noite<3:
			for c: Vector2i in s.soil:
				if not s.soil[c].molhado:
					await andar(c.x,s.celula().y)
					await andar(c.x,c.y-1)
					await agir(c,1,"regar")
	m.world.redesenhar()
	await passo(4)
	conferir(s.salvar(SLOT),"salvar safra")
	var l := F.new()
	conferir(l.carregar(SLOT)=="" and l.para_dict().solo==s.para_dict().solo,"recarga da mesma roça")
	await andar(6,15)
	await andar(6,11)
	await passo(5)
	if not pasta.is_empty():
		await create_timer(1.6).timeout
	await foto("safra")
	filmar = true
	await passo(18)
	await andar(7,11)
	await agir(primeira,3,"colher")
	await andar(11,11)
	await andar(11,13)
	await andar(9,13)
	await agir(Vector2i(9,12),3,"colher")
	await andar(7,13)
	await agir(Vector2i(7,14),3,"colher")
	await andar(6,13)
	await andar(6,15)
	await andar(9,15)
	await agir(Vector2i(9,16),3,"colher")
	await passo(22)
	filmar = false
	await foto("colheita")
	conferir(s.inv.nabo==4 and s.soil.size()==12,"quatro colheitas reais")
	print("MM37_PARTIDA dia=",s.day," nabos=",s.inv.nabo," quadros=",indice," falhas=",falhas)
	m.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
	quit(int(falhas>0))
