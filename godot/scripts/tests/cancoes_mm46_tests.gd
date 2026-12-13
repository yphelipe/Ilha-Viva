extends SceneTree
const C = preload("res://scripts/sim/cancoes_ilha.gd")
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const Menu = preload("res://scripts/ui/menu_jogo.gd")
const Guia = preload("res://scripts/sim/guia_mundo.gd")
var falhas := 0
var checks := 0
var toques := []
var salvos := 0

func _init() -> void:
	call_deferred("rodar")

func verificar(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		falhas += 1
		push_error(msg)

func apertar(m: CanvasLayer, nome: String) -> void:
	var b := m.find_child(nome,true,false) as Button
	verificar(b!=null and not b.disabled,"botão "+nome)
	if b and not b.disabled:
		b.pressed.emit()

func layout(m: CanvasLayer) -> void:
	var controles := []
	for c in m.corpo.get_children():
		if c is Button or c is Label:
			var r: Rect2 = c.get_rect()
			verificar(Rect2(Vector2.ZERO,m.corpo.size).encloses(r),"painel "+c.text)
			for outro in controles:
				verificar(not r.intersects(outro.get_rect()),"sobreposição "+c.text+" e "+outro.text)
			controles.append(c)

func novo() -> RefCounted:
	return F.nova_carreira_configurada(P.criar("vida_livre","classico",true))

func rodar() -> void:
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(480,270)
	await process_frame
	var s := novo()
	var antigo := F.new()
	verificar(antigo.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))=="" and C.total(antigo)==0,"save anterior")
	verificar(not C.registrar(F.new(),"lago") and not C.registrar(s,"outro"),"sem carreira ou id desconhecido")
	verificar(not C.liberada(s,"canto_pomar") and not C.liberada(s,"pomar"),"sem reprodução remota")
	var m := Menu.new()
	root.add_child(m)
	m.abrir(s,ThemeDB.fallback_font,{"vol_musica":0.0})
	m.ouvir_cancao.connect(func(id: String) -> void: toques.append(id))
	m.salvar_pedido.connect(func() -> void: salvos+=1)
	apertar(m,"aba_diario")
	apertar(m,"abrir_colecoes")
	await process_frame
	verificar(m.corpo.get_node("abrir_cancoes").position.x>m.corpo.get_child(0).get_minimum_size().x,"espaço para Canções")
	apertar(m,"abrir_cancoes")
	await process_frame
	layout(m)
	verificar(m.aba=="cancoes" and C.total(s)==0 and toques.is_empty(),"consulta não grava")
	var inv: Dictionary = s.inv.duplicate(true)
	var ouro: int = s.gold
	var n := 0
	for id: String in C.LOCAIS:
		var obra: Dictionary = C.LOCAIS[id]
		var faixa := "canto_"+id
		s.minute = obra.inicio*60
		s.clima = "sol" if obra.climas.is_empty() else obra.climas[0]
		verificar(not C.registrar(s,id),"longe "+id)
		s.guia.definir(s,id)
		verificar(s.guia.distancias.has(s.celula()) and s.guia.distancias.has(s.lay.spawn),"trajeto conectado "+id)
		# Posicionamento só para isolar horário, clima e UI em cada destino.
		var xy: Array = s.lay.mundo.destinos[id]
		s.pos = F._centro(Vector2i(xy[0],xy[1]))
		s.loc = "casa"
		verificar(not C.registrar(s,id),"interior "+id)
		s.loc = "fazenda"
		s.minute = obra.fim*60
		verificar(not C.registrar(s,id),"fim exclusivo "+id)
		s.minute = obra.inicio*60-1
		verificar(not C.registrar(s,id),"antes da hora "+id)
		s.minute += 1
		if not obra.climas.is_empty():
			var clima: String = s.clima
			s.clima = "neve"
			verificar(not C.registrar(s,id),"clima errado "+id)
			s.clima = clima
		m._abrir_cancoes()
		await process_frame
		verificar(m._local_cancao==id and m.corpo.get_node("cancao_acao").text=="Anotar","pista disponível "+id)
		layout(m)
		apertar(m,"cancao_acao")
		n+=1
		m._anotar_cancao(id)
		verificar(not C.registrar(s,id) and C.total(s)==n and salvos==n,"um único registro "+id)
		verificar(C.liberada(s,faixa) and not C.liberada(s,id) and m.corpo.get_node("cancao_texto").text==obra.nota,"texto mesmo sem som "+id)
		await process_frame
		layout(m)
		apertar(m,"cancao_ouvir")
		verificar(toques.back()==faixa,"ouvir "+id)
		apertar(m,"cancao_ouvir")
		verificar(toques.back()=="","parar "+id)
		apertar(m,"cancao_ouvir")
		apertar(m,"cancoes_voltar")
		verificar(toques.back()=="" and m.aba=="colecoes","restaurar ao voltar "+id)
	verificar(s.gold==ouro and s.inv==inv and salvos==6,"sem alteração econômica")
	var dados: Dictionary = JSON.parse_string(JSON.stringify(s.para_dict()))
	var carregado := F.new()
	var erro: String = carregado.de_dict(dados)
	verificar(erro=="" and C.total(carregado)==6,"reabertura "+erro)
	for id: String in C.LOCAIS:
		verificar(C.liberada(carregado,"canto_"+id),"reouvir "+id)
	for par in [["pomar",0],["pomar",s.day+1],["falso",1],["praca",0.5]]:
		var copia := dados.duplicate(true)
		copia.progresso.stats[C.CHAVE+par[0]]=par[1]
		verificar(not F.new().de_dict(copia).is_empty(),"save adulterado")
	verificar(not C.validar(dados.progresso.stats,s.day,false),"sem carreira")
	apertar(m,"abrir_cancoes")
	apertar(m,"cancao_pomar")
	apertar(m,"cancao_ouvir")
	apertar(m,"fechar")
	verificar(toques.back()=="" and salvos==6,"restaurar ao fechar")
	await process_frame
	var guia := Menu.new()
	root.add_child(guia)
	guia.abrir(antigo,ThemeDB.fallback_font,{})
	guia._ir("cancoes")
	apertar(guia,"cancao_enseada")
	apertar(guia,"cancao_acao")
	verificar(antigo.guia.destino=="enseada" and antigo.guia.caderno=="cancoes" and C.total(antigo)==0,"guiar sem gravar")
	await process_frame
	print("CANCOES_MM46 checks=",checks," falhas=",falhas)
	if not falhas:
		print("CANCOES_MM46_OK")
	quit(int(falhas>0))
