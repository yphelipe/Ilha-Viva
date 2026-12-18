extends RefCounted
## Mesma malha de 16 px da planta. A costura passa pelos pisos das
## passagens, incluindo o limiar da rua. Nada é ampliado para caber.
const Art=preload("res://scripts/art.gd")
const Sombra=preload("res://scripts/world/sombra.gd")
const R=preload("res://scripts/sim/rota_mudas.gd")
const SALAS=R.SALAS
var maquinas:Dictionary={}
var bandeja:Sprite2D
var enraizada:Sprite2D
var pesagem:Sprite2D
var aguardando:Sprite2D
var carga:Sprite2D

func sala(d:Dictionary,loc:String)->Image:
	var vidro:=loc=="estufim"
	var kit=preload("res://scripts/world/oficios_art.gd").new()
	kit.ambiente="rota"
	var a:=Image.create(d.w*16,d.h*16,false,Image.FORMAT_RGBA8)
	var piso:Image=kit.carregar("conves" if vidro else "piso")
	if not vidro:
		# Comprimir só as luzes e juntas da pedra, no cache desta sala.
		piso=piso.duplicate()
		var argila:=Color("886958")
		for y in piso.get_height():
			for x in piso.get_width():
				var c:=piso.get_pixel(x,y)
				var pedra:=c.lerp(argila,0.71)
				pedra.a=c.a
				piso.set_pixel(x,y,pedra)
	var parede:Image=kit.carregar("parede" if vidro else "lambril")
	var nome:="caixilho" if vidro else "pilar"
	var viga:Image=kit.carregar(nome)
	var lintel:=viga.duplicate() as Image
	lintel.rotate_90(CLOCKWISE)
	var ox:=6 if vidro else 1
	for ala in d.alas.values():
		var r:=Rect2i(ala[0]*16,ala[1]*16,(ala[2]-ala[0]+1)*16,(ala[3]-ala[1]+1)*16)
		kit.pavimentar(a,piso,r)
		kit.pavimentar(a,parede,Rect2i(r.position.x,r.position.y-46,r.size.x,46),Vector2i(1,1),Vector2i(78,46))
		for x in [r.position.x-9,r.end.x]:
			kit.pavimentar(a,viga,Rect2i(x,r.position.y-44,9,r.size.y+44),Vector2i(ox,12),Vector2i(8,19))
			kit.por(a,nome,x+4,r.position.y+2)
		for y in [r.position.y-48,r.end.y]:
			kit.pavimentar(a,lintel,Rect2i(r.position.x-8,y,r.size.x+16,7),Vector2i(9,ox),Vector2i(22,7))
		if not vidro:
			kit.por(a,"claraboia",r.get_center().x,r.position.y-8)
	var faixa:=Rect2i(174,112,20,32) if vidro else Rect2i(142,128,20,16)
	kit.pavimentar(a,piso,faixa)
	var soleira:=Vector2i(d.saida[0][0],d.saida[0][1])*16
	kit.pavimentar(a,piso,Rect2i(soleira,Vector2i(16,16)))
	for x in [soleira.x-8,soleira.x+16]:
		kit.pavimentar(a,viga,Rect2i(x,soleira.y-4,8,19),Vector2i(ox,9),Vector2i(8,19))
	if vidro:
		kit.por(a,"brotos",133,80)

	else:
		kit.por(a,"cestos",42,48)

	return a

func por(pai:Node2D,id:String,x:int,y:int,apoio:=false)->Sprite2D:
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/oficio_rota_"+id)
	sp.centered=false
	sp.offset=Vector2(-sp.texture.get_width()/2,-sp.texture.get_height())
	sp.position=Vector2(x,y)
	if apoio:
		var sombra:=Sombra.new(sp.texture.get_width()*0.52,4,0.32)
		sombra.position.y=-1
		sp.add_child(sombra)
	pai.add_child(sp)
	return sp

func instalar(mundo:Node2D,loc:String)->Array:
	if loc=="estufim":
		var mesa:=por(mundo,"bancada",72,112,true)
		maquinas[loc]=[mesa,por(mundo,"regador",222,96,true)]
		bandeja=por(mesa,"brotos",-8,-19)
		enraizada=por(mesa,"muda",-14,-24)
	else:
		var balanca:=por(mundo,"balanca",88,80,true)
		var caixa:=por(mundo,"volume",248,128,true)
		maquinas[loc]=[balanca,caixa]
		pesagem=por(balanca,"muda",-16,-11)
		aguardando=por(caixa,"muda",14,-30)
		carga=por(caixa,"remessa",0,-28)
	return maquinas[loc]

func atualizar(s:Object):
	if s.loc=="fazenda":
		var lote:Dictionary=s.prog.stats
		if is_instance_valid(vaso_rua):
			vaso_rua.visible=lote.has(R.REGA) and lote[R.REGA]<s.day
			mudas_rua.visible=lote.has(R.CORTE) and not vaso_rua.visible
		if is_instance_valid(pedido_rua):
			pedido_rua.visible=lote.has(R.PESO)
		return
	if not maquinas.has(s.loc): return
	for sp in maquinas[s.loc]:
		var dif:Vector2=sp.position-s.pos
		sp.modulate.a=0.4 if dif.y>0 and dif.y<65 and absf(dif.x)<26 else 1.0
	var st:Dictionary=s.prog.stats
	if s.loc=="estufim":
		enraizada.visible=st.has(R.REGA) and st[R.REGA]<s.day
		bandeja.visible=st.has(R.CORTE) and not enraizada.visible
	else:
		pesagem.visible=st.has(R.PESO)
		aguardando.visible=pesagem.visible
		carga.visible=st.get(R.ENVIO,0)==s.day

func margens(chao:Node2D,material:Material):
	# Só vegetação rasteira nas orlas. As copas sólidas são as do layout.
	var locais:={
		"junco":[[416,911],[557,929],[388,875],[411,941],[538,901]],
		"manjelica":[[839,285],[991,289],[1052,342],[820,354],[1126,310]],
		"samambaia":[[1264,264],[1388,264],[1476,293],[1639,227],[1564,191],[1684,264]]}
	for k in locais:
		for par in locais[k]:
			var sp:=por(chao,k,par[0],par[1])
			sp.flip_h=par[0]%3==0
			sp.material=material

# Mesa e balcão continuam dentro. As janelas mostram o lote existente.
var vaso_rua:Sprite2D
var mudas_rua:Sprite2D
var pedido_rua:Sprite2D

func fachada(sp:Sprite2D,id:String):
	if id=="entreposto":
		# Mansarda centrada sobre o vão, sem furar a cumeeira.
		por(sp,"claraboia",54,35)
		pedido_rua=por(sp,"muda",77,64,true)
	else:
		mudas_rua=por(sp,"brotos",24,79,true)
		vaso_rua=por(sp,"muda",24,77,true)
