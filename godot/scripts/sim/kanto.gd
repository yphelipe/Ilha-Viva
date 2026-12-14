extends RefCounted
## Percurso no varal. A porta e a frente de retirada nunca entram na rota.
const Pegada=preload("res://scripts/sim/pegada.gd")
const ESQ:=232.0
const DIR:=280.0
var pos:=Vector2(ESQ,110)
var alvo:=DIR
var espera:=1.0
var distancia:=0.0
var andando:=false

func iniciar(jogador:Vector2):
	# Em saves com o jogador no varal, recomeçar na ponta desocupada.
	pos.x=DIR if absf(jogador.x-ESQ)<10 else ESQ
	inverter()
	distancia=0
	andando=false

func inverter():
	alvo=ESQ if pos.x==DIR else DIR
	espera=1.5

func andar(jogador:Vector2,dt:float):
	andando=false
	if espera>0:
		espera-=dt
		return
	var proxima:=Vector2(move_toward(pos.x,alvo,dt*20.0),pos.y)
	if Pegada.humano(proxima).intersects(Pegada.humano(jogador)):
		alvo=ESQ if alvo==DIR else DIR
		espera=0.6
		return
	distancia+=absf(proxima.x-pos.x)
	pos=proxima
	andando=true
	if pos.x==alvo: inverter()
