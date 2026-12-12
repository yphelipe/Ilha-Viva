extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const P=preload("res://scripts/sim/perfis_carreira.gd")
const M=preload("res://scripts/sim/pastagem.gd")
const G=preload("res://scripts/sim/gado.gd")
const A=preload("res://scripts/sim/aves.gd")
const C=preload("res://scripts/sim/circuitos.gd")
const UI=preload("res://scripts/ui/menu_jogo.gd")
var n: int=0
var falhas: int=0
func check(ok: bool,msg: String) -> void:
	n+=1
	if not ok:
		falhas+=1
		push_error(msg)
func _init() -> void:
	call_deferred("rodar")
func nova() -> Object:
	var s=F.nova_carreira_configurada(P.criar("vida_livre","classico"))
	s.clima="sol"
	s.clima_forcado="sol"
	s.minute=600
	return s
func liberar(s: Object) -> void:
	for id in C.ROTAS[0]:
		s.prog.stats[C.CHAVE+id]=s.day
func duas_aves(s: Object) -> void:
	s.galinhas=2
	s.alimentadas=0
	s.aves=A.ajustar([],2)
	s._reconstruir_bando()
func rodar() -> void:
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(480,270)
	var s: Object=nova()
	var r: Dictionary=M.ficha(s)
	check(r.total_aves==8 and r.total_zebu==12,"20 touceiras novas")
	check(r.aves==0 and r.zebu==0 and not M.alternar(s),"sem acesso antes de Vola")
	for o in s.lay.objects:
		var id: String=String(o.id)
		if not id.begins_with(M.PREFIXO):
			continue
		var c:=Vector2i(int(o.x),int(o.y))
		var area: Dictionary=s.bando.allowed if id.begins_with("pastagem_aves_") else s.rebanho.cells
		check(area.has(c) and not s.lay.bloqueada(c) and s.lay.gatilho(c).is_empty(),"touceira em circulação real "+id)
	liberar(s)
	r=M.ficha(s)
	check(r.aves==8 and r.zebu==12 and not r.ativa,"libera capim, pastagem optativa")
	check(M.alternar(s) and M.ativa(s),"habilitar")
	duas_aves(s)
	check(s.bando.birds.size()==2,"dois atores físicos")
	if s.bando.birds.size()!=2:
		quit(1)
		return
	var b: Dictionary=s.bando.birds[0]
	b.pos=F._centro(Vector2i(19,11))
	b.estado="parada"
	b.fase="pasto"
	var estoque: Dictionary=s.inv.duplicate(true)
	s.clima="chuva"
	var antes: Dictionary=s.para_dict().duplicate(true)
	check(M.tick(s)=={"aves":0,"zebus":0} and s.para_dict()==antes,"chuva sem consumo")
	s.clima="sol"
	s.minute=1200
	check(M.tick(s).aves==0,"noite sem consumo")
	s.minute=600
	check(M.candidatas(s,s.bando.allowed,Vector2(-100,-100),"pastagem_aves_",18.0).is_empty(),"sem consumo remoto")
	check(M.tick(s).aves==1 and s.alimentadas==1 and A.alimentada(0,2,1,s.day),"ave certa na rotação")
	check(s.inv==estoque and not s.recurso_disponivel("pastagem_aves_0"),"alimenta sem criar ração, capim desaparece")
	var br: Dictionary=s.bando.birds[1]
	br.pos=F._centro(Vector2i(25,8))
	br.estado="parada"
	br.fase="pasto"
	check(M.tick(s).aves==1 and s.alimentadas==2,"segunda galinha come")
	var pleno: Dictionary=s.para_dict().duplicate(true)
	check(M.tick(s).aves==0 and s.para_dict()==pleno,"sem refeição dupla")
	check(F.validar(pleno)=="","save válido com pastagem")
	var salvo: Object=F.new()
	check(salvo.de_dict(JSON.parse_string(JSON.stringify(pleno)))=="" and M.ativa(salvo) and not salvo.recurso_disponivel("pastagem_aves_0"),"recarga preserva capim e opção")
	var ruim: Dictionary=pleno.duplicate(true)
	ruim.progresso.stats[M.CHAVE]=2
	check(F.validar(ruim)!="","recusa opção adulterada")
	ruim=pleno.duplicate(true)
	ruim.progresso.stats.erase(C.CHAVE+"pasto")
	check(F.validar(ruim)!="","recusa pastagem sem circuito")
	s.dormir(false)
	check(s.ovos_prontos>=2,"produção real após a pastagem")
	var dia_atual: int=s.day
	s.day=6
	check(not s.recurso_disponivel("pastagem_aves_0"),"ainda sem rebrota")
	s.day=7
	check(s.recurso_disponivel("pastagem_aves_0"),"rebrota após seis dias")
	s.day=dia_atual
	var z: Object=nova()
	liberar(z)
	M.alternar(z)
	z.alimentadas=z.galinhas
	z.obras["celeiro"]={"estado":"pronta","lote":"sul_a","pedido":1,"pronta":1}
	z.gado=[G.novo(0,z.day,true)]
	z.gado[0].alim=-1
	z._sincroniza_gado()
	var dono: Dictionary={}
	for d in z.rebanho.donos:
		if int(d.slot)==0:
			dono=d
			break
	check(not dono.is_empty() and bool(dono.get("ativo",false)),"zebu físico")
	if dono.is_empty():
		quit(1)
		return
	dono.pos=F._centro(Vector2i(63,22))
	dono.estado="pastar"
	dono.fase="pasto"
	for o in z.lay.objects:
		if String(o.id).begins_with("pastagem_zebu_") and o.id!="pastagem_zebu_0":
			z.recursos_colhidos[o.id]=z.day
	var antes_z: Dictionary=z.para_dict().duplicate(true)
	check(M.tick(z).zebus==0 and z.para_dict()==antes_z,"duas porções ou nenhuma")
	z.recursos_colhidos.erase("pastagem_zebu_7")
	check(M.tick(z).zebus==1 and G.alimentada(z.gado[0],z.day),"zebu recebe refeição inteira")
	check(not z.recurso_disponivel("pastagem_zebu_0") and not z.recurso_disponivel("pastagem_zebu_7"),"duas touceiras consumidas")
	check(M.tick(z).zebus==0,"sem dupla alimentação")
	var ant: Dictionary=z.para_dict().duplicate(true)
	check(M.ficha(z).consumidas==2 and z.para_dict()==ant,"ficha não modifica")
	z.dormir(false)
	check(G.rendimento(z.gado[0])>=1,"leite após pastar")
	var w: Object=nova()
	liberar(w)
	M.alternar(w)
	duas_aves(w)
	w.bando.birds[0].pos=F._centro(Vector2i(19,11))
	w.bando.birds[0].estado="parada"
	w.bando.birds[0].fase="pasto"
	w.bando.birds[0].espera=2.0
	w.bando.birds[0].rota.clear()
	for _i in range(4):
		w.tick_mundo(0.25)
	check(w.alimentadas>=1 and not w.recurso_disponivel("pastagem_aves_0"),"ligação com tick real")
	var menu=UI.new()
	root.add_child(menu)
	menu.abrir(z,ThemeDB.fallback_font,{})
	menu._ir("aves")
	await process_frame
	var abrir: Button=menu.find_child("abrir_pastagem",true,false)
	check(abrir!=null,"menu acessível")
	if abrir!=null:
		abrir.pressed.emit()
		var bt: Button=menu.find_child("alternar_pastagem",true,false)
		check(bt!=null,"controle real")
		if bt!=null:
			bt.pressed.emit()
			check(not M.ativa(z),"desativa pelo botão")
		var saida: String=OS.get_environment("MM33_PASTO_OUT")
		if saida!="" and DisplayServer.get_name()!="headless":
			await process_frame
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png(saida+"/pastagem.png")==OK,"captura do menu")
	menu.queue_free()
	await process_frame
	print("PASTAGEM checks=",n," falhas=",falhas)
	if falhas==0:
		print("PASTAGEM_OK")
	quit(int(falhas>0))
