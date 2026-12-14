extends SceneTree
## Dias consecutivos, recargas, buracos na sequência e retomada do pedido.
const F=preload("res://scripts/sim/farm_sim.gd")
const B=F.Fibras

func _init():
	var validos:=0
	var rejeitados:=0
	for ciclo in [0,1]:
		var inicio:int=1+ciclo*3
		var dias:=[inicio,inicio,inicio,inicio+1,inicio+1,inicio+2]
		for mascara in range(64):
			var st:Dictionary={}
			if ciclo:
				st[B.TOTAL]=1
				st[B.ULTIMA]=3
			for i in dias.size():
				if mascara&(1<<i): st[B.MARCOS[i]]=dias[i]
			if mascara in [0,1,3,7,15,31,63]:
				assert(B.validar(st,inicio+2))
				validos+=1
			else:
				assert(not B.validar(st,inicio+2))
				rejeitados+=1
	var partida=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
	var original:Dictionary=partida.para_dict()
	assert(F.validar(original)=="")
	for quebrada in [{"fibra_tendal":1},{"fibra_pedido":0},{"fibra_pedido":2},{"fibra_pedido":0.5},
			{"fibra_total":1},{"fibra_ultima":1},{"fibra_ultima":1,"fibra_total":1},
			{"fibra_pedido":1,"fibra_corte":1,"fibra_tendal":1,"fibra_seca":1}]:
		var falso:=original.duplicate(true)
		falso.progresso.stats.merge(quebrada)
		assert(partida.de_dict(falso)!="")
		assert(partida.para_dict()==original)
	var st:={"fibra_pedido":1,"fibra_corte":1,"fibra_tendal":1,"fibra_seca":2,"fibra_aula":2,"fibra_faixa":2}
	assert(not B.validar(st,2))
	st.fibra_faixa=3
	assert(B.validar(st,3))
	for hora in [361,800,1199]:
		var s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
		s.loc="trancado"
		s.minute=hora
		s.pos=Vector2(152,110)
		s.bako.iniciar(s.pos)
		var antes:Vector2=s.bako.pos
		for i in 400:
			s.bako.andar(s.pos,0.05)
			assert(s._pe_livre(s.pos) and s.bako.pos.distance_to(antes)<=1.001)
			assert(s.bako.pos.x>=152 and s.bako.pos.x<=200)
			antes=s.bako.pos
	print("FIBRAS_LIMITES_OK validos=",validos," invalidos=",rejeitados," retomadas=8 passos=1200")
	quit()
