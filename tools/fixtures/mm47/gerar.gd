extends SceneTree
## Só para reproduzir os fixtures. Rodar em cada git archive indicado,
## com LEGADO47_DIR apontando para um diretório vazio fora do projeto.
const F=preload("res://scripts/sim/farm_sim.gd")
const P=preload("res://scripts/sim/perfis_carreira.gd")
const V=F.Viveiro
const ORIGENS={
	"e1ba430dc8dca8c1e35a4d2607320dbce50a94140341ad3f5d9a8f3ac3cbe898":"7641f92",
	"bf93159fb3ac37e28c328896ab4001264c5950620182fa3d149305a23f0d312a":"655a92b"
}

func _init():
	var raiz:=OS.get_environment("LEGADO47_DIR")
	var sha:=FileAccess.get_sha256("res://scripts/sim/farm_sim.gd")
	if not ORIGENS.has(sha) or not raiz.is_absolute_path() or not DirAccess.dir_exists_absolute(raiz):
		quit(2)
		return
	var ref:String=ORIGENS[sha]
	for avatar in ["feminino","masculino"]:
		var caminho:=raiz.path_join("%s_%s.json"%[ref,avatar])
		if FileAccess.file_exists(caminho) or not gravar(caminho,ref,avatar):
			push_error("Falha ao gerar "+caminho)
			quit(1)
			return
	print("GERADO_MM47 ",ref)
	quit()

func agir(s:Object, alvo:Vector2i) -> bool:
	s.loc="fazenda"
	s.pos=F._centro(alvo+Vector2i.DOWN)
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	return s._pe_livre(s.pos) and s.alvo()==alvo and s.usar().ok

func gravar(caminho:String,ref:String,avatar:String) -> bool:
	var vila:=avatar=="feminino"
	var s:=F.nova_carreira_configurada(P.criar("historia" if vila else "vida_livre","classico",true))
	s.avatar=avatar
	if not s._receber("ovo",3) or not s._receber("carpa",2):
		return false
	if not agir(s,V.TRAVESSIA) or not agir(s,V.CANTEIRO):
		return false
	s.dormir(false)
	if V.estado(s)!="pronto" or not agir(s,V.ENTREGAS if vila else V.CANTEIRO):
		return false
	if not agir(s,V.CANTEIRO):
		return false
	if ref=="655a92b":
		var cancoes=load("res://scripts/sim/cancoes_ilha.gd")
		for id in ["pomar","praca","nascente","lago","enseada","clareira"]:
			var ponto:Array=s.lay.mundo.destinos[id]
			s.pos=F._centro(Vector2i(ponto[0],ponto[1]))
			s.minute=cancoes.LOCAIS[id].inicio*60
			s.clima="chuva" if id=="nascente" else "sol"
			if not cancoes.registrar(s,id):
				return false
	s.dormir(false)
	return V.estado(s)=="pronto" and s.salvar(caminho)
