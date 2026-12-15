extends Control
## Cartografia da partida. A prévia usa um guia próprio. Só "Guiar" muda o HUD.
const Estilo = preload("res://scripts/ui/estilo.gd")
const Art = preload("res://scripts/art.gd")
const World = preload("res://scripts/world/world_view.gd")
const Guia = preload("res://scripts/sim/guia_mundo.gd")
const Origens = preload("res://scripts/sim/origens.gd")
const FACHADAS := {"casa":"casa","mercearia":"mercearia","oficina":"oficina","casa_teo":"teo"}
const ANEXOS := {"galinheiro":"Galinheiro","celeiro":"Celeiro","estufa":"Estufa","cabana":"Beneficiamento","ruina":"Ruína"}
const JANELA := Vector2(384,168)
const SEDES := ["casa","mercearia","oficina","casa_teo","galinheiro","estufa","cabana","celeiro","ruina"]
const NOMES := {"casa":"Casa","mercearia":"Loja","oficina":"Oficina","rancho":"Rancho","lago":"Lago","enseada":"Enseada","clareira":"Mata","pasto":"Sul","fonte":"Fonte","acampamento":"Acampamento",
	"travessia":"Travessia","viveiro":"Viveiro","entregas":"Entregas",
	"baixio":"Baixio","banca_mares":"Banca","mesa_mares":"Mesa","casa_redes":"Redes","secador":"Secador","ponte_fibras":"Ponte","estufim":"Mudas","entreposto":"Posto","orquideas":"Baunilha","cura":"Casa de Cura","terreiro_cura":"Terreiro","cume":"Mirante","colmeias":"Colmeias","apiario":"Apiário","mangue":"Mangue","salina":"Salicórnia","moinho":"Moinho","padaria":"Padaria","secagem":"Galpão","trancado":"Trança","juncal":"Juncal","tinturaria":"Tinturaria","cabo":"Cabo"}
const OURO := Color("ffce63")
const AZUL := Color("91f7ff")
const TINTA := Color("2c2327")
var s: Object
var menu: CanvasLayer
var base: Texture2D
var grade: Vector2
var geral := 3.0
var escala := 3.0
var origem := Vector2.ZERO
var jogador: Vector2i
var alvos := {}
var marcos := []
var fachadas := []
var etiquetas := {}
var pista := Vector2i(-1,-1)
var nome_pista := ""
var pistas_capitulo:Array = []
var previa := Guia.new()
var caminho := PackedVector2Array()
var alvo := Vector2i(-1,-1)
var selecionar: Button
var voltar: Button
var aproximar: Button
var afastar: Button
var legenda: Label
var partida := Vector2.ZERO
var inicio := Vector2.ZERO
var dedo := -2
var arraste := false
var nomes := true

func montar(m: CanvasLayer, solo: Texture2D) -> void:
	name="MapaIlha"
	menu=m
	s=m.sim
	size=JANELA
	clip_contents=true
	mouse_filter=Control.MOUSE_FILTER_STOP
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	grade=Vector2(s.lay.w,s.lay.h)
	geral=minf(JANELA.x/grade.x,JANELA.y/grade.y)
	escala=geral
	_limitar()
	jogador=s.celula() if s.loc=="fazenda" else s.lay.portal_sala(s.loc).get("retorno",s.lay.spawn)
	base=solo
	if base==null:
		var w:=World.new()
		w.sim=s
		base=w._compoe_grama(s.lay)
		w.free()
		m.mapa_base=base
	for id in Guia.NOMES:
		if s.lay.mundo.destinos.has(id) or Guia.PARADAS.has(id):
			var a: Array=Guia.PARADAS[id] if Guia.PARADAS.has(id) else s.lay.mundo.destinos[id]
			alvos[id]=Vector2i(a[0],a[1])
	# Tocar no terreno reservado ou no galpão leva à faixa livre na frente.
	if alvos.has("casa_redes"):
		var pe:Vector2i=alvos.casa_redes
		fachadas.append({"rect":Rect2(Vector2(pe)-Vector2(3,3),Vector2(6,3)),"id":"casa_redes","c":pe,"nome":Guia.NOMES.casa_redes})
	# Amostras do terreno assado, matas e edifícios efetivamente presentes.
	var etapa: int = Origens.trilha(s).get("atual", -1)
	if etapa in [0,4]:
		var leitura:=Origens.ponto_de_leitura(s)
		if not leitura.is_empty():
			pista=leitura.celula
			nome_pista=leitura.nome
	for o in s.lay.objects:
		if not s.lay.ativo(o.id) or not World.SPRITES.has(o.tipo):
			continue
		var sede: bool=o.tipo in SEDES
		if not sede and o.tipo not in World.Paisagem.COPAS:
			continue
		var spec: Dictionary=World.SPRITES[o.tipo]
		var tex:=Art.tex(spec.arte)
		if tex==null:
			continue
		var tam:=tex.get_size()/16.0
		var pos:=Vector2(o.x,o.y+1)-Vector2(-float(spec.get("ox",0))/16.0 if sede else (tam.x-1)*0.5,tam.y)
		if sede and not o.get("gatilhos",[]).is_empty():
			var porta: Dictionary = o.gatilhos[0]
			var acesso := Vector2i(o.x+porta.dx, o.y+porta.dy+1)
			var id: String = FACHADAS.get(o.tipo,"")
			if alvos.has(id):
				acesso = alvos[id]
			if not s.lay.bloqueada(acesso):
				fachadas.append({"rect":Rect2(pos,tam),"id":id,"c":acesso,"nome":ANEXOS.get(o.tipo,"")})
		marcos.append([tex,pos,tam,sede])
	marcos.sort_custom(func(a,b):return a[1].y+a[2].y < b[1].y+b[2].y)
	# Seis controles completos na faixa lateral de 168 px quando há pista.
	var buscar_teo:bool=not s.pesca_liberada() and s.prog.stats.has(s.Primeiros.PISTA)
	aproximar=_botao("mais","+",Vector2(388,0),Vector2(28,28),zoom.bind(2.0))
	afastar=_botao("menos","−",Vector2(388,28 if buscar_teo else 32),Vector2(28,28),zoom.bind(0.5))
	_botao("aqui","Eu",Vector2(388,56 if buscar_teo else 68),Vector2(28,28),centrar)
	_botao("texto","Aa",Vector2(388,84 if buscar_teo else 100),Vector2(28,28),alternar_nomes)
	if buscar_teo:
		_botao("teo","Teo",Vector2(388,112),Vector2(28,28),func():
			escolher(s.Primeiros.local_teo(s),"",false,"Teo","Fale com Teo" if s.vizinhos.presente("teo") else "Entre na casa de Teo")
			menu.status.text=s.Primeiros.onde(s))
	_botao("lista","Lista",Vector2(388,140),Vector2(28,28),menu._ir.bind("rotas"))
	pistas_capitulo = Origens.pontos_iniciais(s) if Origens.antes_da_casa(s) else Origens.continuacao(s).get("alvos",[])
	if not pistas_capitulo.is_empty():
		pista=pistas_capitulo[0].celula
		nome_pista=pistas_capitulo[0].nome
		for i in pistas_capitulo.size():
			var duplo:=pistas_capitulo.size()>1
			var inicio:=162 if duplo else 212
			var texto:="Pista "+str(i+1) if duplo else "Pista"
			if Origens.antes_da_casa(s):
				texto=String(pistas_capitulo[i].nome).get_slice(" ",0)
			_botao("pista" if i==0 else "pista2",texto,Vector2(inicio+55*i,174),Vector2(51,24),ver_pista.bind(i))
	elif pista.x >= 0:
		_botao("pista","Pista",Vector2(212,174),Vector2(54,24),ver_pista)
	legenda=Estilo.rotulo(menu.corpo,menu.fonte,Vector2(0,181),"",OURO)
	selecionar=_botao("guiar","Guiar",Vector2(272,174),Vector2(68,24),guiar)
	voltar=_botao("limpar","Parar",Vector2(344,174),Vector2(72,24),parar)
	_atualizar()
	if s.guia.destino!="":
		if s.guia.destino==Guia.MARCA:
			escolher(s.guia.marca,"",false,s.guia.nome_marca,s.guia.ao_chegar)
		elif alvos.has(s.guia.destino):
			escolher(alvos[s.guia.destino],s.guia.destino,s.guia.caderno=="horta")
	queue_redraw()

func _botao(id:String,t:String,p:Vector2,tam:Vector2,funcao:Callable) -> Button:
	var b:=Estilo.botao(menu.corpo,menu.fonte,p,tam,t,funcao,false,id=="lista")
	b.name="mapa_"+id
	for est in ["normal","hover","pressed","disabled","focus"]:
		var fundo:=b.get_theme_stylebox(est)
		fundo.content_margin_right=1
		fundo.content_margin_left=1
	return b

func tela(c:Vector2i) -> Vector2:
	return ((Vector2(c)+Vector2(0.5,0.5))*escala-origem).round()

func _limitar() -> void:
	# A ilha inteira mantém as proporções mesmo com mais linhas na costa.
	var sobra:=grade*escala-size
	origem=origem.clamp(Vector2.ZERO,sobra.max(Vector2.ZERO))
	if sobra.x<0:
		origem.x=sobra.x*0.5
	if sobra.y<0:
		origem.y=sobra.y*0.5
	origem=origem.round()
	queue_redraw()

func zoom(fator:float) -> void:
	var centro:=(origem+size*0.5)/escala
	var foco:=alvo if alvo.x>=0 else jogador
	# Conservar o destino visível mesmo quando a primeira ampliação
	# encostou na borda sul. Se houve arraste para longe, honrar a vista.
	if fator>1.0 and (escala==geral or Rect2(Vector2.ZERO,size).has_point(tela(foco))):
		centro=Vector2(foco)+Vector2(0.5,0.5)
	# Três níveis de toque previsíveis na ida e na volta.
	if fator>1:
		escala=6.0 if escala==geral else 12.0
	elif fator<1:
		escala=6.0 if escala>6.0 else geral
	origem=centro*escala-size*0.5
	_limitar()
	_atualizar()

func centrar() -> void:
	escala=maxf(6,escala)
	origem=(Vector2(jogador)+Vector2(0.5,0.5))*escala-size*0.5
	_limitar()
	_atualizar()

func alternar_nomes() -> void:
	nomes=not nomes
	queue_redraw()

func _draw() -> void:
	if base==null:
		return
	draw_texture_rect(base,Rect2(-origem,grade*escala),false,Color(0.90,0.91,0.82))
	for marco in marcos:
		var rect:=Rect2((marco[1]*escala-origem).round(),(marco[2]*escala).round())
		if rect.intersects(Rect2(Vector2.ZERO,size)):
			draw_texture_rect(marco[0],rect,false,Color.WHITE if marco[3] else Color(0.86,0.93,0.8,0.78))
	if caminho.size()>1:
		var rota:=PackedVector2Array()
		for c in caminho:
			rota.append(tela(Vector2i(c)))
		draw_polyline(rota,TINTA,3.0)
		draw_polyline(rota,OURO,1.2)
	for id in alvos:
		var p:=tela(alvos[id])
		draw_circle(p,2.6,TINTA)
		draw_circle(p,1.6,OURO)
	etiquetas.clear()
	if nomes:
		var janela := Rect2(Vector2.ZERO,size)
		var ocupados: Array[Rect2]=[]
		# A pista pode ficar ao lado do destino, como na medição da Foz.
		# Reservar os símbolos antes de posicionar qualquer nome.
		for c in alvos.values():
			ocupados.append(Rect2(tela(c)-Vector2(3,3),Vector2(6,6)))
		ocupados.append(Rect2(tela(jogador)-Vector2(5,5),Vector2(10,10)))
		var ordem := alvos.keys()
		# O secador fica entre os dois pontos da feira na última faixa livre.
		if escala<6 and ordem.has("secador"):
			ordem.erase("secador")
			ordem.push_front("secador")
		if alvo.x>=0:
			ocupados.append(Rect2(tela(alvo)-Vector2(6,6),Vector2(12,12)))
			var foco: Variant = alvos.find_key(alvo)
			if foco != null:
				ordem.erase(foco)
				ordem.push_front(foco)
		for id in ordem:
			if escala<6 and not NOMES.has(id):
				continue
			var p:=tela(alvos[id])
			if not janela.has_point(p):
				continue
			var txt:String=NOMES.get(id,Guia.NOMES[id]) if escala<6 else Guia.NOMES[id]
			var largura:float=menu.fonte.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,8).x
			var tam:=Vector2(ceilf(largura)+4,13)
			var x:=clampf(p.x-tam.x/2,0,size.x-tam.x)
			var y:=clampf(p.y-tam.y/2,0,size.y-tam.y)
			# Um segundo afastamento curto preserva nomes em grupos densos.
			var opcoes: Array[Vector2] = [Vector2(x,p.y+4), Vector2(x,p.y+8),
					Vector2(x,p.y-4-tam.y), Vector2(x,p.y-8-tam.y),
					Vector2(p.x+6,y), Vector2(p.x-6-tam.x,y),
					Vector2(p.x+5,p.y+4), Vector2(p.x-5-tam.x,p.y+4),
					Vector2(p.x+5,p.y-4-tam.y), Vector2(p.x-5-tam.x,p.y-4-tam.y),
					Vector2(x,p.y+13), Vector2(x,p.y-13-tam.y),
					Vector2(p.x-8-tam.x,p.y-9-tam.y),Vector2(p.x+8,p.y-9-tam.y),
					Vector2(x,p.y-20-tam.y),Vector2(p.x-4-tam.x,p.y-2),Vector2(p.x+4,p.y-2),Vector2(x,p.y-28-tam.y),
					Vector2(p.x+8,p.y-18-tam.y), Vector2(p.x-8-tam.x,p.y-18-tam.y),
					Vector2(p.x+12,p.y-26-tam.y), Vector2(p.x-12-tam.x,p.y-26-tam.y)]
			# No panorama, a crista concentra quatro marcos em 33 px.
			# Empilhar as faixas sem invadir os círculos de toque.
			if escala<6:
				match id:
					"entreposto": opcoes.push_front(Vector2(p.x-37,p.y-13))
					"colmeias": opcoes.push_front(Vector2(p.x-30,0))
					"cume": opcoes.push_front(Vector2(p.x-23,13))
			# Entre o Juncal e a ponte sobra uma faixa menor que os saltos fixos.
			# Procura só quando as posições usuais se esgotam e mantém os hitboxes.
			for indice in range(opcoes.size()+1):
				if indice==opcoes.size():
					if escala>=6: break
					var extra:=_faixa_livre(p,tam,janela,ocupados)
					if extra.x<0: break
					opcoes.append(extra)
				var pos:Vector2=opcoes[indice]
				var area:=Rect2(pos.round(),tam)
				if not janela.encloses(area) or ocupados.any(func(a:Rect2):return a.intersects(area)):
					continue
				ocupados.append(area)
				etiquetas[id]=area
				var q:=area.position+Vector2(2,9)
				draw_string_outline(menu.fonte,q,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,8,3,TINTA)
				draw_string(menu.fonte,q,txt,HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color("fff3cc"))
				break
	if alvo.x>=0:
		draw_circle(tela(alvo),5.0,TINTA)
		draw_circle(tela(alvo),4.0,OURO if not caminho.is_empty() else Color.SALMON)
		draw_circle(tela(alvo),1.8,TINTA)
	draw_circle(tela(jogador),4.5,TINTA)
	draw_circle(tela(jogador),3.2,AZUL)
	draw_circle(tela(jogador),1.6,Color("134b64"))

func ver_pista(indice:int=0) -> void:
	var chegada:="Chegou · Mão para cima"
	if not pistas_capitulo.is_empty():
		if indice<0 or indice>=pistas_capitulo.size():
			return
		var opcao:Dictionary=pistas_capitulo[indice]
		pista=opcao.celula
		nome_pista=opcao.nome
		chegada=opcao.chegada
	if pista.x < 0:
		return
	escolher(pista,"",false,nome_pista,chegada)
	escala = maxf(6,escala)
	origem = (Vector2(pista)+Vector2(0.5,0.5))*escala-size*0.5
	_limitar()
	_atualizar()

func apontar(p:Vector2) -> void:
	var perto: String=""
	var dist:=7.0
	for id in alvos:
		var d:=p.distance_to(tela(alvos[id]))
		if d<dist:
			dist=d
			perto=id
	# O centro do ponto tem prioridade. No restante da fachada, guiar
	# até a soleira pública em vez de tentar caminhar para dentro da parede.
	if dist <= 3.0:
		escolher(alvos[perto],perto)
		return
	var mundo := (p+origem)/escala
	for f in fachadas:
		if f.rect.has_point(mundo):
			escolher(f.c,f.id,false,f.nome)
			return
	if nomes:
		for id in etiquetas:
			if etiquetas[id].has_point(p):
				escolher(alvos[id],id)
				return
	if perto!="":
		escolher(alvos[perto],perto)
	elif Rect2(Vector2.ZERO,grade).has_point(mundo):
		escolher(Vector2i(mundo.floor()))

func escolher(c:Vector2i,id:String="",horta:bool=false,titulo:String="Marcação",chegada:String="") -> void:
	alvo=c
	caminho.clear()
	if id=="":
		previa.marcar(s,c,titulo,chegada)
	else:
		previa.definir(s,id,horta)
		if previa.caderno=="horta":
			alvo=s.Hortas.LOCAIS[id][0]
	var a:=jogador
	if previa.distancias.has(a):
		caminho.append(a)
		while a!=alvo:
			var prox:=a
			for d in Guia.RUMOS:
				if previa.distancias.get(a+d,-1)==previa.distancias[a]-1:
					prox=a+d
					break
			if a==prox:
				caminho.clear()
				break
			caminho.append(prox)
			a=prox
	_atualizar()
	queue_redraw()

func _atualizar() -> void:
	var local:String=s.lay.regiao(jogador).get("nome","Ilha") if s.loc=="fazenda" else s.loc.capitalize()
	selecionar.disabled=caminho.is_empty()
	voltar.disabled=s.guia.destino=="" and alvo.x<0
	afastar.disabled=escala==geral
	aproximar.disabled=escala>=12
	legenda.text="Você está em "+local+" · Toque no mapa"
	menu.status.text="Azul = você   ·   Dourado = destinos   ·   Amplie e arraste para explorar"
	if alvo.x>=0:
		var nome:String=previa.nome()
		if caminho.is_empty():
			legenda.text="Sem passagem até esse ponto"
			menu.status.text="Escolha um trecho livre ou a entrada do edifício."
		else:
			legenda.text="%s · %d casas" % [nome,caminho.size()-1]
			menu.status.text="A rota começa na saída." if s.loc!="fazenda" else "Toque em Guiar para seguir as indicações durante o jogo."
			if previa.destino=="tinturaria":
				menu.status.text="6 às 22h · "+s.Tinturaria.pista(s)
			elif previa.destino in ["ponte_fibras","secagem","trancado","juncal"]:
				menu.status.text="Faixa de Kanto · "+s.Fibras.pista(s)
			elif previa.destino=="cabo":
				menu.status.text=s.Florada.pista(s)
			elif previa.destino=="secador":
				menu.status.text=preload("res://scripts/ui/guia_secador.gd").pista(s)
			elif previa.destino=="casa_redes":
				menu.status.text=preload("res://scripts/ui/guia_redes.gd").pista(s)
			elif previa.destino in Guia.MARES:
				menu.status.text=preload("res://scripts/ui/guia_mares.gd").pista(s,previa.destino)
			elif previa.destino in Guia.COSTA:
				menu.status.text="Ao chegar, fique ao sul e use a mão para cima."
			elif previa.ao_chegar != "":
				menu.status.text="Ao chegar, vire para cima e examine com a mão livre." if previa.ao_chegar=="Chegou · Mão para cima" else "Ao chegar   ·   "+previa.ao_chegar
	if pistas_capitulo.size()>1:
		if alvo.x<0:
			legenda.text="Escolha uma pista"
		legenda.clip_text=true
		legenda.size=Vector2(159,15)

func guiar() -> void:
	if caminho.is_empty():
		return
	if previa.destino==Guia.MARCA and previa.nome_marca=="Teo":
		s.Primeiros.guiar(s)
	elif previa.destino==Guia.MARCA:
		s.guia.marcar(s,alvo,previa.nome_marca,previa.ao_chegar)
	else:
		s.guia.definir(s,previa.destino,previa.caderno=="horta")
	menu.fechar_menu()

func parar() -> void:
	s.guia.definir(s,"")
	alvo=Vector2i(-1,-1)
	caminho.clear()
	_atualizar()
	queue_redraw()

func _gui_input(event:InputEvent) -> void:
	var toque:=event is InputEventScreenTouch or event is InputEventScreenDrag
	var indice:int=event.index if toque else -1
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event is InputEventMouseButton and event.button_index!=MOUSE_BUTTON_LEFT:
			if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
				zoom(2.0 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 0.5)
				accept_event()
			return
		if event.pressed and dedo==-2:
			dedo=indice
			partida=event.position
			inicio=origem
			arraste=false
		elif not event.pressed and dedo==indice:
			if not arraste and not event.canceled and partida.distance_to(event.position)<=3.0 and Rect2(Vector2.ZERO,size).has_point(event.position):
				apontar(event.position)
			dedo=-2
		accept_event()
	elif (event is InputEventScreenDrag or event is InputEventMouseMotion) and dedo==indice:
		if partida.distance_to(event.position)>3 or arraste:
			arraste=true
			origem=inicio+partida-event.position
			_limitar()
		accept_event()


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		dedo = -2
		arraste = false

func _faixa_livre(p:Vector2,tam:Vector2,janela:Rect2,ocupados:Array[Rect2])->Vector2:
	var melhor:=Vector2(-1,-1)
	var distancia:=44.0
	for dy in range(-42,43,3):
		for dx in range(-42,43,3):
			var area:=Rect2((p+Vector2(dx,dy)-tam/2).round(),tam)
			var d:=area.get_center().distance_to(p)
			if d>=distancia or not janela.encloses(area): continue
			if ocupados.any(func(a:Rect2):return a.intersects(area)): continue
			melhor=area.position
			distancia=d
	return melhor
