extends Control
## Cartografia da partida. A prévia usa um guia próprio. Só "Guiar" muda o HUD.
const Estilo = preload("res://scripts/ui/estilo.gd")
const Art = preload("res://scripts/art.gd")
const World = preload("res://scripts/world/world_view.gd")
const Guia = preload("res://scripts/sim/guia_mundo.gd")
const Origens = preload("res://scripts/sim/origens.gd")
const FACHADAS := {"casa":"casa","mercearia":"mercearia","oficina":"oficina","casa_teo":"teo",
	"padaria":"padaria","moinho":"moinho","trancado":"trancado","secagem":"secagem",
	"estufim":"estufim","entreposto":"entreposto","tinturaria":"tinturaria","cura":"cura","apiario":"apiario"}
const ANEXOS := {"galinheiro":"Galinheiro","celeiro":"Celeiro","estufa":"Estufa","cabana":"Beneficiamento","ruina":"Ruína","farol_1712":"Farol"}
const JANELA := Vector2(384,168)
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
var localizacao: Label
var moldura: NinePatchRect
var trilhas: Button
var partida := Vector2.ZERO
var inicio := Vector2.ZERO
var dedo := -2
var arraste := false
var nomes := true
var _montado := false

## A carta de trilhas e o mapa usam o mesmo terreno e os marcos da partida.
static func posicao_mundo(o:Dictionary,spec:Dictionary,tam:Vector2) -> Vector2:
	var base := Vector2(o.x+float(spec.get("ox",0))/16.0,o.y+1-tam.y)
	if spec.get("ancora","pe")=="pe":
		base.x = o.x-(tam.x-1)*0.5
	if o.tipo=="mercearia":
		base.y += 5.0/16.0
	return base

func preparar(m: CanvasLayer, solo: Texture2D, janela: Vector2) -> void:
	menu=m
	s=m.sim
	size=janela
	clip_contents=true
	mouse_filter=Control.MOUSE_FILTER_STOP
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	grade=Vector2(s.lay.w,s.lay.h)
	geral=minf(size.x/grade.x,size.y/grade.y)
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
	for original in s.lay.objects:
		var o := World.Habitats.visual(original)
		if not s.lay.ativo(o.id) or not World.SPRITES.has(o.tipo):
			continue
		var sede: bool=FACHADAS.has(o.tipo) or ANEXOS.has(o.tipo)
		if not sede and o.tipo not in World.Paisagem.COPAS and o.tipo not in ["poco","baoba_duplo_1712"]:
			continue
		var spec: Dictionary=World.SPRITES[o.tipo]
		var tex:=World.textura_objeto(o,spec)
		if tex==null:
			continue
		var tam:=tex.get_size()/16.0
		var pos:=posicao_mundo(o,spec,tam)
		if sede and not o.get("gatilhos",[]).is_empty():
			var porta: Dictionary = o.gatilhos[0]
			var acesso := Vector2i(o.x+porta.dx, o.y+porta.dy+1)
			var id: String = FACHADAS.get(o.tipo,"")
			if alvos.has(id):
				acesso = alvos[id]
			if not s.lay.bloqueada(acesso):
				fachadas.append({"rect":Rect2(pos,tam),"id":id,"c":acesso,"nome":ANEXOS.get(o.tipo,"")})
		marcos.append([tex,pos,tam,sede])
	# Marcos montados pelo cenário fora da lista de edifícios. Mesmos pontos
	# físicos, reduzidos pela escala de cartografia da M08 e sem novos alvos.
	_marco("escarpa", Vector2(103*16+10,68),true)
	_marco("gruta", Vector2(108*16-3,64),true)
	_marco("cachoeira", Vector2(112*16+8,81),true)
	_marco("ponte_alta", Vector2(66*16,27),false,Rect2(0,0,80,24))
	_marco("arco_praca", Vector2(648,309),false,Rect2(0,0,80,30))
	_marco("arco_praca", Vector2(648,339),false,Rect2(0,16,80,14))
	_marco("arco_praca", Vector2(648,353),false,Rect2(0,30,80,26))
	var cheia := int(s.Mares.alta(s))
	_marco("passadico", Vector2(7*16,59*16-2),false,Rect2(0,0,32,40-4*cheia))
	_marco("frente_pier", Vector2(122*16,64*16),false,Rect2(0,10,48,17))
	_marco("frente_pier", Vector2(122*16,64*16+17),false,Rect2(0,0,48,56-6*cheia))
	marcos.sort_custom(func(a,b):return a[1].y+a[2].y < b[1].y+b[2].y)

func _marco(id:String, pos:Vector2, pe:bool, regiao:Rect2=Rect2()) -> void:
	var tex:=Art.tex("sprites/"+id+"_1712")
	if tex==null:
		return
	if regiao.has_area():
		var trecho:=AtlasTexture.new()
		trecho.atlas=tex
		trecho.region=regiao
		tex=trecho
	var tam:=tex.get_size()
	if pe:
		pos-=Vector2(tam.x*0.5,tam.y)
	marcos.append([tex,pos/16.0,tam/16.0,true])

func montar(m: CanvasLayer, solo: Texture2D) -> void:
	name="MapaIlha"
	preparar(m,solo,JANELA)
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
	_botao("lista","Lista",Vector2(388,140),Vector2(28,28),ver_lista)
	trilhas=_botao("trilhas","Trilhas",Vector2(0,122),Vector2(40,28),ver_lista.bind("trilhas_ilha"))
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
	localizacao=Estilo.rotulo(menu.corpo,menu.fonte,Vector2(0,173),"",AZUL)
	legenda=Estilo.rotulo(menu.corpo,menu.fonte,Vector2(0,187),"",OURO)
	# O mesmo quadro de repouso do personagem, sem reamostrar a coleção.
	var retrato:=preload("res://scripts/sim/avatares.gd").previa(s.avatar)
	moldura=Estilo.painel(self,Vector2(0,51),Vector2(40,66))
	moldura.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var figura:=TextureRect.new()
	figura.texture=retrato
	figura.mouse_filter=Control.MOUSE_FILTER_IGNORE
	figura.position=((moldura.size-retrato.get_size())*0.5-Vector2(0,5)).round()
	moldura.add_child(figura)
	var eu:=Estilo.rotulo(moldura,menu.fonte,Vector2(0,43),"Você",AZUL)
	eu.size.x=moldura.size.x
	eu.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	selecionar=_botao("guiar","Guiar",Vector2(272,174),Vector2(68,24),guiar)
	voltar=_botao("limpar","Parar",Vector2(344,174),Vector2(72,24),parar)
	_atualizar()
	if not menu.vista_mapa.is_empty():
		var vista:Dictionary=menu.vista_mapa
		if vista.alvo.x>=0:
			escolher(vista.alvo,vista.id,vista.horta,vista.nome,vista.chegada)
		escala=vista.escala
		origem=vista.origem
		nomes=vista.nomes
		menu.vista_mapa={}
		_limitar()
		_atualizar()
	elif s.guia.destino!="":
		if s.guia.destino==Guia.MARCA:
			escolher(s.guia.marca,"",false,s.guia.nome_marca,s.guia.ao_chegar)
		elif alvos.has(s.guia.destino):
			escolher(alvos[s.guia.destino],s.guia.destino,s.guia.caderno=="horta")
	queue_redraw()
	_montado=true
	if OS.has_feature("android") and OS.is_debug_build():
		menu.fechado.connect(_prova_android.bind("fechar"))
		_prova_android("abrir")

func _prova_android(evento:String)->void:
	if not OS.has_feature("android") or not OS.is_debug_build():
		return
	var dados:={"evento":evento,"t":Time.get_ticks_usec(),"local":s.loc,"x":s.pos.x,"y":s.pos.y,
		"energia":s.energy,"agua":s.water,"ouro":s.gold,"inventario":hash(s.inv),
		"guia":s.guia.destino,"escala":escala,"destino":previa.destino}
	# Fechar descarta a tela antes de renderizar o campo. A função estática
	# não depende do nó, só do estado medido na entrada do gesto.
	_apos_desenho(dados)

static func _apos_desenho(dados:Dictionary)->void:
	RenderingServer.frame_post_draw.connect(func():
		print("ILHA_VIVA_M08 ",JSON.stringify(dados)),CONNECT_ONE_SHOT)

func ver_lista(aba:String="rotas")->void:
	# A consulta é local ao menu. Não alterar a orientação da partida.
	menu.vista_mapa={"alvo":alvo,"id":"" if previa.destino==Guia.MARCA else previa.destino,
		"horta":previa.caderno=="horta","nome":previa.nome_marca,"chegada":previa.ao_chegar,
		"escala":escala,"origem":origem,"nomes":nomes}
	menu._ir(aba)

func _botao(id:String,t:String,p:Vector2,tam:Vector2,funcao:Callable) -> Button:
	var b:=Estilo.botao(menu.corpo,menu.fonte,p,tam,t,funcao,false,id in ["lista","trilhas"])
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
	_prova_android("zoom")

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
		if moldura.visible:
			ocupados.append(moldura.get_rect())
			ocupados.append(trilhas.get_rect())
		# No detalhe, o nome fica ao lado da fachada, não sobre o telhado.
		for f in fachadas:
			var predio:=Rect2(f.rect.position*escala-origem,f.rect.size*escala)
			if janela.intersects(predio):
				ocupados.append(predio if escala>=6 else Rect2(predio.get_center()-Vector2(1,1),Vector2(2,2)))
		# A pista pode ficar ao lado do destino, como na medição da Foz.
		# Reservar os símbolos antes de posicionar qualquer nome.
		for c in alvos.values():
			ocupados.append(Rect2(tela(c)-Vector2(3,3),Vector2(6,6)))
		ocupados.append(Rect2(tela(jogador)-Vector2(5,5),Vector2(10,10)))
		var corpo:=8 if escala==geral else 9
		var textos:Dictionary={}
		var ordem := alvos.keys()
		# O secador fica entre os dois pontos da feira na última faixa livre.
		if escala<6:
			for chave in ["terreiro_cura","cura","lago","clareira","entreposto","apiario","cume","colmeias","secador"]:
				if ordem.has(chave):
					ordem.erase(chave)
					ordem.push_front(chave)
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
			var largura:float=menu.fonte.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,corpo).x
			var tam:=Vector2(ceilf(largura)+4,13 if escala==geral else 15)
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
					"cura": opcoes.push_front(Vector2(328,24))
					"terreiro_cura": opcoes.push_front(Vector2(331,42))
					"clareira": opcoes.push_front(Vector2(279,29))
					"lago": opcoes.push_front(Vector2(308,6))
					"entreposto": opcoes.push_front(Vector2(p.x-37,p.y-13))
					"colmeias": opcoes.push_front(Vector2(p.x-22,0))
					"apiario": opcoes.push_front(Vector2(p.x+1,0))
					"cume": opcoes.push_front(Vector2(p.x-23,13))
			# Entre o Juncal e a ponte sobra uma faixa menor que os saltos fixos.
			# Procura só quando as posições usuais se esgotam e mantém os hitboxes.
			for indice in range(opcoes.size()+1):
				if indice==opcoes.size():
					var extra:=_faixa_livre(p,tam,janela,ocupados)
					if extra.x<0: break
					opcoes.append(extra)
				var pos:Vector2=opcoes[indice]
				var area:=Rect2(pos.round(),tam)
				if not janela.encloses(area) or not _livre(area,ocupados):
					continue
				ocupados.append(area)
				etiquetas[id]=area
				textos[id]=txt
				var fim:=p.clamp(area.position,area.end)
				if fim.distance_to(p)>7 and (fim.distance_to(p)<17 or id==previa.destino):
					var de:=p.move_toward(fim,4.0).round()
					draw_line(de,fim,TINTA,2.0)
					draw_line(de,fim,OURO,1.0)
				break
		for id in textos:
			var q:Vector2=etiquetas[id].position+Vector2(2,corpo+1)
			draw_string_outline(menu.fonte,q,textos[id],HORIZONTAL_ALIGNMENT_LEFT,-1,corpo,3,TINTA)
			draw_string(menu.fonte,q,textos[id],HORIZONTAL_ALIGNMENT_LEFT,-1,corpo,OURO if id==previa.destino and alvo.x>=0 else Color("fff3cc"))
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
	if moldura.visible and moldura.get_rect().has_point(p):
		centrar()
		return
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
	if nomes:
		for id in etiquetas:
			if etiquetas[id].has_point(p):
				escolher(alvos[id],id)
				return
	for f in fachadas:
		if f.rect.has_point(mundo):
			escolher(f.c,f.id,false,f.nome)
			return
	if perto!="":
		escolher(alvos[perto],perto)
	elif Rect2(Vector2.ZERO,grade).has_point(mundo):
		escolher(Vector2i(mundo.floor()))

func escolher(c:Vector2i,id:String="",horta:bool=false,titulo:String="Marcação",chegada:String="",norte:bool=false) -> void:
	alvo=c
	caminho.clear()
	if not horta and id==s.guia.destino and not s.guia.etapas.is_empty():
		previa.pela_ponte(s,jogador,id,s.guia.etapas)
	elif norte:
		previa.pela_ponte(s,jogador,id)
	elif id=="":
		previa.marcar(s,c,titulo,chegada)
	else:
		previa.definir(s,id,horta)
		if previa.caderno=="horta":
			alvo=s.Hortas.LOCAIS[id][0]
	var a:=jogador
	if not previa.etapas.is_empty():
		for passo in previa.desvio:
			caminho.append(passo)
	elif previa.distancias.has(a):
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
	if _montado:_prova_android("alvo")

static func distancia(passos:int) -> String:
	if passos<0: return "Sem passagem"
	if passos==0: return "Você está aqui"
	return "1 casa" if passos==1 else "%d casas" % passos

func _atualizar() -> void:
	var local:String=s.lay.regiao(jogador).get("nome","Ilha") if s.loc=="fazenda" else s.lay.sala_dados(s.loc).get("nome",s.loc.capitalize())
	selecionar.disabled=caminho.is_empty()
	voltar.disabled=s.guia.destino=="" and alvo.x<0
	afastar.disabled=escala==geral
	aproximar.disabled=escala>=12
	moldura.visible=escala==geral and -origem.x>=moldura.size.x
	trilhas.visible=moldura.visible
	var nivel: String="Ilha" if escala==geral else ("Bairro" if escala<12 else "Rua")
	localizacao.text="%s · %s" % [local,nivel]
	legenda.text="Toque em um destino"
	menu.status.text="Azul é você   ·   Dourado indica destinos   ·   Eu centraliza   ·   Aa alterna nomes"
	if alvo.x>=0:
		var nome:String=previa.nome()
		if caminho.is_empty():
			legenda.text="Sem passagem até esse ponto"
			menu.status.text="Escolha um trecho livre ou a entrada do edifício."
		else:
			legenda.text="%s · %s" % [nome,distancia(caminho.size()-1)]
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
				menu.status.text="Ao chegar, vire para cima e examine com a mão livre." if previa.ao_chegar=="Chegou · Mão para cima" else "Ao chegar   ·   "+previa.ao_chegar.trim_prefix("Chegou · ")
	if pistas_capitulo.size()>1:
		if alvo.x<0:
			legenda.text="Escolha uma pista"
	# O guia em curso é independente da inspeção. Parar só o cancela se
	# o destino mostrado for o mesmo. Desfazer recupera o traçado anterior.
	voltar.text="Desfazer" if _outra_previa() else ("Limpar" if s.guia.destino=="" else "Parar")

func guiar() -> void:
	if caminho.is_empty():
		return
	if not previa.etapas.is_empty():
		s.guia.pela_ponte(s,jogador,previa.destino,previa.etapas)
	elif previa.destino==Guia.MARCA and previa.nome_marca=="Teo":
		s.Primeiros.guiar(s)
	elif previa.destino==Guia.MARCA:
		s.guia.marcar(s,alvo,previa.nome_marca,previa.ao_chegar)
	else:
		s.guia.definir(s,previa.destino,previa.caderno=="horta")
	menu.fechar_menu()

func _outra_previa()->bool:
	if s.guia.destino=="" or alvo.x<0:return false
	return previa.destino!=s.guia.destino or (previa.destino==Guia.MARCA and previa.marca!=s.guia.marca) or previa.caderno!=s.guia.caderno

func parar() -> void:
	if _outra_previa():
		if s.guia.destino==Guia.MARCA:
			escolher(s.guia.marca,"",false,s.guia.nome_marca,s.guia.ao_chegar)
		elif alvos.has(s.guia.destino):
			escolher(alvos[s.guia.destino],s.guia.destino,s.guia.caderno=="horta")
		return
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
	# Varrer a partir do ponto. Para cada linha, saltar toda a largura
	# ocupada em vez de testar pixel a pixel nas regiões mais densas.
	var distancia:=77.0
	var inicio:=(p-tam*0.5).round()
	inicio.x=clampf(inicio.x,0,janela.size.x-tam.x)
	for faixa in range(0,76,3):
		if faixa>distancia+1:break
		for dy in ([0] if faixa==0 else [-faixa,faixa]):
			var y:float=inicio.y+dy
			if y<0 or y+tam.y>janela.size.y:continue
			var bloqueios:Array[Rect2]=[]
			for r in ocupados:
				if r.end.y>y and r.position.y<y+tam.y:bloqueios.append(r)
			for sentido in [-1,1]:
				var area:=Rect2(Vector2(inicio.x,y),tam)
				while janela.encloses(area) and area.get_center().distance_to(p)<distancia:
					var livre:=true
					for r in bloqueios:
						if area.intersects(r):
							area.position.x=ceilf(r.end.x) if sentido>0 else floorf(r.position.x-tam.x)
							livre=false
					if livre:
						melhor=area.position
						distancia=area.get_center().distance_to(p)
						break
	return melhor


func _livre(area:Rect2,ocupados:Array[Rect2])->bool:
	for a in ocupados:
		if a.intersects(area):return false
	return true
