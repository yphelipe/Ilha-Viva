extends CanvasLayer
## O plantio exige escolha e confirmação distintas. O toque que abre
## a página nunca gasta uma unidade da mochila.
const J=preload("res://scripts/sim/janela.gd")
const E=preload("res://scripts/ui/estilo.gd")
const Itens=preload("res://scripts/ui/itens_ui.gd")
const D=preload("res://scripts/sim/defs.gd")
const TAM:=Vector2(428,238)
const MEL:=Color("ffdc88")
const FOLHA:=Color("b5eb9f")
const ETAPA:={"vazio":"Livre","regado":"Plantado","seco":"Pede água","brotou":"Brotou","pronto":"Pronto"}
signal fechado
signal mudou(som:String)
var s:Object
var f:Font
var painel:NinePatchRect
var pagina:Control
var vaso:=0
var escolha:=""
var mensagem:Label

func abrir(sim:Object,fonte:Font) -> void:
	s=sim
	f=fonte
	layer=20
	E.fundo(self,0.5)
	painel=E.painel(self,((get_viewport().get_visible_rect().size-TAM)*0.5).round(),TAM)
	E.rotulo(painel,f,Vector2(16,12),"Janela de Almir",MEL)
	E.botao(painel,f,Vector2(343,7),Vector2(72,24),"Fechar",fechar_menu,false,true).name="janela_fechar"
	vaso=clampi(s.celula().x-7,0,1)
	_montar()

func _icone(pai:Control,id:String,pos:Vector2) -> void:
	var t:=TextureRect.new()
	t.texture=Itens.icone(id)
	t.position=pos
	t.size=Vector2(32,32)
	t.stretch_mode=TextureRect.STRETCH_KEEP_CENTERED
	t.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter=Control.MOUSE_FILTER_IGNORE
	pai.add_child(t)

func _trocar(i:int) -> void:
	vaso=i
	escolha=""
	_montar()

func _selecionar(cu:String) -> void:
	escolha=cu
	_montar()

func _montar(nota:="") -> void:
	if pagina!=null:
		painel.remove_child(pagina)
		pagina.queue_free()
	pagina=Control.new()
	pagina.size=TAM
	pagina.mouse_filter=Control.MOUSE_FILTER_IGNORE
	painel.add_child(pagina)
	E.rotulo(pagina,f,Vector2(149,12),"Água %d   ·   Variedades %d/6"%[s.water,J.total(s)])
	for i in 2:
		var t:="Vaso %d   ·   %s"%[i+1,ETAPA[J.estado(s,i)]]
		var b:=E.botao(pagina,f,Vector2(14+202*i,35),Vector2(198,27),t,_trocar.bind(i),false,true)
		b.name="vaso_%d"%i
		if i==vaso:
			b.add_theme_color_override("font_color",MEL)
			b.add_theme_stylebox_override("normal",b.get_theme_stylebox("pressed"))
	var e:=J.estado(s,vaso)
	var cu:=escolha if e=="vazio" else J.cultura(s,vaso)
	var acao:=""
	var dica:=""
	if e=="vazio":
		for idx in J.CULTURAS.size():
			var id:String=J.CULTURAS[idx]
			var n:=int(s.inv.get(id,0))
			var pos:=Vector2(14+134*(idx%3),69+42*floori(idx/3.0))
			var item:=E.botao(pagina,f,pos,Vector2(131,39),"",_selecionar.bind(id),false,true)
			item.name="escolher_"+id
			item.disabled=n==0
			_icone(item,id,Vector2(3,3))
			E.rotulo(item,f,Vector2(38,4),String(D.CROPS[id].nome),MEL if id==cu else Color("fff1cd"))
			E.rotulo(item,f,Vector2(38,19),"%s%s"%[str(n) if n<1000 else "999+", "  ·  Salva" if J.guardou(s,id) else ""],FOLHA if n>0 else Color("c8b59b"))
			if id==cu:
				item.add_theme_stylebox_override("normal",item.get_theme_stylebox("pressed"))
		dica="Escolha uma colheita da mochila. Regue em dois dias diferentes."
		if cu!="":
			acao="Plantar e regar"
			dica="Usar 1 %s e 1 água agora. Regue de novo a partir de amanhã."%String(D.CROPS[cu].nome).to_lower()
			if J.Tx.quantidade(s.selecionados,"inv",cu)>=int(s.inv.get(cu,0)):
				nota="Só resta colheita selecionada. Ela rende as mesmas 3 sementes."
	else:
		_icone(pagina,cu,Vector2(26,84))
		E.rotulo(pagina,f,Vector2(73,81),String(D.CROPS[cu].nome),MEL)
		E.rotulo(pagina,f,Vector2(73,103),"Regas  %d de 2"%[1 if e in ["seco","regado"] else 2],FOLHA)
		_icone(pagina,D.CROPS[cu].semente_item,Vector2(244,84))
		E.rotulo(pagina,f,Vector2(285,92),"3 sementes")
		match e:
			"regado":
				dica="A terra está úmida. Volte amanhã para a segunda rega."
			"seco":
				acao="Regar  ·  1 água"
				dica="O vaso está seco. Regue hoje e recolha as sementes amanhã."
			"brotou":
				dica="O broto abriu as primeiras folhas. As sementes ficam prontas amanhã."
			"pronto":
				acao="Recolher 3 sementes"
				dica="Guarde as sementes na mochila e plante na estação certa."
	if s.water==0 and e in ["vazio","seco"]:
		dica="O regador está vazio. Encha no poço da fazenda."
		acao=""
	E.rotulo(pagina,f,Vector2(16,157),dica)
	mensagem=E.rotulo(pagina,f,Vector2(16,177),nota,FOLHA)
	if e=="vazio":
		E.rotulo(pagina,f,Vector2(16,204),"Duas regas rendem 3 sementes.",MEL)
	if acao!="":
		E.botao(pagina,f,Vector2(220,195),Vector2(194,32),acao,_confirmar.bind(vaso,e,cu),false,true).name="janela_confirmar"

func _confirmar(i:int,e:String,cu:String) -> void:
	if i!=vaso or (e=="vazio" and cu!=escolha):
		return
	var anterior:=J.total(s)
	var erro:=J.agir(s,i,e,cu)
	if erro!="":
		_montar(erro)
		return
	escolha=""
	var nova:=(J.total(s)>anterior)
	var nota:="3 sementes de %s na mochila."%String(D.CROPS[cu].nome).to_lower() if e=="pronto" else ""
	if nova and J.total(s)==6:
		nota+=" Você guardou todas as variedades!"
	_montar(nota)
	mudou.emit({"pronto":"colher","seco":"regador","vazio":"plantar"}[e])

func aviso_save() -> void:
	mensagem.text="Não foi possível salvar. Tente de novo pelo menu."

func fechar_menu() -> void:
	if not is_queued_for_deletion():
		queue_free()
		fechado.emit()
