extends RefCounted
## O conjunto herda a base física e o plano Y da lenha. Somente o lado
## direito trabalha. A memória de Bento segue na pilha à esquerda.
const Art=preload("res://scripts/art.gd")
const Q=preload("res://scripts/sim/queijaria.gd")
const I=preload("res://scripts/sim/irrigacao.gd")
const T=preload("res://scripts/world/triagem_pomar_view.gd")
var lenha:Sprite2D
var bomba:Sprite2D
var bancada:Node2D
var queijo:Sprite2D
var fuso:Node2D
var gotas:Array[Sprite2D]=[]
var ultima_fase:=""
var movimento:Tween
var curso:Tween
var _progresso:=-1
var _dia:=-1
const REPOUSO:=-16
const ABERTA:=-24
const APERTO:=-17
const ASSENTADA:=-19
const MESA:=-26

func _recorte(pai:Node2D,arte:String,x:int,y:int,r:=Rect2i())->Sprite2D:
	return T._regiao(pai,Art.tex("sprites/"+arte),x,y,r)

func montar(w:Object,s:Object):
	if w.objetos_nodes.has("reservatorio"):
		var grupo:Node2D=w.objetos_nodes.reservatorio
		var barril:Sprite2D=grupo.get_child(-1)
		# A bica da imagem olha para a direita. A base fica escondida pelo barril.
		bomba=_recorte(grupo,"bomba_gotejo_mm49",I.BICA.x*16-4,-49)
		bomba.flip_h=true
		grupo.move_child(bomba,barril.get_index())
		for i in 3:
			var gota:=_recorte(grupo,"reservatorio_cheio",0,0,Rect2i(10,6,2,2))
			gota.position=Vector2(I.BICA.x*16-3,-31)
			gota.hide()
			gotas.append(gota)
	if not w.objetos_nodes.has("vcaixote2"):
		return
	var apoio:Node2D=w.objetos_nodes.vcaixote2
	lenha=apoio.get_child(-1)
	bancada=Node2D.new()
	bancada.name="Prensa"
	bancada.position=Vector2(Q.PRENSA.x*16+5,0)
	apoio.add_child(bancada)
	apoio.move_child(bancada,lenha.get_index())
	# Madeira seca encostada na perna da mesa, junto à leitura antiga.
	_recorte(bancada,"lenha_f1",-22,-14,Rect2i(0,9,12,14))
	# Uma roda, a mesma silhueta usada no inventário. Ela só surge com o lote.
	queijo=_recorte(bancada,"icone32_queijo_fresco",-11,MESA)
	for x in [-12,9]:
		_recorte(bancada,"cerca_h",x,-28,Rect2i(0,0,4,16))
		_recorte(bancada,"cerca_h",x,-15,Rect2i(0,0,4,15))
	_recorte(bancada,"banco_f1",-13,-9,Rect2i(5,14,26,6))
	_recorte(bancada,"banco_f1",-13,-31,Rect2i(6,3,26,5))
	fuso=Node2D.new()
	bancada.add_child(fuso)
	_recorte(fuso,"cerca_h",-2,-15,Rect2i(0,0,4,16))
	_recorte(fuso,"banco_f1",-9,-3,Rect2i(8,14,18,5))
	_recorte(fuso,"cerca_h",-7,-13,Rect2i(5,4,14,3))
	atualizar(s,true)

func jato():
	if bomba==null or not bomba.is_visible_in_tree():
		return
	if movimento!=null and movimento.is_valid():
		movimento.kill()
	movimento=bomba.create_tween().set_parallel()
	for i in gotas.size():
		var p:=gotas[i]
		p.position=Vector2(I.BICA.x*16-3,-32)
		p.show()
		movimento.tween_property(p,"position:y",-20.0,0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(0.10*i)
		movimento.tween_callback(p.hide).set_delay(0.18+0.10*i)

# A rosca abre espaço, a peça assenta na mesa e o prato desce até encostar.
# O Tween move os próprios sprites em pixels inteiros, sem um segundo colisor.
func _apertar(t:float):
	var abrir:=smoothstep(0.0,0.32,t)
	var apoiar:=smoothstep(0.18,0.46,t)
	var apertar:=smoothstep(0.43,1.0,t)
	fuso.position.y=roundf(lerpf(lerpf(REPOUSO,ABERTA,abrir),APERTO,apertar))
	queijo.position.y=MESA+roundf(4.0*(1.0-apoiar))

func _recolher(t:float):
	fuso.position.y=roundf(lerpf(ABERTA,REPOUSO,smoothstep(0.0,1.0,t)))

func _parar():
	if curso!=null and curso.is_valid():
		curso.kill()
	curso=null
	queijo.position.y=MESA

func _prensa(s:Object,fase:String):
	# de_dict reconstrói o progresso mesmo ao recarregar o mesmo FarmSim,
	# no mesmo ponto e dia. Uma carga só exibe a posição já alcançada.
	var progresso:int=s.prog.get_instance_id()
	var continua:bool=_progresso==progresso and _dia==s.day
	if continua and fase==ultima_fase:
		return
	var anterior:=ultima_fase
	_dia=s.day
	_progresso=progresso
	ultima_fase=fase
	_parar()
	lenha.visible=fase=="oficina"
	bancada.visible=not lenha.visible
	queijo.visible=fase in ["pronto","curando"]
	fuso.position.y=ABERTA if queijo.visible else REPOUSO
	if fase=="curando":
		fuso.position.y=APERTO if s.day==s.prog.stats[Q.INICIO] else ASSENTADA
	var sombra:Node2D=lenha.get_parent().get_node("Sombra")
	sombra.rx=11.0 if lenha.visible else 17.0
	sombra.queue_redraw()
	sombra.position.x=lenha.position.x+(14 if lenha.visible else 17)
	if not continua or not fuso.is_visible_in_tree() or s.celula()!=Q.PRENSA+Vector2i.DOWN:
		return
	if anterior=="livre" and fase=="curando":
		_apertar(0.0)
		curso=fuso.create_tween()
		curso.tween_method(_apertar,0.0,1.0,0.48)
	elif anterior=="pronto" and fase=="cesta":
		_recolher(0.0)
		curso=fuso.create_tween()
		curso.tween_method(_recolher,0.0,1.0,0.28)

func atualizar(s:Object,exterior:bool):
	if not exterior:
		if _progresso!=-1:
			_parar()
			_progresso=-1
		return
	if bomba!=null:
		var d:Vector2=Vector2(I.BICA.x*16+4,(I.BICA.y+1)*16)-s.pos
		bomba.modulate.a=0.34 if d.y>0 and d.y<50 and absf(d.x)<16 else 1.0
	if lenha==null:
		return
	_prensa(s,Q.estado(s))
	if bancada.visible:
		var distancia:Vector2=bancada.global_position-s.pos
		bancada.modulate.a=0.35 if distancia.y>0 and distancia.y<42 and absf(distancia.x)<20 else 1.0

## O cabo sobe acima das duas células de toque. Só a geometria real do
## fuso é elegível ali. A distância e a posição dos pés são validadas em main.
func toque_fuso(p:Vector2)->bool:
	if fuso==null or not fuso.is_visible_in_tree():
		return false
	for parte:Sprite2D in fuso.get_children():
		if parte.get_rect().has_point(parte.get_global_transform_with_canvas().affine_inverse()*p):
			return true
	return false
