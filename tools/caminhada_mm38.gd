extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const P=preload("res://scripts/sim/perfis_carreira.gd")
const C=preload("res://scripts/sim/capitulos_origem.gd")
const G=preload("res://scripts/sim/guia_mundo.gd")

func _init():
	var total := 0
	var falhas := 0
	for trecho in [["vs_barco",0,1,"vs_descanso"],["vs_barco",1,0,"vs_descanso"],["vlenha1","casa","vvaral","vbanco2"],["vlenha1","casa","vrack","vbanco2"]]:
		var s=F.nova_carreira_configurada(P.criar("historia","classico",true))
		s.avatar = "masculino" if trecho[0]=="vlenha1" else "feminino"
		var n:=0
		for posto in trecho:
			var xy=s.lay.mundo.destinos.casa
			var c:Vector2i = (Vector2i(xy[0],xy[1]) if posto=="casa" else C.OBJETOS[posto][1]) if posto is String else C.PONTOS[posto].celula
			var g:=G.new()
			g.marcar(s,c)
			var tentativas:=0
			while s.celula()!=c and tentativas<200:
				tentativas+=1
				var onde:Vector2i = s.celula()
				var dir:=Vector2i.ZERO
				for d in G.RUMOS:
					if g.distancias.has(onde+d) and g.distancias[onde+d]==g.distancias[onde]-1:
						dir=d
						break
				if dir==Vector2i.ZERO:
					break
				for i in 8:
					s.tick_mundo(1.0/32.0)
					s.mover(Vector2(dir),1.0/32.0,64.0)
				if not s._pe_livre(s.pos) or s.loc!="fazenda" or s.celula()==onde:
					break
				n+=1
			if s.celula()!=c:
				print("FALHA ",posto," em ",s.celula()," para ",c)
				falhas+=1
				break
		print("Passos ",n," em ",trecho)
		total+=n
	print("Passos totais ",total,", falhas ",falhas)
	quit(falhas)
