extends SceneTree
## Isola o mesmo nó que a fazenda e a mercearia desenham. A referência fixa
## e a zebu passam pela mesma câmera. A diferença entre as duas posições de
## tela só pode mudar quando o casco sai do chão ou muda a vista do animal.
const Marcha := preload("res://scripts/world/marcha_zebu.gd")
const Sombra := preload("res://scripts/world/sombra.gd")
const DIRECOES := {"east":Vector2.RIGHT, "south":Vector2.DOWN, "west":Vector2.LEFT, "north":Vector2.UP}
var z := Marcha.new()
var pe := Node2D.new()
var ponto := Node2D.new()
var sp := Sprite2D.new()
var sombra := Sombra.new()
var tela := DisplayServer.get_name() != "headless"
var travas := 0
var pixels := 0
var quadros := 0
var desvio := 0.0
var pico := 0.0
var erros := 0
var projecao := 0.0
var apoio_curva := 0.0

func _init() -> void:
	call_deferred("provar")

func exigir(certo: bool, motivo: String) -> void:
	if not certo:
		erros += 1
		if erros <= 12: push_error(motivo)

func tela_do(no: Node2D) -> Vector2:
	return no.get_global_transform_with_canvas().origin

func testar_pixels() -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	exigir(img.get_size() == Vector2i(585,270), "Tamanho de prova fora de 1×")
	exigir(img.get_pixel(0,0).a < 0.1, "A câmera não isolou o fundo transparente")
	var acertos := 0
	for j in 4:
		var alvo := Vector2i(tela_do(pe)) + z.cascos[j]
		var c := img.get_pixelv(alvo)
		# O fundo transparente e a sombra nunca dão alfa opaco.
		if c.a > 0.95:
			acertos += 1
			pixels += 1
	exigir(acertos == 4, "Sola sem tinta em %s %s" % [z.rumo,z.cascos])
	quadros += 1

func reta(rumo: String, hz: int) -> void:
	var dt := 1.0/hz
	var pos := Vector2(292,145)
	z.reiniciar()
	pe.position = pos
	z.animar(sp,sombra,pos,rumo,dt)
	var antes := {}
	var ultimos := {}
	var pousos := [0,0,0,0]
	var ultimo := -1
	var ordem := 0
	var total := 0.0
	var direcao: Vector2 = DIRECOES[rumo]
	var fim := int(hz*3.5)
	for i in fim + hz:
		# Andar a 14 px/s, desacelerar até parar em 1,5 s e esperar um segundo.
		var v := 14.0 * clampf((fim-i)/(1.5*hz),0.0,1.0)
		var seg := pos + direcao*(v*dt)
		total += pos.distance_to(seg)
		pos = seg
		pe.position = pos.round()
		root.canvas_transform = Transform2D(0,Vector2(i%31, i%7))
		z.animar(sp,sombra,pos,rumo,dt)
		exigir(z.rumo == rumo and sp.scale == Vector2.ONE and sp.position.y == -44, "Pose fora do eixo")
		exigir(absf(z.andou-total)<0.001, "A fase avançou fora da distância física")
		exigir(i < fim or z.indice == -1, "A fase continuou durante a pausa")
		exigir(z.apoios.count(true) >= 2, "Animal sem dois apoios %d Hz, quadro %d" % [hz,i])
		for j in 4:
			var solo := tela_do(pe) + Vector2(z.cascos[j]) - tela_do(ponto)
			if ultimos.has(j) and hz == 20:
				pico = maxf(pico,solo.distance_to(ultimos[j]))
			ultimos[j] = solo
			if not z.apoios[j]:
				antes.erase(j)
			elif antes.has(j):
				travas += 1
				desvio = maxf(desvio,solo.distance_to(antes[j]))
			else:
				antes[j] = solo
				if i > 0 and i < fim and hz >= 10:
					pousos[j] += 1
					if ultimo >= 0:
						exigir((ultimo+1)%4 == j, "Sequência de pouso inválida")
					ultimo = j
					ordem += 1
		if tela and hz == 20 and (i < 30 or i in range(fim-3,fim+6)):
			await testar_pixels()
	if hz >= 10: exigir(pousos.min() >= 3 and ordem >= 12, "Faltou um casco em %s" % rumo)
	exigir(z.apoios.count(true) == 4 and (rumo == "north" or not sp.region_enabled), "Repouso incompleto")

func curvas() -> void:
	z.reiniciar()
	var pos := Vector2(240,135)
	z.animar(sp,sombra,pos,"east",0.05)
	var acumulado := 0.0
	for d in ["east","south","west","north","south"]:
		for i in 7:
			var anterior := z.rumo
			var casco := z.cascos.duplicate()
			var apoiado := z.apoios.duplicate()
			var pe_antes := pos.round()
			var proxima: Vector2 = pos + DIRECOES[d]*0.7
			acumulado += pos.distance_to(proxima)
			pos = proxima
			z.animar(sp,sombra,pos,d,0.05)
			exigir(z.apoios.count(true) >= 2,"Dois apoios mantidos na curva")
			for j in 4:
				var diferenca := (pos.round()+Vector2(z.cascos[j])).distance_to(pe_antes+Vector2(casco[j]))
				if anterior != z.rumo:
					# Mudança de projeção no plano 2D. Não é o mesmo recorte de casco.
					projecao = maxf(projecao,diferenca)
				elif i > 0 and apoiado[j] and z.apoios[j]:
					apoio_curva = maxf(apoio_curva,diferenca)
			if d == "south" and i == 0 and acumulado > 19:
				exigir(z.rumo in ["east","west"],"Inversão de 180° sem passagem pelo perfil")
			exigir(absf(acumulado-z.andou)<0.001,"Curva perdeu a fase")
		exigir(z.rumo == d,"Não completou a curva para "+d)
	for i in 12:
		pos += Vector2(0.5,0.5+(0.02 if i%2 else -0.02))
		z.animar(sp,sombra,pos,"south",0.05)
		exigir(z.rumo=="south","Tremor na diagonal")

func provar() -> void:
	root.transparent_bg = true
	root.add_child(ponto)
	ponto.position = Vector2(254,110)
	root.add_child(pe)
	pe.add_child(sombra)
	pe.add_child(sp)
	for rumo in DIRECOES:
		for hz in [4,10,20,60]:
			await reta(rumo,hz)
	curvas()
	exigir(travas > 1000 and desvio < 0.001,"Desvio no apoio de %.2f px" % desvio)
	exigir(apoio_curva < 0.001,"Casco mudou de terreno no trecho da curva")
	exigir(projecao > 0 and projecao < 16,"Salto de uma célula na troca da vista")
	exigir(pico <= 3.5,"Salto na passada a 20 Hz de %.2f px" % pico)
	print("M10_MARCHA_OK" if erros==0 else "M10_MARCHA_FALHA"," testes=",travas," desvio_px=",desvio," pico_px=",pico," quadros=",quadros," solas=",pixels," apoio_na_curva_px=",apoio_curva," reprojecao_px=",projecao," erros=",erros)
	quit(int(erros > 0))
