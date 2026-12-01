extends SceneTree
## Diagnostic: godot --headless --path godot -s res://scripts/tests/ablation.gd
const S=preload("res://scripts/tests/scenarios.gd")
func _init():
	var cases={"base":{},"seca":{"rain":0.55},"semente17":{"seed":17}}
	for k in cases:
		var m=S.run(cases[k],6)
		print("SCN ",k," plantMin=",snappedf(m.plant_min,1)," series=",m.plant_series.slice(0,24)," rabbit=",m.rabbit_min,"..",m.rabbit_max," zeroDays=",m.rabbit_zero_days," fox=",m.fox_days," land=",m.max_land," fauna=",m.max_fauna," valid=",m.valid)
		print("    births=",m.births," kills=",m.kills," deaths=",m.deaths," imm=",m.immigrants," emi=",m.emigrants)
		print("    dep=",JSON.stringify(m.dependence)," bound=",JSON.stringify(m.boundaries))
	quit()
