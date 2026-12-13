extends SceneTree
## Pousio, plantio e ampliação em um mesmo objeto FarmSim. Sem gravação em disco.
const Farm = preload("res://scripts/sim/farm_sim.gd")
const Passos = preload("res://scripts/sim/passagens_roca.gd")
const Servico = preload("res://scripts/world/servico_quintal.gd")
const Solo = preload("res://scripts/world/solo_canteiro.gd")
const World = preload("res://scripts/world/world_view.gd")
var s = Farm.new()
var mundo := World.new()
var inicial: Dictionary
var fundo: PackedByteArray
var alcance := 0

func _init() -> void:
	call_deferred("rodar")

func situar(c:Vector2i,d:Vector2i,idx:int) -> void:
	s.pos = Farm._centro(c-d)
	s.facing = Farm.Defs.DIRS.find_key(d)
	s.tool_idx = idx
	assert(s.alvo() == c and s._pe_livre(s.pos) and s.alvo_agricola(c))

func testar_celula(c:Vector2i) -> void:
	for d in Farm.Defs.DIRS.values():
		if s.lay.bloqueada(c-d) or not s._pe_livre(Farm._centro(c-d)):
			continue
		situar(c,d,0)
		assert(s.contexto().tipo=="lavrar")
		alcance += 1
		return
	assert(false,"Célula sem acesso "+str(c))

func ir_a_margem(nivel:int, trilha:Dictionary) -> void:
	mundo._atualiza_condicionais()
	assert(mundo.objetos_nodes["taboa3"].visible == (nivel == 0))
	for c in trilha:
		assert(s.lay.terreno(c) in ["p","g"] and not s.lay.bloqueada(c))
	var inicio := Vector2i(20,15)
	s.pos = Farm._centro(inicio)
	var passos := [Vector2i.RIGHT]
	if nivel > 0:
		passos.append_array([Vector2i.DOWN, Vector2i.DOWN])
	for i in 5:
		passos.append(Vector2i.RIGHT)
	if nivel > 0:
		passos.append(Vector2i.UP)
	for d: Vector2i in passos:
		var destino: Vector2i = s.celula() + d
		assert(trilha.has(destino) or (nivel > 0 and destino == Vector2i(26,16)))
		for frame in 8:
			assert(s.mover(Vector2(d),1.0/35.0) and s._pe_livre(s.pos))
		assert(s.pos.distance_to(Farm._centro(destino)) < 0.01)
	s.facing = "dir"
	s.tool_idx = Farm.Defs.TOOLS.find("regador")
	s.water = 1
	assert(s.lay.terreno(s.alvo()) == "w" and s.alvo_agricola(s.alvo()))
	assert(s.usar().ok and s.water == s.capacidade_agua())
	print("MARGEM_OK nivel=",nivel," passos=",passos.size()," agua=",s.water)

func testar_lote(nivel:int) -> void:
	var area := 0
	var livres := 0
	for y in s.lay.h:
		for x in s.lay.w:
			var c:= Vector2i(x,y)
			if s.lay.terreno(c)!="f":
				continue
			assert(Passos.AREA.has_point(c) or (x>=22 and x<=26 and y>=17-2*nivel and y<=16))
			area += 1
			livres += int(Passos.livre(s,c))
			testar_celula(c)
	assert(area == 60+10*nivel and livres==60)
	assert(Passos.ler(s)==[73,72,72,72,72,72])
	var trilha: Dictionary=Servico.trilha_lago(s.lay)
	assert(trilha.size()==(10 if nivel==0 else 9))
	ir_a_margem(nivel,trilha)
	var antes: Dictionary = s.para_dict().duplicate(true)
	var tex := mundo._compoe_grama(s.lay).get_image().get_data()
	assert(s.para_dict()==antes)
	if fundo.is_empty():
		fundo = tex
	else:
		assert((tex==fundo)==(nivel==0))
	situar(Vector2i(27,15),Vector2i.RIGHT,1)
	s.water = 1
	assert(s.usar().ok and s.water==s.capacidade_agua())
	print("LOTE area=",area," editor=",livres," trilha=",trilha.size()," agua=",s.water)

func plantar() -> void:
	var c:=Vector2i(6,12)
	situar(c,Vector2i.DOWN,0)
	assert(s.soil.is_empty() and s.usar().ok)
	assert(s.soil.size()==1 and s.soil[c].lavrado and not s.soil[c].molhado)
	assert(Passos.ler(s)==[72,72,72,72,72,72])
	var seco:=Solo.mascaras({c:false})
	assert(seco.size()==4)
	for k in seco:
		assert(seco[k].y==0)
	s.tool_idx=2
	assert(s.usar().ok and s.soil[c].cultura=="nabo")
	s.tool_idx=1
	assert(s.usar().ok and s.soil[c].molhado)
	var umido := Solo.mascaras({c:true})
	for k in seco:
		assert(umido[k].x==seco[k].x and umido[k].x==umido[k].y)
	var salvo: Dictionary=JSON.parse_string(JSON.stringify(s.para_dict()))
	assert(s.de_dict(salvo)=="")
	assert(s.soil.size()==1 and s.soil[c].molhado and s.soil[c].cultura=="nabo")
	assert(Passos.ler(s)==[72,72,72,72,72,72])
	print("ENXADA_OK uma pedra recolhida, um nabo salvo e regado")

func rodar() -> void:
	root.add_child(mundo)
	mundo.iniciar(s)
	assert(Passos.aplicar(s,1) and Passos.alternar(s,Vector2i(6,12)))
	inicial=JSON.parse_string(JSON.stringify(s.para_dict()))
	testar_lote(0)
	plantar()
	assert(s.de_dict(inicial)=="")
	for nivel in [1,2]:
		s.prog.melhorias["roca"]=nivel
		assert(s.lay.aplicar_expansoes(nivel)==10*nivel)
		var salvo: Dictionary=JSON.parse_string(JSON.stringify(s.para_dict()))
		assert(s.de_dict(salvo)=="")
		testar_lote(nivel)
	assert(s.de_dict(inicial)=="")
	testar_lote(0)
	assert(alcance==270)
	mundo.queue_free()
	await process_frame
	print("LOTE_MM40B_OK ",alcance)
	quit()
