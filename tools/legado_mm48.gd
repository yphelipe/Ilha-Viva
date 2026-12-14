extends SceneTree
## Perfis gravados pelo Godot com git archive 573f4c4. Partem do fim da feira
## e caminham da posição gravada, sem recolocar o avatar no novo ramal.
const F=preload("res://scripts/sim/farm_sim.gd")
const C=preload("res://scripts/sim/cancoes_ilha.gd")
const G=preload("res://scripts/sim/guia_mundo.gd")
const CASA:=Vector2i(88,63)
const BANCA:=Vector2i(66,65)
const HASH={
	"feminino":"6deb7be3bc56da3bdd7bd37bc0e69261864a5e6ec3f1dc4248922bfe36cfc6b7",
	"masculino":"400a7800f27463de3779ddc02e06bc6303729281160a1019bfee9d0df6222606"
}

func _init():
	var pasta:String=get_script().resource_path.get_base_dir().path_join("fixtures/mm48")
	for avatar in HASH:
		if not conferir(pasta.path_join("573f4c4_"+avatar+".json"),avatar):
			push_error("Incompatibilidade da MM47 ou rota bloqueada "+avatar)
			quit(1)
			return
	print("LEGADO_MM48_OK")
	quit()

func passo(s:Object, dir:Vector2i) -> bool:
	var destino:Vector2i=s.celula()+dir
	for i in 8:
		s.tick_mundo(1.0/32)
		s.mover(Vector2(dir),1.0/32,64.0)
	return s.celula()==destino and s.pos==F._centro(destino) and s.loc=="fazenda" and s._pe_livre(s.pos)

func andar(s:Object, destino:Vector2i) -> bool:
	var guia:=G.new()
	guia.marcar(s,destino)
	var passos:int=guia.distancias.get(s.celula(),-1)
	for n in range(passos,0,-1):
		for dir in G.RUMOS:
			if guia.distancias.get(s.celula()+dir,-1)==n-1:
				if not passo(s,dir):
					return false
				break
	return s.celula()==destino

func contornar(s:Object, horario:bool) -> bool:
	for y in range(60,63):
		for x in range(85,91):
			var c:=Vector2i(x,y)
			if s.lay.objeto_em(c)!="casa_redes" or not s.lay.bloqueada(c) or s._pe_livre(F._centro(c)):
				return false
	var lados:=[Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
	var passos:=[4,4,7,4,3]
	for i in lados.size():
		var j:=i if horario else lados.size()-1-i
		for n in passos[j]:
			if not passo(s,lados[j] if horario else -lados[j]):
				return false
	return s.celula()==CASA

func conferir(caminho:String,avatar:String) -> bool:
	if FileAccess.get_sha256(caminho)!=HASH[avatar]:
		return false
	var antes:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(caminho))
	# A única diferença permitida na gravação integral é a revisão exata das plantas.
	if antes.get("revisoes_salas")!={"teo":2.0}: return false
	var esperado:Dictionary=antes.duplicate(true)
	esperado.revisoes_salas={"teo":4.0,"oficina":1.0,"mercearia":1.0,"remendos":1.0,"secagem":1.0}
	var s:=F.new()
	if s.carregar(caminho)!="" or JSON.parse_string(JSON.stringify(s.para_dict()))!=esperado:
		return false
	var vila:=avatar=="feminino"
	var escolha:="feira" if vila else "casa"
	var estado:="fim" if vila else "premio"
	if s.avatar!=avatar or C.total(s)!=6 or F.Mares.escolha(s)!=escolha or F.Mares.estado(s)!=estado:
		return false
	if F.Redes.estado(s)!="terreno" or F.Redes.lote(s)!="vazio" or F.Redes.entregas(s)!=0 or F.Redes.sobras(s)!=0:
		return false
	var estoque:=s.inv.duplicate()
	var progresso:Dictionary=s.prog.stats.duplicate()
	if not andar(s,CASA) or not contornar(s,vila):
		return false
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	if s.contexto().tipo!="redes_info" or s.usar().ok or s.inv!=estoque or s.prog.stats!=progresso:
		return false
	var slot:="user://legado_mm48_%s_%d.json"%[avatar,OS.get_process_id()]
	var volta:=F.new()
	var ok:=s.salvar(slot) and volta.carregar(slot)=="" and volta.para_dict()==s.para_dict()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
	if not ok or volta.celula()!=CASA or not andar(volta,BANCA):
		return false
	volta.facing="cima"
	# Uma recompensa já recebida e outra ainda pendente ao migrar.
	if volta.usar().ok==vila or volta.usar().ok or volta.inv.racao!=3:
		return false
	if F.Mares.ciclos(volta)!=1 or F.Mares.escolha(volta)!=escolha or C.total(volta)!=6:
		return false
	print("LEGADO_MM48 ",avatar," anterior=",estado," contorno=22 ração=3")
	return true
