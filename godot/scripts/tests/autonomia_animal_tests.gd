extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const P=preload("res://scripts/sim/perfis_carreira.gd")
const M=preload("res://scripts/sim/pastagem.gd")
const G=preload("res://scripts/sim/gado.gd")
const A=preload("res://scripts/sim/aves.gd")
const C=preload("res://scripts/sim/circuitos.gd")
var n: int=0
var falhas: int=0
func check(ok: bool,msg: String) -> void:
	n+=1
	if not ok:
		falhas+=1
		push_error(msg)
func _init() -> void:
	call_deferred("rodar")
func nova() -> Object:
	var s=F.nova_carreira_configurada(P.criar("vida_livre","classico"))
	s.clima="sol"
	s.clima_forcado="sol"
	s.minute=600
	s.loc="casa"
	for id in C.ROTAS[0]:
		s.prog.stats[C.CHAVE+id]=s.day
	M.alternar(s)
	return s

func apenas(s: Object,prefixo: String,ids: Array[String]) -> void:
	for o in s.lay.objects:
		var id: String=String(o.id)
		if id.begins_with(prefixo):
			if id in ids:
				s.recursos_colhidos.erase(id)
			else:
				s.recursos_colhidos[id]=s.day

func rodar() -> void:
	# Galinha inicia em posição natural do galinheiro; só há capim distante.
	var s: Object=nova()
	s.galinhas=1
	s.aves=A.ajustar([],1)
	s.alimentadas=0
	s._reconstruir_bando()
	var b: Dictionary=s.bando.birds[0]
	var inicio: Vector2=b.pos
	var capim: String=""
	var longe: float=18.0
	for o in s.lay.objects:
		if not String(o.id).begins_with("pastagem_aves_"):
			continue
		var cell:=Vector2i(int(o.x),int(o.y))
		var dist: float=inicio.distance_to(F._centro(cell))
		if dist>longe and not s.bando._rota(M.celula(inicio),cell,0).is_empty():
			longe=dist
			capim=String(o.id)
	check(capim!="","capim distante alcançável")
	if capim=="":
		quit(1)
		return
	var uma: Array[String]=[capim]
	apenas(s,"pastagem_aves_",uma)
	var anterior: Dictionary=s.para_dict().duplicate(true)
	M.orientar(s)
	check(s.bando.forragem.has(0) and s.para_dict()==anterior,"planeja sem mutar save")
	check(M.tick(s).aves==0,"não come à distância")
	s.recursos_colhidos[capim]=s.day
	M.orientar(s)
	check(s.bando.forragem.is_empty(),"cancelar alvo cortado")
	s.recursos_colhidos.erase(capim)
	M.orientar(s)
	s.clima="chuva"
	M.orientar(s)
	check(s.bando.forragem.is_empty() and M.tick(s).aves==0,"chuva cancela intenção")
	s.clima="sol"
	M.orientar(s)
	var salto: float=0.0
	var max_dist: float=0.0
	var viu_rota: bool=false
	var antes: Vector2=b.pos
	for _i in range(480):
		s.tick_mundo(0.25)
		salto=maxf(salto,antes.distance_to(Vector2(b.pos)))
		max_dist=maxf(max_dist,inicio.distance_to(Vector2(b.pos)))
		antes=b.pos
		viu_rota=viu_rota or b.has("destino_forragem")
		if s.alimentadas==1:
			break
	check(viu_rota and max_dist>1.0,"caminhou em direção ao alimento")
	check(s.alimentadas==1 and not s.recurso_disponivel(capim),"comeu após a aproximação")
	check(salto<=5.0 and s.bando.pe_livre(Vector2(b.pos)),"passos limitados e pegada livre")
	check(s.inv==anterior.inv,"sem criar ração")
	M.orientar(s)
	check(s.bando.forragem.is_empty(),"animal satisfeito não procura mais")

	# Ensaio isolado de um zebu comprado na campina (sem fauna ambiente).
	# O nascimento/ativação e a caminhada usam as rotinas reais.
	var z: Object=nova()
	z.galinhas=0
	z.aves=[]
	z.alimentadas=0
	z.obras["celeiro"]={"estado":"pronta","lote":"sul_a","pedido":1,"pronta":1}
	z.gado=[G.novo(0,z.day,true)]
	z.gado[0].alim=-1
	z._reconstruir_bando()
	z.rebanho.animais.clear()
	z._sincroniza_gado()
	var dono: Dictionary=z.rebanho.donos[0]
	check(bool(dono.ativo),"zebu comprado ativo")
	if not dono.ativo:
		quit(1)
		return
	var origem: Vector2=dono.pos
	var ini: Vector2i=M.celula(origem)
	var fila: Array[Vector2i]=[ini]
	var vistos: Dictionary={ini:true}
	var i: int=0
	var par: Array[String]=[]
	var melhor: float=36.0
	var perto: Array[String]=M.candidatas(z,z.rebanho.cells,origem,"pastagem_zebu_",36.0)
	while i<fila.size():
		var cel: Vector2i=fila[i]
		i+=1
		var pe: Vector2=z.rebanho.centro_forragem(cel)
		var ids: Array[String]=M.candidatas(z,z.rebanho.cells,pe,"pastagem_zebu_",36.0)
		if ids.size()>=2 and not (ids[0] in perto and ids[1] in perto) and pe.distance_to(origem)>melhor:
			melhor=pe.distance_to(origem)
			par=[ids[0],ids[1]]
		for off in M.DIRS:
			var v: Vector2i=cel+Vector2i(off)
			if vistos.has(v) or not z.rebanho.cells.has(v) or not z.rebanho._trecho_forragem_livre(dono,pe,z.rebanho.centro_forragem(v)):
				continue
			vistos[v]=true
			fila.append(v)
	check(par.size()==2,"duas touceiras em destino alcançável")
	if par.size()!=2:
		quit(1)
		return
	apenas(z,"pastagem_zebu_",par)
	var original: Dictionary=z.para_dict().duplicate(true)
	M.orientar(z)
	check(z.rebanho.forragem.has(0) and z.para_dict()==original,"alvos do zebu sem débito")
	check(M.tick(z).zebus==0,"duas touceiras não estão ao alcance inicial")
	salto=0.0
	max_dist=0.0
	viu_rota=false
	antes=dono.pos
	for _i in range(720):
		z.tick_mundo(0.25)
		salto=maxf(salto,antes.distance_to(Vector2(dono.pos)))
		max_dist=maxf(max_dist,origem.distance_to(Vector2(dono.pos)))
		antes=dono.pos
		viu_rota=viu_rota or dono.has("alvo_forragem")
		if G.alimentada(z.gado[0],z.day):
			break
	check(viu_rota and max_dist>1.0,"zebu procura alimento pelo mapa")
	if not G.alimentada(z.gado[0],z.day):
		print("FORRAGEM_DIAG origem=",origem," pos=",dono.pos," estado=",dono.estado," par=",par," alvo=",dono.get("alvo_forragem",null)," rota=",dono.get("rota_forragem",[])," destinos=",z.rebanho.forragem.get(0,[])," capim_local=",M.candidatas(z,z.rebanho.cells,Vector2(dono.pos),"pastagem_zebu_",36.0)," ocupadas=",z.rebanho._ocupadas)
	check(G.alimentada(z.gado[0],z.day) and not z.recurso_disponivel(par[0]) and not z.recurso_disponivel(par[1]),"refeição completa depois de caminhar")
	check(salto<=3.51 and z.rebanho.pe_livre(Vector2(dono.pos),true),"sem salto ou saída da área")
	check(z.inv==original.inv,"sem criar ração na busca")
	M.orientar(z)
	check(z.rebanho.forragem.is_empty(),"sem busca depois da refeição")
	z.gado[0].alim=-1
	for id in par:
		z.recursos_colhidos.erase(id)
	M.orientar(z)
	check(z.rebanho.forragem.has(0),"novo alvo quando faminto")
	M.alternar(z)
	check(z.rebanho.forragem.is_empty(),"suspender limpa caminhos")
	print("AUTONOMIA_ANIMAL checks=",n," falhas=",falhas)
	if falhas==0:
		print("AUTONOMIA_ANIMAL_OK")
	quit(int(falhas>0))
