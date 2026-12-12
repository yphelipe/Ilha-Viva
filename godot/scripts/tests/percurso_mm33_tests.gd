extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const P=preload("res://scripts/sim/perfis_carreira.gd")
func _init():
	var falhas := percorrer(true) + percorrer(false)
	if falhas==0:
		print("PERCURSO_MM33_OK")
	quit(int(falhas>0))

## Congelar o horário mantém Teo no corredor da nascente. Os atores
## continuam se deslocando e participando da colisão nos dois cenários.
func percorrer(relogio: bool) -> int:
	var falhas := 0
	var passos := 0
	for dia in [1,29,57,85]:
		var s = F.nova_carreira_configurada(P.criar("vida_livre","classico"))
		s.day=dia
		s.minute=600
		s.clima=F.clima_do_dia(dia)
		for id in F.Circuitos.POSTOS:
			s.guia.definir(s,id)
			var dist: Dictionary=s.guia.distancias
			var inicial: int=dist.get(s.celula(),-1)
			for i in inicial+32:
				if F.Circuitos.perto(s,id):
					break
				var rumo: String=s.guia.indicar(s)
				var d: Variant=s.guia.RUMOS.find_key(rumo.get_slice(" · ",1))
				if d==null:
					if relogio:
						s.avancar_minutos(0.2*s.minutos_por_segundo())
					s.tick_mundo(0.2)
					continue
				var delta: Vector2=F._centro(s.celula()+d)-s.pos
				for j in 8:
					if relogio:
						s.avancar_minutos(0.03125*s.minutos_por_segundo())
					s.tick_mundo(0.03125)
					s.mover(delta.normalized(),0.03125,delta.length()*4)
				passos+=1
				if s.loc!="fazenda" or not s._pe_livre(s.pos):
					print("obstaculo ",id," ",s.loc,s.celula())
					falhas+=1
					break
			if not F.Circuitos.perto(s,id):
				print("inacessivel ",id,s.celula(),s.guia.indicar(s))
				falhas+=1
		print(dia," passos acumulados ",passos," falhas ",falhas)
	return falhas
