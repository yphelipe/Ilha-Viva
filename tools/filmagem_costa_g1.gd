extends "rota_costa_mm60.gd"
## Carreira completa da suíte MM60. Registrar a ida à Vigia pelo bosque
## e o atendimento depois de aberta. Dias distintos, 20 quadros/s.
var quadro:=0

func capturar():
	m._process(0.05)
	assert(s._pe_livre(s.pos) and m.hud.visible and not m.pausado)
	await gravar("g1_%04d"%quadro)
	quadro+=1

func trecho(fim:Vector2i,travessia:="") -> void:
	if fim!=Vector2i(112,52) or s.day not in [1,4]:
		await super.trecho(fim,travessia)
		return
	assert(not saida.is_empty() and s.loc=="fazenda")
	assert(s.celula()==(Vector2i(112,67) if s.day==1 else Vector2i(114,58)))
	m.trajeto.planejar(s,fim)
	assert(not m.trajeto.pontos.is_empty())
	for i in 220:
		if m.trajeto.pontos.is_empty(): break
		var antes:Vector2=s.pos
		await capturar()
		assert(antes.distance_to(s.pos)<=3.501)
	assert(s.celula()==fim)
	s.facing="cima"
	for i in 10:
		await capturar()

func atender(tipo:String) -> void:
	await super.atender(tipo)
	if tipo in [V.INICIO,V.PAUSA]:
		for i in 36:
			await capturar()
		print("FILME_G1 ",tipo," ",quadro)
