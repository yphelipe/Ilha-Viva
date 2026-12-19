extends SceneTree
## Regressão das três pontes. Cada trecho começa em posição conhecida.
## A simulação avança por mover() sem câmera ou HUD. Os testes de toque e
## analógico da jornada contínua estão em tools/rotas_oito_ilha.gd.
## godot --headless --path godot -s ../tools/centro_ilha_colisoes.gd
const F = preload("res://scripts/sim/farm_sim.gd")
var falhas:=0
var passos:=0
var travessias:=0
var colisoes:=0
var retomadas:=0

func conferir(ok:bool,caso:String):
	if ok:return
	print("FALHA ",caso)
	falhas+=1

func andar(s:Object,de:Vector2i,ate:Vector2i,hz:int,desvio:Vector2):
	s.pos=F._centro(de)+desvio
	var alvo:=F._centro(ate)+desvio
	var rumo:=Vector2(ate-de).normalized()
	var dt:=1.0/hz
	var valido:bool=s._pe_livre(s.pos)
	for i in roundi(s.pos.distance_to(alvo)*hz/64):
		var antes:Vector2=s.pos
		s.tick_mundo(dt)
		s.mover(rumo,dt,64.0)
		if not s._pe_livre(s.pos) or antes.distance_to(s.pos)>64*dt+0.002 or s.loc!="fazenda":
			valido=false
			break
		passos+=1
	conferir(valido and s.pos.distance_to(alvo)<0.02,str([s.avatar,hz,de,ate,desvio,alvo,s.pos]))
	travessias+=1

func borda(s:Object,de:Vector2i,rumo:Vector2i):
	s.pos=F._centro(de)
	var limite:Vector2=s.pos
	var livre:bool=s._pe_livre(s.pos)
	for i in 4:
		s.mover(Vector2(rumo),0.1,64.0)
		livre=livre and s._pe_livre(s.pos) and s.celula()==de
	conferir(livre and not s._pe_livre(s.pos+Vector2(rumo)),str([s.avatar,de,rumo,limite,s.pos]))
	colisoes+=1

func pescaria():
	# Partida legada com a vara. A estrada, antes água, perdeu o
	# lançamento, mas as margens mantêm o estoque comum da lagoa.
	var s=F.new()
	s.tool_idx=F.Defs.TOOLS.find("mao")
	var inicio:=s.lagoa_pescavel()
	for destino in [[66,2,"dir"],[42,20,"dir"],[39,13,"dir"]]:
		s.pos=F._centro(Vector2i(destino[0],destino[1]))
		s.facing=destino[2]
		conferir(s.contexto().tipo!="pescar",str(["pesca no piso",destino]))
	for destino in [[68,2,"baixo"],[42,21,"baixo"],[39,13,"esq"]]:
		s.pos=F._centro(Vector2i(destino[0],destino[1]))
		s.facing=destino[2]
		var ctx:=s.contexto()
		if ctx.tipo!="pescar" or not ctx.ok or ctx.get("habitat","")!="lagoa":
			conferir(false,str(["pesca na margem",destino,ctx]))
			continue
		conferir(s.usar().ok and s.pescar_resolver(true).ok,str(["lance",destino]))
	conferir(inicio-s.lagoa_pescavel()==3,"Mesma população nas três pontes")
	var reaberto=F.new()
	conferir(reaberto.de_dict(JSON.parse_string(JSON.stringify(s.para_dict()))).is_empty() and reaberto.lagoa_pescavel()==inicio-3,"População após recarga")
	print("PESCA_PONTES ",inicio," -> ",reaberto.lagoa_pescavel())

func _init():
	pescaria()
	for av in ["masculino","feminino"]:
		var modo:="historia" if av=="feminino" else "vida_livre"
		var s=F.nova_carreira_configurada(F.Perfis.criar(modo,"classico",true))
		s.avatar=av
		for hz in [20,60]:
			for trecho in [[40,20,45,20],[40,21,45,21],[66,2,70,2],[39,12,39,19],[40,12,40,15]]:
				var de:=Vector2i(trecho[0],trecho[1])
				var ate:=Vector2i(trecho[2],trecho[3])
				for d in [0,-3,2]:
					var desvio:=Vector2(d,0) if de.x==ate.x else Vector2(0,d)
					andar(s,de,ate,hz,desvio)
					andar(s,ate,de,hz,desvio)
		for x in [42,43]:
			borda(s,Vector2i(x,20),Vector2i.UP)
			borda(s,Vector2i(x,21),Vector2i.DOWN)
		for x in [67,68,69]:
			borda(s,Vector2i(x,2),Vector2i.DOWN)
		borda(s,Vector2i(68,2),Vector2i.UP)
		# Em y=13, água. Em y=18, os dois pés do portal.
		for y in [13,18]:
			borda(s,Vector2i(39,y),Vector2i.LEFT)
			borda(s,Vector2i(40,y),Vector2i.RIGHT)
		for c in [Vector2i(39,13),Vector2i(39,18),Vector2i(42,21),Vector2i(68,2)]:
			s.pos=F._centro(c)
			var salvo=F.new()
			var erro:String=salvo.de_dict(JSON.parse_string(JSON.stringify(s.para_dict())))
			var manteve:bool=salvo.pos==s.pos and salvo._pe_livre(salvo.pos) and salvo.avatar==s.avatar
			conferir(erro.is_empty() and manteve,str([av,c,"save",erro]))
			retomadas+=1
	print("CENTRO_ILHA travessias=",travessias," passos=",passos," laterais=",colisoes," retomadas=",retomadas," falhas=",falhas)
	quit(int(falhas>0))
