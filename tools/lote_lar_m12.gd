extends SceneTree
## Transações de fronteira isoladas. A partida real usa a colheita de safras_m12.
const F=preload("res://scripts/sim/farm_sim.gd")
const LIMITE=F.EstoqueTx.MAX_PILHA

func _init():
	for modo in ["historia","vida_livre"]:
		var s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		s.loc="casa"
		s.pos=F._centro(Vector2i(17,5))
		s.facing="cima"
		s.inv.nabo=5
		s.inv.milho=6
		s.selecionados={"inv":{"nabo":{"selecionado":3},"milho":{"selecionado":4}}}
		s.despensa.nabo=LIMITE-3
		var lote={"nabo":3,"milho":6}
		assert(not s.guardar_horta(lote))
		s.prog.melhorias.casa=3
		assert(s.lote_da_horta()==lote)
		assert(not s.guardar_horta({"nabo":5}))
		s.inv.milho+=1
		assert(not s.guardar_horta(lote))
		assert(s.inv.nabo==5 and s.inv.milho==7 and s.despensa.nabo==LIMITE-3)
		s.inv.milho-=1
		var saldo:int=s.gold
		assert(s.guardar_horta(lote) and not s.guardar_horta(lote))
		assert(s.gold==saldo and s.inv.nabo==2 and s.inv.semente_nabo==12 and s.inv.milho==0)
		assert(s.despensa=={"nabo":LIMITE,"milho":6})
		assert(s.selecionados_em("despensa","milho")==4 and s.selecionados_em("inv","nabo")==2)
		assert(s.selecionados_em("despensa","nabo")==1 and s.lote_da_horta().is_empty())
		s.pos=F._centro(Vector2i(13,7))
		s.facing="baixo"
		assert(s.transferir_despensa("milho",6,false).ok)
		assert(s.inv.milho==6 and s.selecionados_em("inv","milho")==4)
		assert(s.lote_da_horta().is_empty() and not s.guardar_horta({"milho":6}))
		print("M12_LOTE_OK ",modo)
	quit()
