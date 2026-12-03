extends SceneTree
## M18 lote 3: dia de feira no mercado comunitário (+10% só na feira, só no dia 6 do ciclo de 7; sem alterar o caminho padrão de venda).
const Campaign=preload("res://scripts/sim/campaign.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var fails: int=0
func check(ok: bool,msg: String) -> void:
	if not ok:
		fails+=1
		push_error("FALHA: "+msg)

func _init() -> void:
	check(Campaign.feira_dia(6) and Campaign.feira_dia(13) and not Campaign.feira_dia(7) and not Campaign.feira_dia(0),"feira a cada 7 dias (dia 6 do ciclo)")
	check(absf(Campaign.FEIRA_BONUS-0.10)<1e-9,"bônus de 10%")
	var res: Array=[]
	for cenario in [[6,true],[6,false],[5,true]]:
		var sim=S.make({"profile":"campaign","coop":{"x":915.0,"y":315.0},"delivery":{"x":735.0,"y":438.0}})
		var st: Dictionary=sim.state
		st.farm.world.day=int(cenario[0])
		var c: Dictionary=sim.camp()
		Campaign.ensure_market(c)
		Campaign._add_lot(c,"ovo",10.0,0.1,0.01,"farm")
		var m0: int=int(c.money)
		var r: Dictionary=sim.sell("ovo",10.0,"t_%d_%s" % [int(cenario[0]),str(cenario[1])],bool(cenario[1]))
		check(bool(r.ok),"venda ok %s" % str(cenario))
		res.append(int(c.money)-m0)
	check(res[0]>res[1],"na feira (dia 6, no mercado) paga mais que fora dela: %d > %d" % [res[0],res[1]])
	check(res[1]==res[2],"fora da feira o preço é o padrão com ou sem o parâmetro: %d == %d" % [res[1],res[2]])
	check(absf(float(res[0])/float(res[1])-1.10)<0.06,"o bônus é ~10%% (%.3f)" % (float(res[0])/float(res[1])))
	if fails==0:
		print("M18_FEIRA_OK")
	quit(0 if fails==0 else 1)
