extends SceneTree
## Calendário agrícola completo. A compra no balcão e a entrega da estrada
## caem em manhãs diferentes, inclusive no último dia do ano.
const F=preload("res://scripts/sim/farm_sim.gd")

func _initialize():
	var n:=0
	for modo in ["historia","vida_livre"]:
		var s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		for dia in range(1,113):
			s.day=dia
			for cultura in F.Defs.CROPS.values():
				for hoje in [true,false]:
					var inicio:int=dia if hoje else dia+1
					var safra:int=inicio+cultura.dias
					var valido:bool=s.estacao(inicio) in cultura.estacoes
					var viavel:bool=valido and s.estacao(safra) in cultura.estacoes
					var lote=s.lote_sementes(cultura.semente_item,hoje)
					assert(lote.inicio==inicio)
					assert((lote.estado=="fora_epoca")==not valido)
					assert((lote.estado=="seguro")==viavel)
					assert((lote.estado=="risco_estacao")==(valido and not viavel))
					if viavel:
						assert(lote.safra.ends_with("%s %d"%[F.Defs.ESTACOES[s.estacao(safra)],s.dia_da_estacao(safra)]))
					n+=1
		assert(s.lote_sementes("racao",true).is_empty())
		s.day=80
		assert(s.janela_semente("semente_nabo",true)=={"inicio":"Outono 24","fim":"Outono 24","colheita":"Outono 28","dias":4})
		assert(s.janela_semente("semente_nabo",false)=={"inicio":"Primavera 1","fim":"Outono 24","colheita":"Primavera 5","dias":4})
		s.day=52
		assert(s.janela_semente("semente_milho",true).inicio=="Primavera 1")
		assert(s.janela_semente("semente_tomate",true).colheita=="Outono 2")
		s.day=1
		s.loc="fazenda"
		s.pos=F._centro(Vector2i(31,10))
		s.facing="baixo"
		s.prog.stats.vara_entregue=1
		for i in range(3):
			s.tool_idx=F.Defs.TOOLS.find("mao")
			s.lagoa_estoque={"carpa":0.8 if i==2 else 0.0,"truta":0.0,"bagre":0.0}
			s.pescas_hoje=s.prog.limite_pesca() if i==0 else 0
			var antes=s.para_dict().duplicate(true)
			var r=s.usar()
			assert(not r.ok and r.motivo==("lagoa_quieta" if not i else "lagoa_vazia"),str([i,modo,r,s.contexto()]))
			var dica=s.descanso_pesca("lagoa")
			assert(dica.contains(["Cota","Sem peixes","1 amanhã"][i]) and s.para_dict()==antes)
			s.dormir(false)
			assert(s.lagoa_pescavel()==int(i==2))
			s.loc="fazenda"
			s.pos=F._centro(Vector2i(31,10))
			s.facing="baixo"
	print("M16_CALENDARIO_OK lotes=",n," margens=6")
	quit()
