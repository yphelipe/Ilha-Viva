extends RefCounted
## A memória e as prévias consultam a carreira. Os objetos do mundo são
## os únicos lugares em que o jogador assume um compromisso.
const Origens = preload("res://scripts/sim/origens.gd")
const Capitulos = preload("res://scripts/sim/capitulos_origem.gd")
const Estilo = preload("res://scripts/ui/estilo.gd")
const Mobiliario = preload("res://scripts/world/mobiliario_vila.gd")
const Art = preload("res://scripts/art.gd")
const NOMES := {
	"lua_casco":"O bilhete no casco", "lua_medida":"A primeira medida",
	"lua_corrente":"A outra margem", "lua_caderno":"O mapa da escola",
	"banca_molde":"A madeira de Bento", "banca_receita":"A primeira receita",
	"banca_convite":"Um convite na vila", "banca_mesa":"O livro da banca"
}
const COR := Color("ffdf90")

static func _texto(m:CanvasLayer,p:Vector2,tam:Vector2,texto:String,cor:Color=Color("fff2d0")) -> Label:
	var l:=Estilo.rotulo(m.corpo,m.fonte,p,texto,cor)
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.size=tam
	return l

static func abrir(m:CanvasLayer) -> void:
	var s:Object=m.sim
	if not Origens.guiada(s):
		m._ir("diario")
		return
	var v:Array=s.prog.historia_vista
	var trilha:Dictionary=Origens.trilha(s)
	var cap:Dictionary=Origens.continuacao(s)
	var legado:Dictionary=Origens.legado(s)
	var arco:Dictionary=Origens.ROTAS[s.avatar]
	var segunda:=not (cap.is_empty() and legado.is_empty())
	var imagem:=TextureRect.new()
	imagem.texture=Art.tex("sprites/barco_f1") if s.avatar=="feminino" else Mobiliario.textura("mesa_feira")
	imagem.position=Vector2(9,8)
	imagem.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	imagem.mouse_filter=Control.MOUSE_FILTER_IGNORE
	imagem.name="objeto_origem"
	m.corpo.add_child(imagem)
	var titulo:String=Capitulos.TITULOS[s.avatar] if segunda else Origens.TITULOS[s.avatar]
	_texto(m,Vector2(62,4),Vector2(244,14),("II   " if segunda else "I   ")+titulo,COR).name="titulo_origem"
	_texto(m,Vector2(62,22),Vector2(246,26),arco.resumo if not segunda else "Depois de “"+Origens.TITULOS[s.avatar]+"”")
	Estilo.botao(m.corpo,m.fonte,Vector2(323,0),Vector2(91,22),"Diário",m._ir.bind("diario"),false).name="voltar_diario"
	var cabecalho:="Próximo passo"
	var texto:String=Origens.primeiro_passo(s) if Origens.antes_da_casa(s) else arco.pista
	if not legado.is_empty():
		cabecalho=legado.titulo
		texto=legado.texto
	elif segunda:
		texto=cap.texto
	elif not trilha.is_empty():
		texto=trilha.texto
	_texto(m,Vector2(4,54),Vector2(404,15),cabecalho,COR)
	_texto(m,Vector2(4,70),Vector2(405,30),texto).name="dica_origem"
	var itens:Array=[]
	if segunda:
		for chave in Capitulos.ORDEM[s.avatar]:
			if chave in v:
				itens.append("Dia %d   %s" % [int(s.prog.stats.get("saga_"+chave,0)),NOMES[chave]])
	else:
		itens.append("A carta de Almir")
		if s.prog.cumprida("chegada"):
			itens.append(arco.objetivo)
		if Origens.descobriu(s):
			itens.append("A lua no casco" if s.avatar=="feminino" else "A placa no caixote")
		if trilha.get("atual",0)>=3:
			itens.append("A primeira pesca" if s.avatar=="feminino" else "Uma venda na feira")
	_texto(m,Vector2(4,102),Vector2(410,14),"O que ficou no caderno",COR)
	for i in itens.size():
		_texto(m,Vector2(4+(i%2)*207,120+(i/2)*17),Vector2(203,16),itens[i])
	Estilo.botao(m.corpo,m.fonte,Vector2(0,170),Vector2(80,24),"Cartas",m._abrir_correio,false).name="origem_cartas"
	var pontos:Array=Origens.pontos_iniciais(s) if Origens.antes_da_casa(s) else cap.get("alvos",[])
	if not pontos.is_empty():
		for i in pontos.size():
			Estilo.botao(m.corpo,m.fonte,Vector2(86+166*i,170),Vector2(162,24),"Ver "+pontos[i].nome,_prever.bind(m,i),false).name="origem_alvo_"+str(i)
	elif trilha.get("atual",-1) in [0,4]:
		Estilo.botao(m.corpo,m.fonte,Vector2(86,170),Vector2(162,24),"Ver pista no mapa",_prever.bind(m,0),false).name="origem_alvo_0"
	else:
		Estilo.botao(m.corpo,m.fonte,Vector2(86,170),Vector2(108,24),"Mapa",m._ir.bind("mapa"),false).name="origem_mapa"
	m.status.text="O mapa só mostra o caminho. A escolha acontece no lugar." if pontos.size()==2 else "Caderno de "+s.nome

static func _prever(m:CanvasLayer,i:int) -> void:
	m._ir("mapa")
	var mapa:Node=m.corpo.get_node("MapaIlha")
	mapa.ver_pista(i)
