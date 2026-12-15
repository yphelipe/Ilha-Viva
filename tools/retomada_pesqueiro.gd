extends SceneTree
## Arquivos de carreiras anteriores ganhas jogando a rota da Lúcia.
## Passe os caminhos após --. Não sobrescreve os originais.
const F=preload("res://scripts/sim/farm_sim.gd")

func _init():
	var avatares:=[]
	for arquivo in OS.get_cmdline_user_args():
		var d:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(arquivo))
		var s=F.new()
		assert(s.carregar(arquivo)=="")
		assert(s.avatar==d.get("avatar","feminino"))
		assert(s.day==d.dia and s.gold==d.ouro and JSON.parse_string(JSON.stringify(s.inv))==d.inv)
		assert(s._pe_livre(s.pos) and s.loc==d.loc and s.pos==Vector2(d.pos[0],d.pos[1]))
		assert(JSON.parse_string(JSON.stringify(s.prog.stats))==d.progresso.stats and s.prog.stats.has("muda_comentario"))
		assert(s.lay.mundo.destinos.size()==50)
		assert(not s.prog.stats.has(F.Primeiros.OVO) and not s.prog.stats.has(F.Primeiros.PEDIDO))
		var salvo=s.para_dict()
		assert(s.de_dict(salvo)=="" and s.para_dict()==salvo)
		avatares.append(s.avatar)
		print("LUCIA_REABERTA ",s.avatar," ",s.day," ",s.gold," ",s.pos)
	assert("masculino" in avatares and "feminino" in avatares)
	print("RETOMADA_PESQUEIRO_OK")
	quit()
