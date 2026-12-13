extends SceneTree
## Rodar com os quatro arquivos gerados na MM45 em diretório descartável.
const F = preload("res://scripts/sim/farm_sim.gd")
const C = preload("res://scripts/sim/cancoes_ilha.gd")
const V = F.Viveiro

func _init() -> void:
	for avatar in ["feminino","masculino"]:
		for nome in ["canteiro45_", "entrega45_"]:
			var arquivo: String="user://"+nome+avatar+".json"
			var s=F.new()
			assert(s.carregar(arquivo)=="" and s.avatar==avatar and C.total(s)==0)
			var entregue: bool=nome=="entrega45_"
			assert(s.day==(29 if entregue else 28))
			assert(V.entregas(s)==int(entregue))
			assert(V.estado(s)==("aberto" if entregue else "plantado"))
			if not entregue:
				s.dormir(false)
				assert(s.day==29 and V.estado(s)=="pronto")
				s.loc="fazenda"
				s.pos=F._centro(V.ENTREGAS+Vector2i.DOWN)
				s.facing="cima"
				s.tool_idx=F.Defs.TOOLS.find("mao")
				assert(s.usar().ok and V.entregas(s)==1)
			var itens: Dictionary = s.inv.duplicate(true)
			assert(s.alvo()==V.ENTREGAS and not s.usar().ok and s.inv==itens)
			assert(s.salvar("user://migrado46.json"))
			var relido=F.new()
			assert(relido.carregar("user://migrado46.json")=="" and relido.avatar==avatar)
			assert(relido.inv==itens and V.entregas(relido)==1 and relido.day==29)
			assert(not relido.usar().ok and relido.inv==itens)
			print("MIGRADO ",nome,avatar," dia=",relido.day," entregas=",V.entregas(relido))
	print("MIGRACAO_MM46_OK")
	quit()
