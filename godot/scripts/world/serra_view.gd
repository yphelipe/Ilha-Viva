extends RefCounted
## Voo e sinais acompanham o estado salvo. A simulação não depende de FPS.
const Art=preload("res://scripts/art.gd")
const N=preload("res://scripts/sim/rotas_natureza.gd")
var abelhas:Array[Sprite2D]=[]
var favos:Array[Sprite2D]=[]
var filtro:Sprite2D
var pote:Sprite2D
var tempo:=0.0
var maquinas:Array[Sprite2D]=[]

static func por(no:Node2D,id:String,x:int,y:int,sombra:=false)->Sprite2D:
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/oficio_serra_"+id)
	sp.centered=false
	sp.offset=Vector2(-sp.texture.get_width()/2,-sp.texture.get_height())
	sp.position=Vector2(x,y)
	if sombra:
		var pe:=preload("res://scripts/world/sombra.gd").new(sp.texture.get_width()*0.48,4,0.32)
		pe.position.y=-2
		sp.add_child(pe)
	no.add_child(sp)
	return sp

func montar(w:Object):
	por(w.terreno,"paliques",1440,270)
	for xy in [Vector2i(1390,175),Vector2i(1614,140),Vector2i(1381,237)]:
		por(w.mundo,"urze",xy.x,xy.y,true)
	for x in [1424,1488]:
		abelhas.append(por(w.mundo,"abelha",x,196))
		favos.append(por(w.mundo,"favo",x-12,182))

func sala()->Image:
	var kit=preload("res://scripts/world/oficios_art.gd").new()
	kit.ambiente="serra"
	var a:=Image.create(256,176,false,Image.FORMAT_RGBA8)
	var piso:Image=kit.carregar("piso")
	var parede:Image=kit.carregar("parede")
	var viga:Image=kit.carregar("viga")
	var travessa:=viga.duplicate() as Image
	travessa.rotate_90(CLOCKWISE)
	for r in [Rect2i(16,48,112,112),Rect2i(144,80,96,64)]:
		kit.pavimentar(a,piso,r,Vector2i(2,2),Vector2i(62,54))
		kit.pavimentar(a,parede,Rect2i(r.position.x,r.position.y-46,r.size.x,46),Vector2i(3,0),Vector2i(76,46))
		for lado in [r.position.x-11,r.end.x-2]:
			kit.pavimentar(a,viga,Rect2i(lado,r.position.y-42,10,r.size.y+42),Vector2i(2,15),Vector2i(10,21))
			kit.por(a,"viga",lado+5,r.position.y+1)
		kit.pavimentar(a,travessa,Rect2i(r.position.x-10,r.end.y,r.size.x+20,7),Vector2i(6,3),Vector2i(23,7))
	for c in [Vector2i(42,43),Vector2i(104,43),Vector2i(165,76)]:
		kit.por(a,"caixilho",c.x,c.y)
	kit.pavimentar(a,piso,Rect2i(126,112,20,16))
	kit.pavimentar(a,piso,Rect2i(64,160,16,16))
	for x in [56,80]:
		kit.pavimentar(a,viga,Rect2i(x,156,8,18),Vector2i(2,9),Vector2i(8,18))
	kit.ambiente="encosta"
	kit.por(a,"quadros",73,40)
	kit.por(a,"prateleira",208,68)
	kit.por(a,"cera",219,101)
	return a

func instalar(mundo:Node2D)->Array:
	maquinas=[por(mundo,"extrator",72,96,true),por(mundo,"estante",200,96,true)]
	filtro=por(maquinas[0],"favo",9,-32)
	pote=por(maquinas[1],"pote",18,-19)
	return maquinas

func atualizar(s:Object,dt:float):
	if s.loc=="apiario" and is_instance_valid(pote):
		var etapa:=N.Broa.estado(s,N.FILTRO)
		filtro.visible=etapa==1
		pote.visible=etapa==2
		for sp in maquinas:
			var d:Vector2=sp.position-s.pos
			sp.modulate.a=0.40 if d.y>0 and d.y<54 and absf(d.x)<26 else 1.0
	if s.loc!="fazenda" or abelhas.is_empty(): return
	tempo=fmod(tempo+dt,TAU*10.0)
	for i in 2:
		var fase:=N.fase(s,i)
		favos[i].visible=fase==2
		var perto:Vector2=favos[i].position-s.pos
		favos[i].modulate.a=0.34 if perto.y>0 and perto.y<32 and absf(perto.x)<20 else 1.0
		var t:=tempo*2.0+i*1.8
		var sp:=abelhas[i]
		sp.visible=fase==1 and s.clima!="chuva" and s.minute<1080
		sp.flip_h=cos(t)>0
		sp.position=Vector2(round(1424+64*i+sin(t)*20),193)
		sp.offset.y=-33+round(sin(t*2)*6+sin(t*8))
