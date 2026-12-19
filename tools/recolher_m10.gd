extends "carreira_m10.gd"
## Regressão noturna com o save real salvo por carreira_m10.gd em M10_SLOTS.
## ROTA_AVATAR e M10_RETORNO obrigatórios. M10_OUT recebe as vistas a 1×.
const Rebanho := preload("res://scripts/sim/rebanho.gd")
const Pegada := preload("res://scripts/sim/pegada.gd")
const OBSERVATORIO := Vector2i(8,34)
const MINUTOS_POR_PASSO := Farm.Defs.MIN_PER_SECOND * PASSO
const VELOCIDADE := 14.0 # px/s de caminhada normal, sem acelerar a viagem para o celeiro
const EPS := 0.001
var recolheu := false

func centro_baia(c:Vector2i)->Vector2:
	# O rebanho usa o centro geométrico. Farm._centro apoia pés humanos 6 px abaixo.
	return (Vector2(c)+Vector2(0.5,0.5))*Farm.Defs.TILE

func rodar():
	assert(FileAccess.file_exists(OS.get_environment("M10_RETORNO")))
	# Mantém as duas compras, cancelamento, duplo toque e recargas da carreira.
	await super.rodar()
	# A compra pode ter passado mesmo se o recolhimento falhou.
	if not recolheu:quit(1)

func ver_animais():
	await super.ver_animais()
	assert(recargas==2 and s.obras.celeiro.lote=="sul_a")
	await ate(OBSERVATORIO)
	var alvos:Array=s.rebanho.pontos_abrigo
	assert(Vector2i(6,32) in alvos and Vector2i(11,32) in alvos)
	for c in alvos:
		assert(centro_baia(c).distance_to(s.pos)>Rebanho.DIST_AFASTAR)
	assert(not s.rebanho.corredor.has(OBSERVATORIO))
	var dia:=s.day
	var inicio:=s.minute
	var zebu:Dictionary=s.rebanho.donos[0]
	var anterior:Vector2=zebu.pos
	var ultimo:=Vector2i(anterior)/Farm.Defs.TILE
	assert(s.rebanho.cells.has(ultimo) and not s.bando.birds[0].abrigada)
	var maior:=0.0
	var distancia:=0.0
	var colisoes:=0
	var entradas:=0
	var chegada:=-1.0
	var repouso:=-1.0
	var partida:=-1.0
	var origem:=Vector2.ZERO
	var contagem:=0
	print("M10_ESPERA ",avatar," dia=",dia," minuto=",inicio," ponto=",s.celula()," zebu=",anterior," alvos=",alvos)
	while s.minute+MINUTOS_POR_PASSO<Farm.Defs.DAY_END_MIN:
		var hora:=s.minute
		marcha()
		contagem+=1
		assert(s.day==dia and absf(s.minute-hora-MINUTOS_POR_PASSO)<EPS)
		assert(s.celula()==OBSERVATORIO and s.gado.size()==1 and s.galinhas==1)
		assert(s.entregas.is_empty() and zebu.ativo and not s.rebanho.donos[1].ativo)
		var pos:Vector2=zebu.pos
		var passo:=pos.distance_to(anterior)
		maior=maxf(maior,passo)
		var celula:=Vector2i(pos)/Farm.Defs.TILE
		if not s.rebanho._mov_livre(zebu,pos) or Pegada.zebu(pos).intersects(Pegada.humano(s.pos)):
			colisoes+=1
			if colisoes==1:print("M10_COLISAO ",hora," ",pos)
		if partida<0 and not s.rebanho.cells.has(celula):
			partida=hora
			origem=anterior
			print("M10_SAIDA_PASTO ",hora," ",anterior)
		if partida>=0:distancia+=passo
		if celula in alvos:
			if ultimo not in alvos:
				entradas+=1
				chegada=s.minute
				print("M10_CHEGOU ",s.hora_texto()," minuto=",chegada," baia=",celula," vez=",entradas)
			if repouso<0 and pos.distance_to(centro_baia(celula))<=EPS:
				repouso=s.minute
				var corpo:Node2D=m.world._zebus[s.rebanho.animais.size()].no
				assert(corpo.is_visible_in_tree() and corpo.position==pos.round())
				assert(root.get_visible_rect().has_point(corpo.get_global_transform_with_canvas().origin))
				await registrar(avatar+"_baia")
		if repouso>=0:assert(celula in alvos and pos.distance_to(centro_baia(celula))<=EPS)
		anterior=pos
		ultimo=celula
		if contagem%160==0:await process_frame
	await registrar(avatar+"_fim_da_noite")
	print("M10_NOITE ",avatar," minuto=",s.minute," celula=",ultimo," entradas=",entradas," partida=",partida," chegada=",chegada," repouso=",repouso," percurso_px=",distancia," maior_passo=",maior," colisoes=",colisoes," ave=",s.bando.birds[0].abrigada)
	assert(entradas==1 and ultimo in alvos and partida>=inicio and repouso>=chegada)
	assert(distancia>=origem.distance_to(anterior)-EPS and maior<=PASSO*VELOCIDADE+EPS and colisoes==0)
	assert(s.bando.birds[0].abrigada and s.rebanho.estado_rotina(zebu)=="Descanso")
	assert(s.minute>=Farm.Defs.DAY_END_MIN-MINUTOS_POR_PASSO)
	recolheu=true
	print("M10_RECOLHER_OK ",avatar," dia=",dia," chegada=",chegada," deslocamento_s=",(repouso-partida)/Farm.Defs.MIN_PER_SECOND," passos=",contagem)
