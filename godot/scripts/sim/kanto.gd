extends RefCounted
## Caminho de trabalho entre dois postos de uma sala. A porta e a frente de retirada nunca entram na rota.
const Pegada=preload("res://scripts/sim/pegada.gd")
var esquerda:float
var direita:float
var pos:Vector2
var alvo:float
var pausa_esq:=1.5
var pausa_dir:=1.5
var espera:=1.0
var distancia:=0.0
var andando:=false

func _init(de:=232.0,ate:=280.0):
	esquerda=de
	direita=ate
	pos=Vector2(de,110)
	alvo=ate

func iniciar(jogador:Vector2):
	# Em saves com o jogador no varal, recomeçar na ponta desocupada.
	pos.x=direita if absf(jogador.x-esquerda)<10 else esquerda
	inverter()
	distancia=0
	andando=false

func inverter():
	alvo=esquerda if pos.x==direita else direita
	espera=pausa_esq if pos.x==esquerda else pausa_dir

func andar(jogador:Vector2,dt:float):
	andando=false
	if espera>0:
		espera-=dt
		return
	var proxima:=Vector2(move_toward(pos.x,alvo,dt*20.0),pos.y)
	if Pegada.humano(proxima).intersects(Pegada.humano(jogador)):
		alvo=esquerda if alvo==direita else direita
		espera=0.6
		return
	distancia+=absf(proxima.x-pos.x)
	pos=proxima
	andando=true
	if pos.x==alvo: inverter()
