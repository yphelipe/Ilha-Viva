extends SceneTree
## Pilotos físicos, sem renderer nem substituição de salas de produção.
const Farm = preload("res://scripts/sim/farm_sim.gd")
var erros := 0

func verificar(ok: bool, descricao: String) -> void:
	if not ok:
		erros += 1
		push_error(descricao)

func alcance(s: Object, origem: Vector2i) -> Dictionary:
	var fila := [origem]
	var dist := {origem:0}
	var i := 0
	while i < fila.size():
		var c: Vector2i = fila[i]
		i += 1
		for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var alvo: Vector2i = c+d
			if dist.has(alvo) or s.lay.sala_bloqueada(alvo,s.loc):
				continue
			s.pos = Farm._centro(c)
			for px in 16:
				if not s._mover_eixo(Vector2(d)):
					break
			if s.pos == Farm._centro(alvo):
				dist[alvo] = dist[c]+1
				fila.append(alvo)
	return dist

func piloto(p: Dictionary) -> void:
	var s := Farm.new()
	s.loc = "piloto"
	var sala := {"w":p.w,"h":p.h,"rows":[],"objetos":[],"estrutura":{"portas_internas":[]}}
	for linha in p.rows:
		sala.rows.append(linha.replace(" ","#"))
	for m in p.moveis:
		var pegada := []
		for y in range(m.rect[1],m.rect[3]+1):
			for x in range(m.rect[0],m.rect[2]+1):
				verificar(p.rows[y][x]=="X","Pegada "+m.id)
				pegada.append([x,y])
		sala.objetos.append({"x":0,"y":0,"bloqueia":pegada})
	s.lay.salas[s.loc] = sala
	var origem := Vector2i(p.spawn[0],p.spawn[1])
	var equipe := alcance(s,origem)
	var total := 0
	var publico := 0
	# Nas duas plantas a área b é a recepção ou o refeitório.
	for linha in p.rows:
		for celula in linha:
			if celula not in ["#", " ", "X"]:
				total += 1
			if celula in ["b","E"]:
				publico += 1
	verificar(equipe.size() == total,"Piso desconectado")
	for m in p.moveis:
		for a in m.acessos:
			var c := Vector2i(a[0],a[1])
			verificar(equipe.has(c) and alcance(s,c).has(origem),"Ida e volta "+m.id)
	for porta in p.portas:
		for xy in porta.cells:
			var c := Vector2i(xy[0],xy[1])
			verificar(equipe.has(c),"Soleira "+porta.id)
			for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
				var frente: Vector2i = c+d
				if p.rows[frente.y][frente.x] == "b":
					sala.estrutura.portas_internas.append({"acesso":"servico","frente":[frente.x,frente.y],"cells":[xy]})
	var visita := alcance(s,origem)
	verificar(visita.size() == publico,"Circulação de visitantes")
	for c in visita:
		verificar(p.rows[c.y][c.x] in ["b","E"],"Visitante na área de serviço")
	for xy in p.saida:
		verificar(visita.has(Vector2i(xy[0],xy[1])),"Saída")
	var cliente: Array = p.moveis[0].acessos[0]
	verificar(visita.has(Vector2i(cliente[0],cliente[1])),"Atendimento")
	print(p.id," equipe=",equipe.size()," público=",visita.size())

func _init() -> void:
	var pasta := ProjectSettings.globalize_path("res://")+"../Obsidian/plantas/"
	var dados = JSON.parse_string(FileAccess.get_file_as_string(pasta+"MM17_PLANTAS_AUTORAIS_V1.json"))
	var oficina: Array = dados.plantas.filter(func(p): return p.id == "oficina")
	verificar(oficina.size()==1,"Planta da oficina")
	piloto(oficina[0])
	piloto(JSON.parse_string(FileAccess.get_file_as_string(pasta+"MM27_COZINHA.json")))
	print("PLANTAS_MM27_OK" if erros == 0 else "PLANTAS_MM27_FALHA")
	quit(0 if erros==0 else 1)
