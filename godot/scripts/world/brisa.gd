extends RefCounted
## Recortes nativos do mesmo PNG, todos filhos do ponto de apoio.
## A cena conserva o plano Y, a oclusão e a ordem dos objetos originais.
var partes:Array[Sprite2D]=[]
var fase:=0.0
var _rede:=false
const RITMO:={"sol":1.65,"nublado":2.15,"chuva":3.20,"neve":1.25}

func _parte(raiz:Sprite2D,r:Rect2i,solta:=true):
	var p:=Sprite2D.new()
	p.texture=raiz.texture
	p.centered=false
	p.region_enabled=true
	p.region_rect=r
	p.position=r.position
	raiz.add_child(p)
	if solta:
		partes.append(p)

func montar(p:Sprite2D,rede:bool):
	partes.clear()
	_rede=rede
	p.region_enabled=true
	if rede:
		# Nós e cabo no alto. A malha carrega os pesos, que atrasam
		# ligeiramente em relação ao tecido e balançam por conta própria.
		p.region_rect=Rect2(0,0,43,12)
		_parte(p,Rect2i(0,12,43,12))
		_parte(p,Rect2i(10,24,22,3))
		_parte(p,Rect2i(6,24,4,4))
		_parte(p,Rect2i(12,27,4,4))
		_parte(p,Rect2i(19,27,5,6))
		_parte(p,Rect2i(27,27,4,4))
		_parte(p,Rect2i(32,24,5,4))
	else:
		# A barra horizontal e a haste ficam imóveis. O desenho central
		# do pano acompanha inteiro a primeira dobra.
		p.region_rect=Rect2(0,0,21,6)
		_parte(p,Rect2i(18,6,3,28),false)
		_parte(p,Rect2i(0,6,18,11))
		_parte(p,Rect2i(0,17,18,4))
		_parte(p,Rect2i(0,21,18,4))
	_posicionar()

func avancar(dt:float,clima:String):
	if dt<=0.0 or partes.is_empty():
		return
	# A fase só avança enquanto o local e o objeto estão ativos.
	fase=fposmod(fase+dt*float(RITMO.get(clima,1.65)),TAU*4.0)
	_posicionar()

func _posicionar():
	# Pulso mais longo a cada quatro oscilações. Deslocamento inteiro,
	# sem interpolar o contorno e sem apartar as linhas da amarra.
	var forca:=0.81+0.19*sin(fase*0.75)
	for i in partes.size():
		var p:=partes[i]
		var atraso:=0.0
		var amplitude:=0.90
		if _rede:
			if i==1:
				atraso=0.10
			elif i>=2:
				atraso=0.32+0.075*(i-2)
				amplitude=1.15
		else:
			atraso=i*0.16
			amplitude=[0.85,1.12,1.95][i]
		var dx:=0 if fase==0.0 else roundi(forca*amplitude*sin(fase-atraso))
		p.position.x=p.region_rect.position.x+dx
