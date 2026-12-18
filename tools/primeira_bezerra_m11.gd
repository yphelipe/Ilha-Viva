extends "primeira_cria_m11.gd"
## Iniciar com as cópias do dia 72, como na prova de aves. Só controles de jogo.
const Ber=preload("res://scripts/sim/bercario.gd")
func berco(rot:String):
	await abrir_carta()
	await escolher("aba_aves")
	await escolher("abrir_gado")
	var b:Button=m.find_child("bercario",true,false)
	assert(b!=null and b.text==rot)
	await registrar("%s_bercario_%d"%[avatar,s.day])
	var p:=b.get_global_rect().get_center()
	tocar(p)
	tocar(p)
	await process_frame
	await process_frame
	assert(m.find_child("bercario",true,false)==null)
	await registrar("%s_depois_%d"%[avatar,s.day])
	await escolher("fechar")
	assert(not m.pausado)
func perto():
	await ate(Vector2i(68,20))
	var z:Dictionary=s.rebanho.donos[0]
	assert(z.ativo)
	if s.zebu_no_alvo()!=0:
		var origem:Vector2=m.touch.centro_direcional()
		dedo(origem,true)
		for i in 90:
			var e:=InputEventScreenDrag.new()
			e.position=origem+s.pos.direction_to(z.pos)*48
			root.push_input(e,true)
			await pulso()
			if s.zebu_no_alvo()==0: break
		dedo(origem,false)
	assert(s.zebu_no_alvo()==0,str([s.day,s.pos,z.pos,s.contexto()]))
func rodar():
	assert(avatar in ["feminino","masculino"])
	root.size=Vector2i(585,270)
	await process_frame
	seed(1912)
	await carregar("casa","casa")
	await ferramenta("mao")
	await sair()
	await loja("mercearia",LUCIA,Vector2i(7,8),481)
	assert(s.contexto().tipo=="catalogo" and s.inv.racao==0)
	tocar(m.touch.rect_a.get_center())
	await process_frame
	for i in 7: await item("racao")
	assert(s.gold==84 and s.inv.racao==42,str([s.gold,s.inv]))
	await rua("mercearia",LUCIA)
	for d in 19:
		if s.loc=="casa":await sair()
		await perto()
		print("MANEJO ",s.day," ",s.hora_texto()," ",s.clima," ",s.pos," ",s.contexto().tipo)
		if s.contexto().tipo=="ordenhar_zebu":await botao_a("ordenhar_zebu")
		if s.contexto().tipo=="alimentar_zebu":await botao_a("alimentar_zebu")
		await botao_a("escovar_zebu")
		assert(s.gado[0].carinho==s.day and s.gado[0].afeto==mini(10,d+1))
		if d==7:
			await berco("Iniciar criação")
			assert(s.previa_animal("zebu").vagas==0)
		if d>=14:
			var tinha:=int(s.inv.leite)
			await berco("Dar 1 leite")
			assert(s.inv.leite==tinha-1 and s.prog.stats[Ber.LEITE]==d-13)
		print("DIA ",s.day," afeto=",s.gado[0].afeto," racao=",s.inv.racao," leite=",s.inv.get("leite",0)," ",Ber.ficha(s).texto)
		if d in [7,13,14,18]:
			var estado:=[s.gado,Ber.ficha(s),s.inv].duplicate(true)
			await recarregar(false)
			assert(estado==[s.gado,Ber.ficha(s),s.inv])
		await noite()
	assert(s.day==91 and s.gado.size()==2 and s.prog.stats[Ber.ADULTA]==s.day)
	assert(s.gold==84 and s.inv.racao==6 and s.inv.leite==24)
	await recarregar(true)
	assert(s.gado.size()==2 and s.gado[0].id!=s.gado[1].id and s.previa_animal("zebu").vagas==0)
	await sair()
	await ate(Vector2i(68,20))
	assert(s.rebanho.donos[0].ativo and s.rebanho.donos[1].ativo)
	await registrar(avatar+"_adultas")
	print("BEZERRA_OK ",avatar," dia=",s.day," recargas=",recargas," adultas=",s.gado.size()," saldo=",s.gold," racao=",s.inv.racao," leite=",s.inv.leite," toques=",toques)
	await preload("encerrar_m08.gd").liberar(m)
	quit()
