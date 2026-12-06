extends SceneTree
const S=preload("res://scripts/tests/scenarios.gd")
const F=preload("res://scripts/sim/fauna_eco.gd")
const Care=preload("res://scripts/sim/poultry_care.gd")
const W=preload("res://scripts/sim/world_sim.gd")
func _init():
 var w=S.make({"profile":"campaign"})
 # Spatial unit fixture, not a claimed gameplay journey: repair state is set
 # explicitly; ration goes through purchase, delivery and trough transaction.
 w.camp().structures.galinheiro.state="reparado"
 var bought=w.buy("racao",1.0,"daily-loop-probe")
 w.advance(1440.0-float(w.state.minute))
 var delivery=w.collect_delivered()
 var filled=w.fill_trough(1.0)
 var point=Care.feeding_point(w.camp())
 var bird=F.spawn_hen(w.state.fauna,point.x,point.y)
 var result={"scope":"isolated daily-feeding budget fixture, no autonomous journey claim","bought":bought.ok,"collected":delivery.ok,"filled":filled.ok,"position":str(point),"initial_valid":w.validate(),"minute_before":w.state.minute,"reserve_before":bird.reserve.duplicate(),"fed_before":bird.fedToday,"trough_before":w.camp().trough.duplicate(),"ledger_purchased_before":w.state.fauna.ledger.purchasedC,"target_before":F.intake_target(bird),"dose_minutes":F.FEED_MINUTES/3.0}
 F.daily(w.state.fauna,w.state.farm,w.day(),w.climate(),false)
 result.minute_after=w.state.minute
 result.reserve_after=bird.reserve.duplicate()
 result.fed_after=bird.fedToday
 result.trough_after=w.camp().trough.duplicate()
 result.purchased_consumed=w.state.fauna.ledger.purchasedC-result.ledger_purchased_before
 result.fauna_balance=F.report(w.state.fauna)
 result.final_valid=w.validate()
 print("PF38_DAILY_LOOP_PROBE ",JSON.stringify(result))
 quit()
