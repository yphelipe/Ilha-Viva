extends SceneTree
## Diagnóstico independente de qa_play. A taxa de renderização não altera
## o limite físico por segundo. O ensaio renderizado continua exigindo >60 passos.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Moradores = preload("res://scripts/sim/moradores.gd")

func _init():
	for avatar in ["feminino","masculino"]:
		for fps in [10,20,30,60]:
			var s:=Farm.new()
			s.avatar=avatar
			s.day=3
			s.minute=450.0
			s.clima="sol"
			s.clima_forcado="sol"
			var v=s.vizinhos
			var dt:=1.0/float(fps)
			assert(not v.presente("teo"))
			s.tick_mundo(dt)
			assert(v.presente("teo"))
			var anterior:Vector2=v.estado.teo.pos
			var origem:=anterior
			var maior:=0.0
			var saida:=Farm._centro(Vector2i(60,11))
			var fim:=Farm._centro(Vector2i(65,9))
			var percurso:=origem.distance_to(saida)
			assert(percurso<=Moradores.VEL*dt+0.01)
			var distancia:=0.0
			var tempo:=0.0
			var quadros:=0
			for i in range(fps*8):
				s.tick_mundo(dt)
				assert(v.presente("teo") and not s.lay.bloqueada(v.celula("teo")))
				var p:Vector2=v.estado.teo.pos
				var passo:=p.distance_to(anterior)
				assert(passo<=Moradores.VEL*dt+0.01 and passo<12.0)
				# A rota usa eixos ortogonais. Na curva a corda da diagonal
				# subestima o caminho pelos dois trechos do corredor.
				var trecho:Vector2=(p-anterior).abs()
				assert(trecho.x+trecho.y<=Moradores.VEL*dt+0.01)
				percurso+=trecho.x+trecho.y
				distancia+=passo
				tempo+=dt
				maior=maxf(passo,maior)
				anterior=p
				if v.andando("teo"): quadros+=1
				if v.celula("teo")==Vector2i(65,9): break
			assert(v.celula("teo")==Vector2i(65,9))
			assert(quadros>0 and absf(tempo-3.2)<=dt+0.001)
			assert(absf(distancia/tempo-Moradores.VEL)<0.5)
			assert(absf(distancia-Moradores.VEL*tempo)<Moradores.VEL*dt+0.01)
			var segundos:=tempo+dt
			for n in ceili(3.0/(Moradores.VEL*dt))+1:
				if anterior.is_equal_approx(fim): break
				s.tick_mundo(dt)
				var pos:Vector2=v.estado.teo.pos
				var delta:=pos.distance_to(anterior)
				assert(delta<=Moradores.VEL*dt+0.01)
				percurso+=delta
				anterior=pos
				segundos+=dt
			assert(anterior.is_equal_approx(fim) and absf(percurso-112.0)<0.01)
			assert(absf(segundos-percurso/Moradores.VEL)<dt)
			print("INTEGRAL ",avatar," ",fps," Hz segundos=",segundos," px=",percurso," px_s=",percurso/segundos)
			if fps>=30: assert(quadros>60)
			print("CHEGADA ",avatar," ",fps," Hz ",quadros," quadros passo_max=",maior," segundos=",tempo," px=",distancia," px_s=",distancia/tempo)
	print("CONTINUIDADE_TEO_OK")
	quit()
