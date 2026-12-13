extends SceneTree
## Ensaio com carreira avançada e Vola concluída. Compra e entrega reais
## sobre uma reserva de moedas de teste. Não lê nem escreve slots pessoais.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const M = preload("res://scripts/sim/pastagem.gd")
const C = preload("res://scripts/sim/circuitos.gd")
const Main = preload("res://scripts/main.gd")
const SLOT := "user://mm37_aves.json"
const DT := 0.05
var pasta := OS.get_environment("AVES_OUT")
var m := Main.new()
var s: RefCounted
var indice := 0
var falhas := 0

func _init() -> void:
	call_deferred("rodar")

func testar(ok: bool, caso: String) -> void:
	if not ok:
		falhas += 1
		push_error(caso)

func gravar(n: int) -> void:
	for i in n:
		var b: Dictionary = s.bando.birds[0]
		var antes: Vector2 = b.pos
		m._process(DT)
		testar(antes.distance_to(b.pos)<1.01 and s.bando.pe_livre(b.pos),"percurso físico")
		testar(m.world._galinhas[0].no.visible!=b.abrigada,"abrigo e cena")
		if not pasta.is_empty() and DisplayServer.get_name()!="headless":
			await process_frame
			await RenderingServer.frame_post_draw
			testar(root.get_texture().get_image().save_png(pasta.path_join("ave%04d.png"%indice))==OK,"quadro")
		indice += 1

func rodar() -> void:
	if pasta!="":
		DirAccess.make_dir_recursive_absolute(pasta)
	s = F.nova_carreira_configurada(P.criar("vida_livre","classico",true))
	s.gold = 1000
	testar(s.comprar("galinha").ok,"encomenda")
	s.dormir(false)
	for id in C.ROTAS[0]:
		s.prog.stats[C.CHAVE+id] = s.day
	testar(M.alternar(s),"Vola")
	s.pos = F._centro(Vector2i(18,10))
	s.avatar = "masculino"
	s.minute = 630
	testar(s.salvar(SLOT),"save com uma galinha")
	m.save_path = SLOT
	root.add_child(m)
	m.set_process(false)
	await process_frame
	testar(m._escolher_titulo(true),"reabrir")
	s = m.sim
	var estoque: Dictionary = s.inv.duplicate(true)
	s.clima_forcado = "chuva"
	s.clima = "chuva"
	await gravar(20)
	var b: Dictionary = s.bando.birds[0]
	var acesso: Vector2 = s.bando.centro(s.bando.acesso)
	testar(b.abrigada and b.pos==acesso,"choveu")
	s.clima_forcado = "sol"
	s.clima = "sol"
	for i in 180:
		await gravar(1)
		if s.alimentadas==1:
			break
	testar(s.alimentadas==1 and s.recursos_colhidos.size()==1 and s.inv==estoque and not b.abrigada,"refeição")
	print("MM37_PASTO ",indice," ",b.pos," ",s.recursos_colhidos)
	await gravar(25)
	s.clima_forcado = "chuva"
	s.clima = "chuva"
	for i in 260:
		await gravar(1)
		if b.abrigada:
			break
	testar(b.abrigada and b.pos==acesso and s.recursos_colhidos.size()==1,"retorno")
	await gravar(24)
	print("MM37_ABRIGO ",indice," ",b.pos," falhas=",falhas)
	m.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
	quit(int(falhas>0))
