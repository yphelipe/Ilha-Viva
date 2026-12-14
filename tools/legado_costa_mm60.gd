extends SceneTree
## Execute uma vez na MM58 e em seguida na nova versão, com o mesmo
## diretório de dados descartável. Nunca ler ou alterar um slot de produção.
const F=preload("res://scripts/sim/farm_sim.gd")
func _init():
	for avatar in ["masculino","feminino"]:
		var nome:String="user://qa_costa60_"+avatar+".json"
		var s=F.nova_carreira_configurada(F.Perfis.criar("vida_livre","classico",true))
		if OS.has_environment("CRIAR58"):
			s.avatar=avatar
			s.tool_idx=F.Defs.TOOLS.find("mao")
			s.pos=F._centro(Vector2i(103,62))
			s.facing="cima"
			assert(s.usar().ok and s.PontaCosta.lidas(s.prog.stats)==1)
			s.pos=F._centro(Vector2i(60,12) if avatar=="masculino" else Vector2i(69,18))
			assert(s._pe_livre(s.pos) and s.salvar(nome))
			print("MM58_GRAVADO ",avatar," ",s.celula())
		else:
			assert(s.carregar(nome)=="" and s.avatar==avatar)
			assert(s.PontaCosta.lidas(s.prog.stats)==1 and s._pe_livre(s.pos))
			assert(s.inv.semente_nabo==12 and s.gold==250)
			assert(not s.prog.stats.has("vigia_baixa"))
			var copia:Dictionary=s.para_dict().duplicate(true)
			assert(s.salvar(nome+".novo") and s.carregar(nome+".novo")=="")
			assert(s.para_dict()==copia)
			print("MM60_LEGADO_OK ",avatar," ",s.celula()," ",s.prog.stats)
	quit()
