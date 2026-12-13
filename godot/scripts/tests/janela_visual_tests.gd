extends SceneTree
const Sim = preload("res://scripts/sim/farm_sim.gd")
const J = preload("res://scripts/sim/janela.gd")
const W = preload("res://scripts/world/world_view.gd")
func _ocupar(s:Object,i:int,n:int):
	var k:=J.chave(i)
	for campo in ["tipo","inicio","rega"]:
		s.prog.stats.erase(k+campo)
	if n==0: return
	var etapa:=(n-1)%4
	s.prog.stats[k+"tipo"]=floori((n-1)/4.0)+1
	s.prog.stats[k+"inicio"]=3 if etapa==0 else 1
	if etapa>1:
		s.prog.stats[k+"rega"]=3 if etapa==2 else 2
func _initialize():
	var s:=Sim.new()
	s.loc="casa"
	s.day=3
	var w:=W.new()
	w.sim=s
	var quarto:=w._no_sala("casa")
	quarto.visible=true
	var v=w.janela
	var testes:=0
	for i in 25:
		for j in 25:
			_ocupar(s,0,i)
			_ocupar(s,1,j)
			v.atualizar(s,0.01)
			var a=v.plantas[0]
			var b=v.plantas[1]
			assert(a.visible==(i!=0) and b.visible==(j!=0))
			assert(J.validar(s.prog.stats,s.day))
			for p in [a,b]:
				if not p.visible:continue
				assert(p.scale==Vector2.ONE and p.texture!=null and p.position.round()==p.position)
				assert(p.position.y>=8 and p.position.y+p.region_rect.size.y==33)
			if i!=0 and j!=0: assert(a.position.x+a.region_rect.size.x<=b.position.x)
			testes+=1
	assert(v.grupo.get_child_count()==16)
	assert(w._no_sala("casa")==quarto)
	print("JANELA_VISUAL_OK pares=", testes," piso intacto, texturas presentes, sem sobreposição entre vasos")
	w.free()
	quit()
