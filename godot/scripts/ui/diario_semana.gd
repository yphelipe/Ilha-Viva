extends RefCounted
## A leitura é livre. Só o quadro presencial permite inscrição, troca e prêmio.
const V=preload("res://scripts/sim/semana_vila.gd")
const R=preload("res://scripts/sim/roteiro_semana.gd")
const UI=preload("res://scripts/ui/estilo.gd")
const Rostos=preload("res://scripts/ui/retratos.gd")
const Itens=preload("res://scripts/ui/itens_ui.gd")
const OURO:=Color("ffdf90")
const VERDE:=Color("baf0c5")
const PAPEL:=Color("fff2d0")

static func chamada(s:Object) -> String:
	match V.estado(s):
		"ativo": return "Sete dias    ·    %d de 7" % (s.day-s.prog.stats[V.DIA]+1)
		"premio": return "Sete dias    ·    Prêmio!"
		"recebido": return "Sete dias    ·    Bilhete"
	return "Sete dias na vila"

static func _linha(m:CanvasLayer,y:int,t:String,cor:=PAPEL,x:=0) -> void:
	UI.rotulo(m.corpo,m.fonte,Vector2(x,y),t,cor)

static func _botao(m:CanvasLayer,id:String,x:int,y:int,w:int,t:String,acao:Callable) -> void:
	UI.botao(m.corpo,m.fonte,Vector2(x,y),Vector2(w,25),t,acao,false,true).name="semana_"+id

static func _guiar(m:CanvasLayer,ponto:Dictionary) -> void:
	var s:Object=m.sim
	R.orientar(s,ponto)
	m.fechar_menu()

static func _icone(m:CanvasLayer,y:int,id:String) -> void:
	var i:=TextureRect.new()
	i.texture=Itens.icone(id)
	i.stretch_mode=TextureRect.STRETCH_KEEP_CENTERED
	i.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	i.position=Vector2(4,y)
	i.size=Vector2(32,32)
	i.mouse_filter=Control.MOUSE_FILTER_IGNORE
	m.corpo.add_child(i)

static func _escolha(m:CanvasLayer,estado:String) -> void:
	var s:Object=m.sim
	var aviso:="Escolha no quadro. O prazo só começa quando você se inscrever."
	if estado=="expirou":
		aviso="O prazo terminou. Você pode se inscrever outra vez."
	elif s.prog.stats.has(V.P):
		aviso="Nova semana disponível. O último bilhete continua no quadro."
	if s.day>100000-V.DIAS+1:
		aviso="Não há sete dias disponíveis no calendário."
	_linha(m,30,aviso,VERDE)
	_icone(m,52,"nabo")
	_linha(m,53,"Horta da vila    ·    Lúcia",OURO,44)
	_linha(m,69,"Faça 4 plantios e 4 colheitas. Confira a época.",PAPEL,44)
	_botao(m,"safra",305,54,109,"Prever safra",m._abrir_safra)
	_icone(m,93,"queijo_fresco")
	_linha(m,94,"Do vale ao cais    ·    Bento",OURO,44)
	_linha(m,110,"Entregue 1 queijo e retire 2 lotes no secador.",PAPEL,44)
	_botao(m,"oficios",305,95,109,"Ver oficinas",m._ir.bind("rotas"))
	_linha(m,135,R.estoque(s),VERDE)
	_linha(m,151,"A troca é opcional. O prêmio do desafio é 3 adubos ou 8 rações.")

static func _andamento(m:CanvasLayer) -> void:
	var s:Object=m.sim
	var st:Dictionary=s.prog.stats
	var id:int=st[V.R]
	var rota:Dictionary=V.ROTAS[id]
	var v:=V.avancos(st)
	var noites:int=st[V.DIA]+V.DIAS-1-s.day
	var tempo:="Último dia" if noites==0 else "Dia %d de 7" % (V.DIAS-noites)
	_linha(m,31,rota.nome+"    ·    "+tempo,VERDE)
	for i in 2:
		var meta:Array=rota.metas[i]
		_linha(m,51,"%s    %d / %d"%[meta[2],mini(v[i],meta[1]),meta[1]],VERDE if v[i]>=meta[1] else PAPEL,208*i)
	if id==1:
		var p:=R.horta(s,noites)
		_linha(m,75,"Hoje    ·    %d para colher    ·    %d para regar"%[p.prontas,p.regar],OURO)
		_linha(m,93,p.dica)
		_linha(m,113,"Até o prazo, sem novos plantios ou adubo",OURO)
		_linha(m,129,"Canteiros prontos    ·    Com rega diária  %d    ·    Sem rega manual  %d"%[p.manual,p.auto])
		var alvo:=R.canteiro(s,v[0]<rota.metas[0][1])
		var vasos:=PackedStringArray()
		for i in 2:
			var fase:String=s.Janela.estado(s,i)
			if fase in ["pronto","seco"]:
				vasos.append("vaso %d para %s" % [i+1,"colher" if fase=="pronto" else "regar"])
		if not vasos.is_empty():
			_linha(m,149,"Janela de Almir    ·    "+"    ·    ".join(vasos),VERDE)
		if not alvo.is_empty():
			_botao(m,"canteiro",139,174,134,"Guiar · "+alvo.acao,_guiar.bind(m,alvo))
		_botao(m,"safra",280,174,134,"Prever safra",m._abrir_safra)
	else:
		var dicas:=V.andamento(s)
		_icone(m,71,"queijo_fresco")
		_linha(m,80,dicas[0],PAPEL,45)
		_icone(m,109,"laranja" if V.S.receita(s)=="laranja" else "milho")
		_linha(m,118,dicas[1],PAPEL,45)
		_linha(m,149,dicas[2],OURO)
		_botao(m,"prensa",139,174,134,"Queijaria",m._ir.bind("queijaria"))
		_botao(m,"secador",280,174,134,"Secador",m._ir.bind("secador"))

static func _resultado(m:CanvasLayer,estado:String) -> void:
	var s:Object=m.sim
	var st:Dictionary=s.prog.stats
	var id:int=st[V.R]
	var autor:String=V.AUTORES[id]
	var nome:="Lúcia" if autor=="lucia" else "Bento"
	var ret:=TextureRect.new()
	Rostos.configurar(ret)
	ret.texture=Rostos.textura(autor,"feliz")
	ret.position=Vector2(0,47)
	m.corpo.add_child(ret)
	_linha(m,46,V.ROTAS[id].nome+"    ·    "+nome,OURO,75)
	if estado=="premio":
		_linha(m,67,"Desafio cumprido! Seu prêmio não vence.",VERDE,75)
		_linha(m,87,"Escolha 3 adubos ou 8 rações no quadro.",PAPEL,75)
		_linha(m,130,"Deixe espaço na mochila antes de retirar o prêmio.")
	else:
		_linha(m,67,"Você recebeu "+V.PREMIOS[int(st[V.P])][2]+".",VERDE,75)
		var dias:int=st[V.DIA]+V.DIAS-s.day
		_linha(m,87,"Nova inscrição amanhã." if dias==1 else "Nova inscrição em %d dias."%dias,PAPEL,75)
		_linha(m,124,"O bilhete de "+nome+" ficou no quadro. Você pode relê-lo até a próxima inscrição.")
		if not st.has(V.COMENTARIO):
			_linha(m,143,"Quando passar por lá, converse com "+nome+".",OURO)

static func abrir(m:CanvasLayer) -> void:
	var s:Object=m.sim
	var estado:=V.estado(s)
	_linha(m,5,"Sete dias na vila    ·    "+s.data_texto(),OURO)
	_botao(m,"voltar",310,0,104,"Diário",m._ir.bind("diario"))
	match estado:
		"ativo": _andamento(m)
		"premio","recebido": _resultado(m,estado)
		_: _escolha(m,estado)
	_botao(m,"quadro",0,174,132,"Guiar ao quadro",m._guiar.bind("praca"))
	m.status.text=R.janela(s) if s.loc=="fazenda" else "A orientação aparece quando você sair. O quadro funciona das 8h às 18h, fora da feira."
