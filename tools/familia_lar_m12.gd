extends "lar_m12.gd"
## Fixture independente das carreiras econômicas de lar_m12. Mesma história
## de convivência do ensaio MM32, aqui no nível máximo da casa.
const Lar := Farm.Lar
const Laco := Farm.Encontros

func rodar():
	root.size=Vector2i(585,270)
	await process_frame
	await criar()
	await ferramenta("mao")
	await cama()
	s.day=11
	s.prog.melhorias.casa=3
	for i in Laco.PASSOS.size():
		s.prog.stats[Laco.PASSOS[i]]=[1,2,3,10][i]
	s.prog.stats[Laco.DIA]=10
	assert(not Lar.propor(s,"morar").is_empty())
	await noite()
	await recarregar(true)
	assert(s.vizinhos.em_casal and s.vizinhos.residente("casa").get("id")=="teo")
	await cama()
	assert(s.contexto().tipo=="dormir")
	var origem:Vector2=m.touch.centro_direcional()
	dedo(origem,true)
	var gesto:=InputEventScreenDrag.new()
	gesto.position=origem+Vector2.LEFT*48
	root.push_input(gesto,true)
	await pulso()
	dedo(origem,false)
	await passar(2)
	assert(s.contexto().rotulo=="Mesa da família")
	tocar(m.touch.rect_a.get_center())
	await process_frame
	await process_frame
	assert(m.pausado)
	await escolher("fechar")
	for c in [Vector2i(6,6),Vector2i(6,7),Vector2i(12,7),Vector2i(12,6)]:
		await cruzar_ala(c)
	await frente()
	assert(s.contexto().tipo=="cozinhar")
	await cruzar_ala(Vector2i(18,6))
	await cruzar_ala(Vector2i(18,5))
	await frente()
	assert(s.contexto().tipo=="despensa")
	await registrar("familia")
	await recarregar(false)
	assert(s.vizinhos.em_casal and s.celula()==Vector2i(18,5))
	# Simular relógio por amostras, acompanhar cada passo de Teo.
	var v=s.vizinhos
	for hora in [395,480,730,1150,1250,1300]:
		s.minute=hora
		for i in 900:
			v.tick(0.08,hora,"sol",0,[],{},s.day)
			v.tick_residencias(0.08,hora,s.loc,[s.celula()])
			var r:Dictionary=v.residente("casa")
			if not r.is_empty():
				assert(not v.presente("teo") and v._livre_sala("casa",r.pos,[s.celula()]))
				assert(not s.lay.sala_saida(r.cell) and not s._pe_livre(r.pos))
			if i>80 and not v.andando("teo") and (not r.is_empty() or v.presente("teo")):
				break
		assert(v.presente("teo")==(hora in [480,730]))
		print("M12_TEO ",hora," ",v.residente("casa").get("cell",v.celula("teo")))
	for c in [Vector2i(18,7),Vector2i(10,7),Vector2i(8,7),Vector2i(8,10)]:
		await cruzar_ala(c)
	await sair()
	await andar(Vector2i(7,7),"casa",s.lay.portal_sala("casa").entrada)
	await sair()
	print("M12_FAMILIA_OK ",avatar," ",controle," horas=6 recargas=",recargas)
	await preload("encerrar_m08.gd").liberar(m,true)
	quit()
