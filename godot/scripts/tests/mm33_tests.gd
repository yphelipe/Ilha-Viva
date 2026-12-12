extends SceneTree
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const C = F.Circuitos
const World = preload("res://scripts/world/world_view.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
var w := World.new()
var erros := 0
var n := 0
var pasta := OS.get_environment("MM33_OUT")

func _init():
	call_deferred("rodar")

func teste(ok: bool, caso: String):
	n += 1
	if not ok:
		push_error(caso)
		erros += 1

func ir(id: String):
	var p: Array = s.lay.mundo.destinos[id]
	s.pos = F._centro(Vector2i(p[0],p[1]))
	s.loc = "fazenda"

func foto(id: String):
	if pasta=="" or DisplayServer.get_name()=="headless":
		return
	w.foco_camera = s.pos
	w.mostrar_local(s.loc)
	w.atualizar(0.1)
	w.terreno.material.set_shader_parameter("reflexo",0.0)
	await process_frame
	await RenderingServer.frame_post_draw
	teste(root.get_texture().get_image().save_png(pasta+"/"+id+".png")==OK,id)

func rodar():
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(960,540)
	root.add_child(w)
	w.iniciar(s)
	s.clima = "sol"
	s.minute = 720
	for rig in World.CICLO:
		var fase:=0.0
		for i in 10:
			fase=World.fase_passo(rig,fase,0.5)
		teste(is_equal_approx(fase,World.fase_passo(rig,0,5)),"passo independente do FPS")
		teste(World.fase_passo(rig,fase,100)==0,"sem salto de quadro em portal")
	w.atualizar(0.01)
	w.marcar_andando(true)
	s.pos.x+=4
	w.atualizar(0.01)
	var antes:=w._passo
	w.atualizar(0.25)
	teste(antes>0 and antes==w._passo,"parado não desliza")
	w.marcar_andando(false)
	var areas := {}
	for id in C.POSTOS:
		ir(id)
		var regiao: String = s.lay.regiao(s.celula()).id
		areas[regiao] = true
		await foto(regiao)
	teste(areas.size()==10,"dez regiões diferentes")
	teste(w.bordas.size()>30,"diversidade vegetal")
	for c in w.bordas:
		teste(not s.lay.bloqueada(c) and s.lay.gatilho(c).is_empty(),"sem portas cobertas")
	w.mostrar_local("casa")
	for sp in w.bordas.values():
		teste(not sp.visible,"sem exterior dentro da casa")
	w.mostrar_local("fazenda")
	for id in C.POSTOS:
		ir("casa")
		s.guia.definir(s,id)
		teste(s.guia.distancias.has(s.celula()),"rota navegável "+id)
	ir("pasto")
	teste(not C.executar(s,"casa"),"sem ação remota")
	teste(not C.executar(s,"cozinha") and not C.executar(s,"acampamento"),"sem atalhos")
	s.inv.pedra=1
	teste(not C.executar(s,"pasto") and s.inv.pedra==1,"falta material")
	s.inv.pedra=2
	s.inv.milho=1
	s.inv.madeira=2
	s.inv.laranja=1
	ir("casa")
	var menu := Menu.new()
	root.add_child(menu)
	menu.abrir(s,ThemeDB.fallback_font,{})
	menu._ir("rotas")
	menu.find_child("circuitos",true,false).pressed.emit()
	await foto("vola")
	menu.find_child("posto_casa",true,false).pressed.emit()
	teste(s.inv.milho==0 and C.total(s,0)==1,"uso da mochila pelo botão")
	menu.find_child("trocar_circuito",true,false).pressed.emit()
	await foto("tovo")
	menu.find_child("posto_lago",true,false).pressed.emit()
	teste(s.guia.caderno=="tovo" and s.guia.destino=="lago","guia com retorno")
	await process_frame
	for id in C.POSTOS:
		ir(id)
		var a: Array=C.POSTOS[id]
		s.minute=a[2]*60
		teste(not C.executar(s,id),"fim exclusivo")
		s.minute=a[1]*60
		if a[5]:
			for clima in ["neve","chuva"]:
				s.clima=clima
				teste(not C.executar(s,id),"ave abrigada")
			s.clima="sol"
		if id!="casa":
			teste(C.executar(s,id),"parada "+id)
		teste(not C.executar(s,id),"sem duplicação")
		salvar(id)
	teste(C.total(s,0)==5 and C.total(s,1)==5,"ambos concluídos")
	teste(s.prog.stats.has("topico_inicio_mistura_vola") and s.prog.stats.has("topico_inicio_abrigos_tovo"),"reações da vila")
	ir("cozinha")
	s.minute=1080
	s.inv.milho=2
	var anterior: int=s.inv.get("semente_milho",0)
	teste(not C.debulhar(s),"cozinha fechada")
	s.minute=480
	var posto := Menu.new()
	root.add_child(posto)
	posto.abrir(s,ThemeDB.fallback_font,{})
	posto._ir("vola")
	await foto("debulha")
	posto.find_child("debulha",true,false).pressed.emit()
	posto.fechar_menu()
	teste(s.inv.milho==1 and s.inv.semente_milho==anterior+3 and not C.debulhar(s),"uma debulha por dia")
	salvar("debulha")
	var proximo := F.new()
	teste(proximo.de_dict(s.para_dict())=="","preparar virada")
	proximo.dormir(false)
	proximo.minute=480
	proximo.loc="fazenda"
	proximo.pos=s.pos
	teste(C.debulhar(proximo) and proximo.inv.milho==0,"debulha no outro dia")
	for carta in ["mistura_vola","abrigos_tovo"]:
		teste(proximo.ler_carta(carta).get("nova",false) and not proximo.ler_carta(carta).get("nova",true),"uma carta de cada irmão")
	s.energy=3
	teste(C.descansar(s)=="","somente nos habitats")
	ir("lago")
	teste(C.descansar(s)!="" and s.energy==18,"energia")
	ir("enseada")
	teste(C.descansar(s)=="" and s.energy==18,"limite comum")
	salvar("descanso")
	var invalido: Dictionary=s.para_dict().duplicate(true)
	invalido.progresso.stats.erase("circuito_lago")
	teste(F.validar(invalido)!="","recusar conclusão sem todas as visitas")
	ir("casa")
	s.alimentadas=0
	s.galinhas=2
	s.inv.racao=12
	var custo := C.racoes(s)
	teste(custo>0 and C.ronda(s,custo) and s.inv.racao==12-custo,"ronda das aves")
	salvar("ronda")
	s.alimentadas=0
	s.pintos.append(1)
	var z: Dictionary=C.Gado.novo(0,1,true)
	z.alim=0
	s.gado.append(z)
	var gasto := C.racoes(s)
	s.inv.racao=gasto-1
	teste(not C.ronda(s,gasto) and C.racoes(s)==gasto and s.inv.racao==gasto-1,"sem débito parcial")
	s.inv.racao=gasto
	teste(not C.ronda(s,custo),"recusar custo obsoleto")
	teste(C.ronda(s,gasto) and s.inv.racao==0 and s.pintos_alimentados==1 and z.alim==s.day,"zebu e pintos")
	teste(not C.ronda(s,0),"sem repetição")
	w.queue_free()
	await process_frame
	print("MM33 checks=",n," falhas=",erros)
	quit(int(erros>0))

func salvar(id: String):
	var copia := F.new()
	var motivo := copia.de_dict(JSON.parse_string(JSON.stringify(s.para_dict(),"",true,true)))
	teste(motivo=="" and copia.prog.stats==s.prog.stats,"recarga "+id+" "+motivo)
