extends SceneTree
## Reproduzir em git archive 573f4c4 godot. LEGADO48_DIR é um diretório vazio.
## Continua os dois perfis da MM46 e deixa uma recompensa por retirar.
const F=preload("res://scripts/sim/farm_sim.gd")
const M=F.Mares
const SHA="ecebf52d69fba12a500c149ef931cdb18bbf4923b3633fc60ec070d96d248c45"

func _init():
	var origem:String=get_script().resource_path.get_base_dir().get_base_dir().path_join("mm47")
	var raiz:=OS.get_environment("LEGADO48_DIR")
	if FileAccess.get_sha256("res://scripts/sim/farm_sim.gd")!=SHA or not raiz.is_absolute_path() or not DirAccess.dir_exists_absolute(raiz):
		quit(2)
		return
	for avatar in ["feminino","masculino"]:
		var entrada:=origem.path_join("655a92b_"+avatar+".json")
		var destino:=raiz.path_join("573f4c4_"+avatar+".json")
		if FileAccess.file_exists(destino) or not gerar(entrada,destino,avatar=="feminino"):
			push_error("Falha ao gerar "+destino)
			quit(1)
			return
	print("GERADO_MM48_OK")
	quit()

func agir(s:Object, alvo:Vector2i, tipo:String) -> bool:
	s.loc="fazenda"
	s.pos=F._centro(alvo+Vector2i.DOWN)
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	return s._pe_livre(s.pos) and s.contexto().tipo==tipo and s.usar().ok

func gerar(entrada:String,destino:String,vila:bool) -> bool:
	var s:=F.new()
	if s.carregar(entrada)!="":
		return false
	s.conversar_com("teo")
	if not s.pesca_liberada() or not agir(s,M.BAIXIO,"mares_abrir"):
		return false
	s.minute=720
	if not agir(s,M.BAIXIO,"pescar") or not s.pescar_resolver(true).ok:
		return false
	if not agir(s,M.MESA,"mares_cozinhar"):
		return false
	if not agir(s,M.BANCA if vila else M.MESA,"mares_abastecer" if vila else "mares_reservar"):
		return false
	s.dormir(false)
	if M.estado(s)!="premio" or (vila and not agir(s,M.BANCA,"mares_premio")):
		return false
	return s.salvar(destino)
