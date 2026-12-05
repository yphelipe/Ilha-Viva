extends SceneTree
const Enc=preload("res://scripts/sim/encomendas.gd")

func fixture() -> Dictionary:
	return {"farm":{"world":{"day":100},"campaign":{"money":500,"inv":{"queijo_fresco":{"qty":2.0,"C":0.1,"N":0.01,"origin":"market"}},"fin":{"income":0,"log":[]},"counters":{"soldC":0.0,"soldN":0.0}}},"moradores":{"res":{"helena":{"rel_player":{"value":10,"last_gain_day":-99}}},"enc":{"abertas":{"helena":{"item":"queijo_fresco","qtd":2.0,"limite":100}},"folga":{},"entregues":0}}}

func _init() -> void:
	var late: Dictionary=fixture()
	var before: PackedByteArray=var_to_bytes(late)
	var denied: Dictionary=Enc.deliver(late,"helena",101,4)
	var timely: Dictionary=fixture()
	var delivered: Dictionary=Enc.deliver(timely,"helena",100,4)
	var evidence: Dictionary={"expired_accepted":bool(denied.ok),"expired_state_changed":before!=var_to_bytes(late),"deadline_accepted":bool(delivered.ok),"paid":delivered.get("total",0),"log_entries":timely.farm.campaign.fin.log.size()}
	print("PF36_ENCOMENDAS_REPRO ",JSON.stringify(evidence))
	quit(1 if evidence.expired_accepted or evidence.expired_state_changed or not evidence.deadline_accepted or int(evidence.log_entries)!=1 else 0)
