extends SceneTree

const F=preload("res://scripts/sim/farm_sim.gd")
const Plano=preload("res://scripts/sim/trajeto_toque.gd")

func _init():
	for modo in ["historia","vida_livre"]:
		var s:=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		s.avatar="masculino" if modo=="historia" else "feminino"
		s.loc="fazenda"
		s.tool_idx=F.Defs.TOOLS.find("mao")
		var n:=0
		for hz in [10,30,60]:
			var dt:float=1.0/hz
			for lado in [-1,1]:
				for caso in [[7 if lado<0 else 8,8,-1],[19 if lado<0 else 20,17,1],[19 if lado<0 else 20,19,-1],[24,53,1],[24,57,-1]]:
					for erro in 8:
						s.loc="fazenda"
						s.pos=F._centro(Vector2i(caso[0],caso[1]))+Vector2(lado*erro,0)
						assert(s._pe_livre(s.pos))
						for i in hz*2:
							var antes:Vector2=s.pos
							s.mover(Vector2(0,caso[2]),dt)
							assert(s._pe_livre(s.pos))
							if s.loc=="casa":break
							assert(antes.distance_to(s.pos)<70*dt+0.001)
							if abs(s.celula().y-caso[1])>=2:break
						if caso[1]==8:assert(s.loc=="casa")
						else:assert((s.celula().y-caso[1])*caso[2]>=2,str([modo,caso,erro,hz,s.pos]))
						n+=1
				for bloqueio in [[24,55],[19 if lado<0 else 20,18],[7 if lado<0 else 8,7]]:
					var alvo:=Vector2i(bloqueio[0],bloqueio[1])
					s.loc="fazenda"
					# Junto à casa a porta dispara ao entrar. A parede vizinha é testada frontalmente.
					if alvo.y==7:
						s.pos=F._centro(alvo+Vector2i(lado,1))
					else:
						s.pos=F._centro(alvo)
					assert(s._pe_livre(s.pos))
					var inicial:Vector2i=s.celula()
					for t in hz:
						s.mover(Vector2.UP if alvo.y==7 else Vector2(lado,0),dt)
						assert(s.loc=="fazenda" and s._pe_livre(s.pos) and inicial==s.celula(),str([alvo,s.pos]))
		var p:=Plano.new()
		s.pos=F._centro(Vector2i(7,9))
		p.planejar(s,Vector2i(7,7))
		assert(p.pontos.is_empty())
		p.soleira(s,Vector2i(7,7))
		assert(not p.pontos.is_empty())
		p.avancar(s,Vector2.RIGHT,0.05)
		assert(p.pontos.is_empty())
		var ultima:Vector2=s.pos
		for t in 90:p.avancar(s,Vector2.ZERO,0.05)
		assert(s.pos==ultima and s.day==1 and s.loc=="fazenda")
		print("CONTORNO_OK ",modo," acessos=",n," negativos=18 cancelamento=1")
	quit()
