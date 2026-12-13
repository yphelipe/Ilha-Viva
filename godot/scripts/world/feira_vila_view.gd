extends RefCounted
## A feira ocupa a mesa e o caixote da praça. Os três lugares da mesa
## conservam a linha dos pés, os sólidos e o atendimento pelo sul.
const Brisa=preload("res://scripts/world/brisa.gd")
var brisa:=Brisa.new()
const Art=preload("res://scripts/art.gd")
const Luzes=preload("res://scripts/world/luzes_locais.gd")
const Pecas=preload("res://scripts/world/mobiliario_vila.gd")
const Frutos=preload("res://scripts/sim/frutos_vila.gd")
const Triagem=preload("res://scripts/world/triagem_pomar_view.gd")
const LARGURA=46
const ALTURA=46
const SAFRAS=["nabo","milho","abobora",""]
const PRODUTOS={
	"nabo":Rect2i(0,0,19,16),
	"milho":Rect2i(6,0,5,12),
	"abobora":Rect2i(2,0,22,20),
}
var banca:Sprite2D
var caixa:Sprite2D
var cobertura:Sprite2D
var luz:PointLight2D
var laranjas:Array[Sprite2D]=[]
var produtos:Dictionary={}
var pote:Sprite2D
var geleia:Sprite2D
var pao:Sprite2D
var bilhete:Sprite2D
var cesta:Node2D
var placa:Sprite2D
var placa_oeste:Sprite2D
var estandarte:Sprite2D
var produto_exposto:=""

func _por(pai:Node2D,tx:Texture2D,x:int,y:int,r:=Rect2i())->Sprite2D:
	var p:=Sprite2D.new()
	p.centered=false
	p.position=Vector2(x,y)
	p.texture=tx
	if r.has_area():
		p.region_enabled=true
		p.region_rect=r
	pai.add_child(p)
	return p

func _palha()->Texture2D:
	# Encaixar as duas extremidades sem redimensionar a fibra.
	var faixa:=Pecas._fonte("sprites/fibra_redes_mm48")
	var out:=Image.create(LARGURA,14,false,Image.FORMAT_RGBA8)
	out.blit_rect(faixa,Rect2i(3,0,23,14),Vector2i.ZERO)
	out.blit_rect(faixa,Rect2i(66,0,23,14),Vector2i(23,0))
	return ImageTexture.create_from_image(out)

func _pote(venda:Image,regiao:Rect2i)->Texture2D:
	var out:=Image.create(regiao.size.x,regiao.size.y,false,Image.FORMAT_RGBA8)
	Pecas._item(out,venda,regiao,Vector2i.ZERO,[venda.get_pixel(65,39),venda.get_pixel(81,44)])
	return ImageTexture.create_from_image(out)

func montar(mundo:Node2D,objetos:Dictionary,s:Object):
	if not objetos.has("vmesa") or not objetos.has("vcaixote1"):
		return
	banca=objetos.vmesa.get_child(-1)
	caixa=objetos.vcaixote1.get_child(-1)
	var venda:=Pecas._fonte(Pecas.MOSTRUARIO)
	# A cozinha permanece inteira, com a moldura de cima aparecendo sob
	# o beiral. As ripas cobrem só a frente do tampo, com os pés livres.
	objetos.vmesa.get_node("Sombra").rx=23
	cobertura=_por(banca,_palha(),0,-6)
	_por(banca,Art.tex(Pecas.MOSTRUARIO),-2,28,Rect2i(38,101,46,8))
	# A mesma cesta que veio do pomar. A venda retira uma fruta por vez.
	cesta=Triagem.cesta_em(banca,laranjas)
	cesta.position=Vector2(1,13)
	# A borda da cesta fica fora do banco da loja. As duas unidades
	# permanecem inteiras nos 16 pixels do toque à esquerda.
	laranjas[0].position=Vector2(2,2)
	laranjas[1].position=Vector2(7,1)
	var vidro:=_pote(venda,Rect2i(40,39,10,11))
	pote=_por(banca,vidro,30,14)
	# Na porta da mercearia, o caixote da história de Almir continua
	# reconhecível. A safra e o que foi vendido aparecem só na vitrine.
	caixa.offset=Vector2(1,-8)
	# A caixa fica sobre as ripas. A sombra do móvel permanece no chão.
	var apoio:=preload("res://scripts/world/sombra.gd").new(15.0,3.0,0.18)
	apoio.name="PeDaBanca"
	apoio.position=Vector2(16,22)
	caixa.add_child(apoio)
	var mesa:=Art.tex("sprites/teo_int_mesa")
	var tampo:=_por(caixa,mesa,-1,9,Rect2i(0,0,33,8))
	tampo.show_behind_parent=true
	var frente:=_por(caixa,mesa,-1,17,Rect2i(0,21,33,6))
	frente.show_behind_parent=true
	placa=_por(caixa,Art.tex(Pecas.LOJA),5,14,Rect2i(18,81,17,8))
	for nome in PRODUTOS:
		var r:Rect2i=PRODUTOS[nome]
		var p:=_por(caixa,Art.tex("sprites/cultura_"+nome+"_3"),9-r.size.x/2,2-r.size.y,r)
		p.hide()
		produtos[nome]=p
	geleia=_por(caixa,vidro,15,-7)
	# Duas regiões da mesma folha PixelLab, separadas por 3 colunas vazias.
	# O balcão e a sombra acompanham a banca. A placa de preço fica livre.
	var cafe:=Art.tex("sprites/servico_cafe_mm49")
	pao=_por(banca,cafe,25,10,Rect2i(0,0,20,15))
	bilhete=_por(banca,cafe,24,10,Rect2i(23,0,23,15))
	pao.hide()
	bilhete.hide()
	# A haste ocupa exatamente o suporte da placa. O pano se projeta para
	# oeste sobre o caminho, sem acrescentar um obstáculo nem um serviço.
	if objetos.has("placa_povoado"):
		var marco:Node2D=objetos.placa_povoado
		placa_oeste=marco.get_child(-1)
		var eixo:=roundi(placa_oeste.position.x+placa_oeste.texture.get_width()*0.5)
		var tecido:=Art.tex("sprites/estandarte_colheita_mm49")
		# O pé opaco mede três pixels nas colunas 18 a 20 do original.
		estandarte=_por(marco,tecido,eixo-19,-tecido.get_height())
		brisa.montar(estandarte,false)
		marco.move_child(estandarte,placa_oeste.get_index())
		estandarte.hide()
	luz=PointLight2D.new()
	luz.texture=Luzes.textura()
	luz.texture_scale=0.9
	luz.position=objetos.vmesa.position+banca.position+Vector2(21,14)
	luz.color=Color(1,0.83,0.59)
	luz.enabled=false
	mundo.add_child(luz)
	atualizar(s,true)

func atualizar(s:Object,exterior:bool,dt:=0.0):
	if banca==null:
		return
	var perto:bool=exterior and absf(s.pos.x-50*16)<30*16 and s.pos.y<35*16
	var forca:=Luzes.intensidade(int(s.minute)) if perto else 0.0
	luz.enabled=forca>0
	if not perto:
		return
	luz.energy=0.48*forca
	var n:=Frutos.estoque(s)
	if estandarte!=null:
		estandarte.visible=n>0
		placa_oeste.visible=n==0
		if n>0:
			brisa.avancar(dt,s.clima)
			_ceder(estandarte,s.pos,estandarte.texture.get_width(),estandarte.texture.get_height())
	for i in laranjas.size():
		laranjas[i].visible=i<n
	cesta.visible=Frutos.estado(s)!="vendido"
	pote.visible=n==Frutos.LOTE
	placa.visible=not s.MemoriasLugar.pendente(s.prog.stats,"vcaixote1")
	var cafe_aberto:=Frutos.cafe_aberto(s)
	geleia.visible=Frutos.encomenda(s) and cafe_aberto
	pao.visible=geleia.visible
	bilhete.visible=cafe_aberto and not Frutos.encomenda(s)
	var em_alta:String=SAFRAS[s.estacao()]
	var quantidade:=0
	for nome in PRODUTOS:
		var qtd:int=s.mercado.get(nome,0)
		if qtd>quantidade:
			quantidade=qtd
			em_alta=nome
	if em_alta!=produto_exposto:
		for nome in produtos:
			produtos[nome].visible=nome==em_alta
		produto_exposto=em_alta
	_ceder(banca,s.pos,LARGURA,ALTURA)
	_ceder(caixa,s.pos,32,41)

func _ceder(p:Sprite2D,pe:Vector2,w:int,h:int):
	var delta:=pe-p.global_position
	p.modulate.a=0.36 if delta.x> -6 and delta.x<w+6 and delta.y>p.texture.get_height()-h and delta.y<p.texture.get_height() else 1.0
