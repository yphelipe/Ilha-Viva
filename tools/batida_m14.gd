extends "rota_broa.gd"
## Um dia e terreno iguais nos dois ensaios. Saldo e posição preparados.
## Mede só o uso da enxada, do comando até o fim da animação.
func rodar():
	var melhor:=OS.get_environment("ENXADA")=="oficina"
	var pessoa:=OS.get_environment("ROTA_AVATAR")
	var modo:="historia" if pessoa=="masculino" else "vida_livre"
	s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
	s.avatar=pessoa
	s.gold=340
	arquivo="user://batida.json"
	s.loc="oficina"
	s.minute=610
	s.pos=F._centro(Vector2i(12,5))
	s.facing="cima"
	if melhor:
		var p=s.previa_reforma("mel_enxada","oficina")
		assert(p.ok and p.preco==340 and s.pagar_reforma(p,"oficina",s.salvar.bind(arquivo)).ok)
	s.dormir(false)
	if melhor:
		s.loc="oficina"
		s.minute=610
		s.pos=F._centro(Vector2i(12,5))
		s.facing="cima"
		assert(s.comprar_servico("retirar_enxada","oficina").ok and s.gold==0)
	s.loc="fazenda"
	s.minute=630
	s.pos=F._centro(Vector2i(9,14))
	s.facing="cima"
	assert(s.salvar(arquivo))
	await continuar_slot()
	await create_timer(0.55).timeout
	var antes:int=s.energy
	var total:=0
	var impactos:=[]
	for x in [9,10,11]:
		if x>9:await trecho(Vector2i(x,14))
		await mirar()
		m._selecionar_ferramenta(F.Defs.TOOLS.find("enxada"))
		await quadros(3)
		var c:=Vector2i(x,13)
		assert(s.alvo()==c and s.contexto().tipo=="lavrar" and s.contexto().ok)
		var golpe:=0
		acao()
		for i in range(1,121):
			m._process(1.0/60.0)
			total+=1
			if not golpe and s.soil.get(c,{}).get("lavrado",false):
				golpe=i
				impactos.append(i)
			if golpe and not m.world.acao_ativa() and m.acao_bloqueio<=0:break
		assert(golpe>0 and golpe<120 and not m.world.acao_ativa())
		m._selecionar_ferramenta(F.Defs.TOOLS.find("mao"))
		await quadros(5)
	reabrir()
	assert(antes-s.energy==(9 if melhor else 12) and impactos.size()==3)
	print("M14_TEMPO ",modo," oficina=",melhor," gasto=",antes-s.energy," quadros_60hz=",total," contato=",impactos)
	await encerrar()
	quit()
