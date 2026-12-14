extends SceneTree
## Arquivos de FarmSim.salvar de 7641f92 e 655a92b, gerados por
## fixtures/mm47/gerar.gd nos respectivos projetos, fora do APK.
const F=preload("res://scripts/sim/farm_sim.gd")
const C=preload("res://scripts/sim/cancoes_ilha.gd")
const M=F.Mares
const HISTORICAS=["pomar","praca","nascente","lago","enseada","clareira"]
const HASH={
	"7641f92_feminino":"49941db9fdd4f2791700f07b6642530fdc2e76bbe7690f0f01c2bf4a9f9694e9",
	"7641f92_masculino":"e6948bf81264770d9216495d278d881b7149d91a932e3523cfa9c90013d0af9c",
	"655a92b_feminino":"580c27236a9bbcac7917c2ec1e01077b3c1fb01d741dfb68c3168a5d958e382b",
	"655a92b_masculino":"317c4fb8a7adfd91bb64b9a163ff0504eeae786067e0cbcccbfab17cb4552816"
}

func _init() -> void:
	var pasta:String=get_script().resource_path.get_base_dir().path_join("fixtures/mm47")
	for id in HASH:
		if not conferir(pasta.path_join(id+".json"),id):
			push_error("Divergência do save "+id)
			quit(1)
			return
	print("LEGADO_MM47_OK")
	quit()

func conferir(caminho:String,id:String) -> bool:
	if FileAccess.get_sha256(caminho)!=HASH[id]:
		return false
	var antigo:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(caminho))
	# A única diferença permitida na gravação integral é a revisão exata das plantas.
	if antigo.get("revisoes_salas")!={"teo":2.0}: return false
	var esperado:Dictionary=antigo.duplicate(true)
	esperado.revisoes_salas={"teo":4.0,"oficina":1.0,"mercearia":1.0,"remendos":1.0,"secagem":1.0}
	var s:=F.new()
	var erro:=s.carregar(caminho)
	if erro!="" or JSON.parse_string(JSON.stringify(s.para_dict()))!=esperado:
		printerr("Leitura ou equivalência integral ",id," ",erro)
		return false
	var estoque:Dictionary=s.inv.duplicate()
	var vila:=id.ends_with("_feminino")
	var musicas:=id.begins_with("655a92b")
	if s.avatar!=id.get_slice("_",1) or s.day!=3 or not s._pe_livre(s.pos):
		return false
	if F.Viveiro.estado(s)!="pronto" or F.Viveiro.entregas(s)!=int(vila):
		return false
	if s.inv.ovo!=3 or s.inv.carpa!=2 or s.inv.get("adubo",0)!=int(vila) or s.inv.semente_nabo!=(12 if vila else 14):
		return false
	if C.total(s)!=(6 if musicas else 0):
		return false
	for local in HISTORICAS:
		if C.liberada(s,"canto_"+local)!=musicas or C.dia_registro(s,local)!=(2 if musicas else 0):
			return false
	if M.estado(s)!="inicio" or M.escolha(s)!="" or M.ciclos(s)!=0:
		return false
	# Primeiro uso da feira na carreira antiga e nova gravação independente.
	# A locomoção contínua é exercitada em rota_mm47.
	s.pos=F._centro(M.BAIXIO+Vector2i.DOWN)
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	if not s.usar().ok or M.estado(s)!="pesca" or s.usar().ok:
		return false
	var slot:="user://legado_mm47_%s_%d.json"%[id,OS.get_process_id()]
	var volta:=F.new()
	var ok:=s.salvar(slot) and volta.carregar(slot)=="" and volta.para_dict()==s.para_dict()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
	if not ok or volta.inv!=estoque or M.estado(volta)!="pesca":
		return false
	for chave in antigo.progresso.stats:
		if volta.prog.stats.get(chave)!=antigo.progresso.stats[chave]:
			return false
	print("LEGADO ",id," versão=",antigo.versao," músicas=",C.total(volta)," entregas=",F.Viveiro.entregas(volta))
	return true
