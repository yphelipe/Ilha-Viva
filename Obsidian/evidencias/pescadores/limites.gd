extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const R=F.RedesTeo
func _init(): call_deferred("teste")
func teste():
	var portas:=0
	var recusas:=0
	for avatar in ["feminino","masculino"]:
		var s=F.new()
		assert(s.carregar(OS.get_environment("PESCADORES_OUT").path_join(avatar+".json"))=="")
		assert(s.avatar==avatar and R.fase(s)==R.REMENDAR)
		var dados:Dictionary=s.para_dict()
		for invalido in [-1,0,1.5,7,null,true,"2"]:
			var quebrado:=dados.duplicate(true)
			quebrado.progresso.stats[R.CHAVE]=invalido
			assert(s.de_dict(quebrado)!="")
			assert(s.para_dict()==dados)
			recusas+=1
		for tempo in ["sol","chuva","neve"]:
			for hora in [375,482,750,880,1200,1319]:
				assert(s.de_dict(dados)=="")
				s.minute=hora
				s.clima=tempo
				s.tick_mundo(0.05)
				for i in 5:
					for j in 14:
						s.mover(Vector2.DOWN,0.05)
						s.tick_mundo(0.05)
						assert(s._pe_livre(s.pos))
						if s.loc=="teo": break
					assert(s.loc=="teo" and s.celula()==Vector2i(1,4))
					for j in 14:
						s.mover(Vector2.UP,0.05)
						s.tick_mundo(0.05)
						assert(s._pe_livre(s.pos))
						if s.loc=="remendos": break
					assert(s.loc=="remendos" and s.celula()==Vector2i(7,8))
					portas+=1
		assert(s.de_dict(dados)=="")
		assert(R.falar(s,R.ENTREGA)=="")
		assert(s.usar().ok and R.fase(s)==R.ENTREGA)
		assert(R.falar(s,R.ENTREGA)=="")
		var resto=F.new()
		assert(resto.de_dict(s.para_dict())=="")
		assert(R.fase(resto)==R.ENTREGA)
	print("PESCADORES_LIMITES_OK portas=",portas," recusas=",recusas)
	quit()
