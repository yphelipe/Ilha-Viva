extends SceneTree
## Medição da malha exterior. Executar no projeto Godot, sem gravar partidas.
const F = preload("res://scripts/sim/farm_sim.gd")
const P = preload("res://scripts/sim/perfis_carreira.gd")
const C = preload("res://scripts/sim/capitulos_origem.gd")
const G = preload("res://scripts/sim/guia_mundo.gd")
const Malha = preload("res://scripts/tests/malha_ilha.gd")
const RANCHO := Vector2i(37, 51)
const POMAR := Vector2i(24, 53)

func _nova() -> RefCounted:
	var s := F.nova_carreira_configurada(P.criar("historia", "classico", true))
	var cenario := OS.get_environment("COSTA_MM40")
	if cenario in ["feira","chuva","aves","aberta"]:
		s.day = 13 if cenario=="feira" else 1
		s.minute = 675
		s.clima = "chuva" if cenario=="chuva" else "sol"
		s.clima_forcado = s.clima
		s.galinhas = 2
		s._reconstruir_bando()
		s.lay.porteira_aberta = cenario=="aberta"
		for i in 20:
			s.tick_mundo(0.05)
		assert(cenario!="feira" or s.feira_aberta())
	return s

## Apenas a cadeia de reconstruções históricas parte das 5.434 células.
## Cada levantamento e cada marcha física têm a sua própria instância.
func _mudas() -> RefCounted:
	var s:=_nova()
	Malha.reverter(s)
	return s

func _encosta() -> RefCounted:
	var s:=_mudas()
	for nome in ["entreposto","estufim"]:
		assert(s.lay.mundo.destinos.erase(nome) and s.lay.salas.erase(nome))
		var obj:Dictionary=s.lay.objects.pop_back()
		assert(obj.id==nome)
	# Uma margem sem corte no canal. As duas marés preservam o escoamento.
	for x in range(25,37): assert(s.lay.rows[54][x]=="w" and s.lay.mundo.agua[54][x]=="S")
	var arvores:={'mb_mangueira_080': [83, 13], 'mb_jacaranda_115': [81, 13], 'mb_mangueira_117': [84, 15], 'mb_mangueira_118': [80, 16]}
	for obj in s.lay.objects:
		if arvores.has(obj.id):
			obj.x=arvores[obj.id][0]
			obj.y=arvores[obj.id][1]
	for faixa in [[58, 30, 30, 'p', 'g'], [59, 29, 30, 'p', 'g'], [60, 25, 29, 'p', 'g'], [60, 30, 34, 'p', 'g'], [61, 28, 29, 'p', 'g'], [62, 27, 28, 'p', 'g'], [63, 27, 27, 'p', 'g'], [15, 82, 82, 'p', 'g'], [16, 81, 83, 'p', 'g'], [17, 81, 83, 'p', 'g'], [55, 26, 33, 'g', 'w'], [56, 26, 33, 'g', 'w'], [57, 26, 33, 'g', 'w'], [58, 28, 32, 'g', 'w'], [59, 29, 30, 'g', 'w']]:
		var y:int=faixa[0]
		var linha:String=s.lay.rows[y]
		for x in range(faixa[1],faixa[2]+1):
			assert(linha[x]==faixa[3])
			linha=linha.left(x)+faixa[4]+linha.substr(x+1)
		s.lay.rows[y]=linha
		s.lay._rows_base[y]=linha
	s.lay._indexar()
	return s

func _serra() -> RefCounted:
	var s:=_encosta()
	assert(s.lay.mundo.destinos.size()==48 and s.lay.salas.erase("cura"))
	for id in ["orquideas","cura","terreiro_cura"]: assert(s.lay.mundo.destinos.erase(id))
	for id in ["terreiro_cura","tutor_leste","tutor_poente","cura"]:
		var obj:Dictionary=s.lay.objects.pop_back()
		assert(obj.id==id)
	for faixa in [[15,99,100],[16,100,100],[17,100,105],[18,105,106],[18,109,109],[18,112,113],[19,101,101],[19,106,112]]:
		var y:int=faixa[0]
		var linha:String=s.lay.rows[y]
		for x in range(faixa[1],faixa[2]+1):
			assert(linha[x]=="p")
			linha=linha.left(x)+"g"+linha.substr(x+1)
		s.lay.rows[y]=linha
		s.lay._rows_base[y]=linha
	s.lay._indexar()
	return s

func _foz() -> RefCounted:
	var s:=_serra()
	assert(s.lay.mundo.destinos.size()==45 and s.lay.salas.erase("apiario"))
	for id in ["cume","colmeias","apiario"]: assert(s.lay.mundo.destinos.erase(id))
	for id in ["cume","caixa_nascente","caixa_poente","apiario"]:
		var obj:Dictionary=s.lay.objects.pop_back()
		assert(obj.id==id)
	var flores:Dictionary={"mb_flor_285": [97, 8], "mb_flor_286": [100, 8], "mb_flor_289": [98, 7], "mb_flor_291": [99, 8], "mb_flor_293": [92, 11], "mb_flor_297": [96, 8], "mb_flor2_300": [100, 7], "mb_flor_301": [93, 11], "mb_flor2_302": [96, 7], "mb_flor_304": [98, 8], "mb_flor_311": [98, 6], "mb_girassol_315": [99, 7]}
	for o in s.lay.objects:
		if flores.has(o.id):
			o.x=flores[o.id][0]
			o.y=flores[o.id][1]
	for faixa in [[9, 98, 98], [10, 94, 98], [11, 94, 94], [12, 89, 92], [12, 94, 94], [13, 89, 90], [14, 90, 90], [15, 88, 90], [16, 89, 90]]:
		var y:int=faixa[0]
		var linha:String=s.lay.rows[y]
		for x in range(faixa[1],faixa[2]+1):
			assert(linha[x]=="p")
			linha=linha.left(x)+"g"+linha.substr(x+1)
		s.lay.rows[y]=linha
		s.lay._rows_base[y]=linha
	s.lay._indexar()
	return s

func _rua() -> RefCounted:
	var s:=_foz()
	assert(s.lay.mundo.destinos.size()==42)
	for id in ["mangue","salina"]:
		assert(s.lay.mundo.destinos.erase(id))
	for faixa in [[55,17,18],[56,7,10],[56,13,18],[57,6,18],[58,7,9],[58,13,14],[59,7,8],[60,7,8],[61,4,8],[62,3,9],[63,4,8],[64,6,7]]:
		var y:int=faixa[0]
		var linha:String=s.lay.rows[y]
		for x in range(faixa[1],faixa[2]+1):
			assert(linha[x] in ["p","g"])
			linha=linha.left(x)+"w"+linha.substr(x+1)
		s.lay.rows[y]=linha
		s.lay._rows_base[y]=linha
	assert(s.lay.objects.size()==1048 and s.lay.mundo.destinos.size()==40)  # +18: 5 folhosas + 12 plantas decorativas sem colisao + a reserva de toras do Bento (v21_reserva_lenha, adendo 2) v21 (tools/vila21.py) ficam no inicio da lista
	s.lay._indexar()
	return s

func _pescadores() -> RefCounted:
	var s:=_rua()
	for id in ["moinho","padaria"]:
		var objeto:Dictionary=s.lay.objects.pop_back()
		assert(objeto.id==id)
		assert(s.lay.salas.has(id) and s.lay.mundo.destinos.has(id))
		s.lay.salas.erase(id)
		s.lay.mundo.destinos.erase(id)
	var mudas:Dictionary={"jacaranda_v1": [[75, 11], [78, 10]],
		"rafia_v1": [[76, 9], [79, 9]],
		"coco_v0": [[73, 6], [78, 4]],
		"bambu_v1": [[73, 5], [78, 7]],
		"bambu_v2": [[73, 7], [71, 8]],
		"rafia_v0": [[75, 6], [77, 2]],
		"pandano_v0": [[77, 5], [79, 8]],
		"varv24": [[54, 25], [50, 26]],
		"varv25": [[58, 26], [63, 24]],
		"varv26": [[60, 23], [66, 26]],
		"costa_g28": [[57, 27], [55, 28]],
		"costa_3": [[57, 29], [61, 29]]}
	for obj in s.lay.objects:
		if not mudas.has(obj.id): continue
		var par:Array=mudas[obj.id]
		assert(obj.x==par[1][0] and obj.y==par[1][1],str([obj.id,obj.x,obj.y]))
		obj.x=par[0][0]
		obj.y=par[0][1]
		mudas.erase(obj.id)
	assert(mudas.is_empty())
	var vias:Dictionary={7: [75], 8: [74, 75], 9: [73, 74, 75], 10: [74, 75, 76], 11: [76], 12: [76], 22: [60], 23: [60, 61], 24: [61], 25: [61], 26: [61, 62], 27: [57, 58, 59, 60, 61], 28: [58, 59, 60]}
	for y in vias:
		var linha:String=s.lay.rows[y]
		for x in vias[y]:
			assert(linha[x]=="p")
			linha=linha.left(x)+"g"+linha.substr(x+1)
		s.lay.rows[y]=linha
		s.lay._rows_base[y]=linha
	s.lay._indexar()
	return s

func _retirar_fibras(s:RefCounted):
	for id in ["junco_fibras","secagem","trancado"]:
		var obj:Dictionary=s.lay.objects.pop_back()
		assert(obj.id==id)
	for i in 24:
		var obj:Dictionary=s.lay.objects.pop_back()
		assert(obj.id.begins_with("fibras_"))
	assert(s.lay.objects.size()==1019)  # +12 plantas decorativas v21 + a reserva de toras do Bento (adendo 2)
	for destino in ["secagem","trancado","juncal","ponte_fibras"]:
		assert(s.lay.mundo.destinos.has(destino))
		s.lay.mundo.destinos.erase(destino)
	for sala in ["secagem","trancado"]: s.lay.salas.erase(sala)
	var margem:=[[74,89],[72,89],[71,89],[70,91],[69,91],[69,97],[68,98],[68,91],[68,91],
		[68,90],[69,88],[70,88],[70,89],[71,89],[72,87],[74,84],[79,83]]
	var mar:=0
	for i in margem.size():
		var y:=36+i
		var linha:String=s.lay.rows[y]
		var x:int=margem[i][0]
		var n:int=margem[i][1]-x+1
		assert(not linha.substr(x,n).contains("w"))
		mar+=n
		linha=linha.left(x)+"w".repeat(n)+linha.substr(x+n)
		if y in [41,42]:
			var inicio:=98 if y==41 else 99
			assert(linha.substr(inicio,101-inicio)=="p".repeat(101-inicio))
			linha=linha.left(inicio)+"g".repeat(101-inicio)+linha.substr(101)
		s.lay.rows[y]=linha
		s.lay._rows_base[y]=linha
	assert(mar==339)
	s.lay._indexar()

## Reconstrucao somente em memoria da MM55: conserva a malha historica
## para a prova MM49 sem apagar a expansao MM56 do jogo real.
func _antes_da_ponta() -> RefCounted:
	var s := _pescadores()
	_retirar_fibras(s)
	# Remover só o lote conhecido. Uma divergência encerra a medição na origem.
	for id in ["panos_102","panos_104","panos_106","panos_105","panos_107","tinturaria"]:
		if s.lay.objects.is_empty() or s.lay.objects[-1].id!=id:
			push_error("Objeto inesperado ao reconstruir a #28, esperado "+id)
			return null
		s.lay.objects.pop_back()
	s.lay.salas.erase("tinturaria")
	s.lay.mundo.destinos.erase("tinturaria")
	# Restaurar o piso da #28 antes de aferir diferenças contra MM55.
	for elo in [[36,24,24],[37,24,24],[53,24,24],[63,36,46],[64,46,47],
			[65,47,48],[66,48,49],[62,75,75],[63,79,82],[63,91,91],[62,91,91],
			[61,91,91],[60,91,93],[56,111,118],[46,120,120],[44,116,116],
			[42,110,111],[41,108,110]]:
		var linha:String=s.lay.rows[elo[0]]
		var largura:int=elo[2]-elo[1]+1
		assert(linha.substr(elo[1],largura)=="p".repeat(largura))
		s.lay.rows[elo[0]]=linha.left(elo[1])+"g".repeat(largura)+linha.substr(elo[2]+1)
		s.lay._rows_base[elo[0]]=s.lay.rows[elo[0]]
	var cabo:=0
	while String(s.lay.objects[-1].id).begins_with("cabo_"):
		s.lay.objects.pop_back()
		cabo+=1
	assert(cabo==34)
	var perfil := [
		[35,99,106],[36,99,106],[37,99,106],[38,98,106],[39,98,107],
		[40,98,108],[41,98,107],[42,99,107],[43,100,106],[44,102,104],
		[38,113,117],[39,111,118],[40,109,121],[41,108,123],
		[42,108,124],[43,109,125],[44,110,126],[45,111,126],
		[46,113,125],[47,114,125],[48,114,124],[49,116,123],
		[50,118,123],[51,120,123],[52,120,124],[53,119,124],
		[54,119,123],[55,119,122],[56,119,122],[57,120,121],
		[52,104,113],[53,102,115],[54,100,117],[55,99,118],
		[56,98,118],[57,97,119],[58,97,120],[59,95,120],
		[60,94,121],[61,96,121],[62,98,121],[63,97,120],
		[64,98,119],[65,100,117],[66,102,115],[67,105,114]
	]
	var restituidas := 0
	for faixa in perfil:
		var y: int = int(faixa[0])
		var x: int = int(faixa[1])
		var n: int = int(faixa[2]) - x + 1
		assert(s.lay.rows[y].substr(x,n).find("w") == -1)
		var original: String = s.lay.rows[y]
		s.lay.rows[y] = original.substr(0,x) + "w".repeat(n) + original.substr(x+n)
		s.lay._rows_base[y] = s.lay.rows[y]
		restituidas += n
	var retirados := 0
	while s.lay.objects.size() > 0 and String(s.lay.objects[-1].id).begins_with("pc_"):
		s.lay.objects.pop_back()
		retirados += 1
	assert(restituidas == 322+189+83 and retirados == 18)
	assert(s.lay.objects.size() == 961 and s.lay.objects[-1].id == "triagem_pomar")
	s.lay._indexar()
	return s

func _caminhar(fim: Vector2i) -> int:
	var s := _nova()
	var guia := G.new()
	guia.marcar(s, fim)
	for n in range(320):
		var de: Vector2i = s.celula()
		if de == fim:
			return n
		var dica := guia.indicar(s)
		var dir := Vector2i.ZERO
		for d in G.RUMOS:
			if dica.contains(" · " + G.RUMOS[d] + " · "):
				dir = d
				break
		if dir == Vector2i.ZERO:
			printerr("Sem rumo em ", de, " para ", fim, " (", dica, ")")
			return -1
		for i in range(8):
			s.tick_mundo(1.0 / 32.0)
			s.mover(Vector2(dir), 1.0 / 32.0, 64.0)
		if s.loc != "fazenda" or s.celula() != de + dir or not s._pe_livre(s.pos):
			printerr("Parada em ", de, " para ", fim)
			return -1
	return -1

func _init() -> void:
	var s:=_pescadores()
	var g := G.new()
	var inicio: Vector2i = s.celula()
	g.marcar(s, inicio)
	var agua := 0
	var solidos := 0
	var fora := 0
	var portas := 0
	var soleira_tinta := 0
	var soleiras_fibras := 0
	for y in range(s.lay.h):
		for x in range(s.lay.w):
			var c := Vector2i(x, y)
			if s.lay.terreno(c) == "w":
				agua += 1
			elif s.lay.bloqueada(c):
				solidos += 1
			elif not g.distancias.has(c):
				fora += 1
				var acao: String = s.lay.gatilho(c).get("tipo", "")
				if acao == "entrar_casa" or acao.begins_with("sala:"):
					if (acao=="sala:secagem" and c==Vector2i(85,41)) or (acao=="sala:trancado" and c==Vector2i(73,47)):
						soleiras_fibras+=1
					elif acao == "sala:tinturaria" and c == Vector2i(101,41):
						soleira_tinta += 1
					else:
						portas += 1
				else:
					print("livre_fora ", c, " piso=", s.lay.terreno(c), " gatilho=", acao)
	print("BASE_PESCADORES ", s.lay.w, "x", s.lay.h, " inicio=", inicio, " dia=", s.day,
		" clima=", s.clima, " conectadas=", g.distancias.size(), " agua=", agua,
		" solidos_secos=", solidos, " livres_fora_da_busca=", fora, " portas=", portas + soleira_tinta + soleiras_fibras)
	var falhas := 0
	# Em 5b47f45 eram 4.044 células. As seis brechas sobre a água
	# antiga contam à parte das 16 linhas acrescentadas ao sul.
	if OS.get_environment("COSTA_MM40").is_empty():
		# Reindexar uma instância independente de 9cc7cee, retirando só
		# a bancada. Comparar os conjuntos, e não apenas os totais.
		var mm55 := _antes_da_ponta()
		if mm55==null:
			quit(1)
			return
		var base := G.new()
		base.marcar(mm55,inicio)
		var mm48 := _antes_da_ponta()
		if mm48==null:
			quit(1)
			return
		var ultimo: Dictionary = mm48.lay.objects.pop_back()
		if ultimo.id != "triagem_pomar" or mm48.lay.objects.size() != 960:
			falhas += 1
		mm48.lay._indexar()
		var anterior := G.new()
		anterior.marcar(mm48,inicio)
		var bancada := [Vector2i(25,4),Vector2i(26,4)]
		for c in bancada:
			if s.lay.objeto_em(c)!="triagem_pomar" or not s.lay.bloqueada(c) or not anterior.distancias.has(c):
				falhas += 1
			if not g.distancias.has(c+Vector2i.DOWN):
				falhas += 1
		var solidos_antes := 0
		var solidos_mm55 := 0
		var agua_mm55 := 0
		var diferencas := 0
		var elos_antigos := 0
		for y in range(s.lay.h):
			for x in range(s.lay.w):
				var cel := Vector2i(x,y)
				if mm48.lay.terreno(cel)!="w" and mm48.lay.bloqueada(cel):
					solidos_antes += 1
				if mm55.lay.terreno(cel)=="w":
					agua_mm55 += 1
				elif mm55.lay.bloqueada(cel):
					solidos_mm55 += 1
				if s.lay.terreno(cel)!=mm55.lay.terreno(cel):
					if mm55.lay.terreno(cel)=="w" and s.lay.terreno(cel) in ["g","p"]:
						diferencas += 1
					elif mm55.lay.terreno(cel)=="g" and s.lay.terreno(cel)=="p":
						elos_antigos += 1
					else:
						falhas += 1
				if base.distancias.has(cel) != (anterior.distancias.has(cel) and cel not in bancada):
					falhas += 1
		print("MALHA_MM49 antes=",anterior.distancias.size()," depois=",base.distancias.size()," solidos=",solidos_antes,"->",solidos_mm55)
		if anterior.distancias.size()!=4702 or base.distancias.size()!=4700:  # -5 vs 16/12 manha: 5 folhosas v21 ocupam 5 celulas do guia; M04: +4 celulas livres e adendo 2 (casa do Teo assentada: fileira acima do telhado liberada, +8 no total com a reserva do Bento bloqueando 1) (cantos de telhado de casa_teo/mercearia/oficina aparados, 4 alcançáveis; solidos -4)
			falhas += 1
		if agua_mm55!=3660 or solidos_antes!=842 or solidos_mm55!=844:
			falhas += 1
		var costa := 0
		var feira := 0
		var redes := 0
		var primeiro_mar_mm47 := [39,77,77,80,82,83,84,83,80,78,78,79,79,71,70,0]
		var primeiro_mar_mm46 := [39,41,44,49,50,52,53,54,53,51,50,42,44,44,38,0]
		var pontes := 0
		for c in anterior.distancias:
			if c.y >= 56:
				if c.x >= primeiro_mar_mm47[c.y-56]:
					redes += 1
				elif c.x >= primeiro_mar_mm46[c.y-56]:
					feira += 1
				else:
					costa += 1
			elif (c.x == 37 and c.y >= 52) or (c.x == 24 and c.y >= 54):
				pontes += 1
		var antigas := anterior.distancias.size() - costa - pontes - feira - redes
		print("MALHA_MM45 antigas=", antigas, " pontes=", pontes, " costa=", costa)
		if antigas != 4053 or pontes != 6 or costa != 337 or fora-soleira_tinta-soleiras_fibras != 12 or portas != 7 or soleira_tinta != 1 or soleiras_fibras != 2:
			falhas += 1
		print("MALHA_MM47 anteriores=", antigas + pontes + costa, " feira=", feira)
		if antigas + pontes + costa != 4396 or feira != 212:
			falhas += 1
		print("MALHA_MM48 anteriores=", antigas + pontes + costa + feira, " redes=", redes)
		if antigas + pontes + costa + feira != 4608 or redes != 94:
			falhas += 1
		if agua_mm55 + solidos_mm55 + (fora-soleira_tinta-soleiras_fibras) + base.distancias.size() != 128*72:
			falhas += 1
		# Prova adicional da MM56, sem enfraquecer nenhum numero historico.
		# Dos 46 elos, 15 já entram na conta de mar convertido da Ponta e do Cabo.
		if diferencas!=322+189+83+339 or elos_antigos!=31 or s.lay.objects.size()-mm55.lay.objects.size()!=18+34+6+27:
			falhas += 1
		var cabo:=_pescadores()
		_retirar_fibras(cabo)
		var rede:=G.new()
		rede.marcar(cabo,inicio)
		if rede.distancias.size()!=5217 or not g.distancias.has_all(rede.distancias.keys()):
			falhas+=1
		if g.distancias.size()!=5217+258 or agua!=3066-339 or solidos!=915+79+5:
			falhas += 1
		for id in ["ponta","mirante","bosque_ponta","cabo","tinturaria","ponte_fibras","secagem","trancado","juncal"]:
			var xy: Array = s.lay.mundo.destinos[id]
			if not g.distancias.has(Vector2i(int(xy[0]),int(xy[1]))):
				falhas += 1
		if agua + solidos + fora + g.distancias.size() != 128*72:
			falhas += 1
		print("MALHA_PONTA_E_CABO elos=",elos_antigos," celulas=",diferencas," objetos=",s.lay.objects.size()-mm55.lay.objects.size(),
			" destinos=",s.lay.mundo.destinos.size()," caminho=",g.distancias.size())

	var antiga:=s
	var anterior_broa:=g
	s=_rua()
	g=G.new()
	g.marcar(s,inicio)
	var menos:=0
	var mais:=0
	for y in s.lay.h:
		for x in s.lay.w:
			var c:=Vector2i(x,y)
			var antes:bool=anterior_broa.distancias.has(c)
			var agora:bool=g.distancias.has(c)
			if antes==agora: continue
			if antes: menos+=1
			else: mais+=1
			var lado=s if antes else antiga
			if not lado.lay.bloqueada(c) and not lado.lay.gatilho(c).get("tipo","").begins_with("sala:"):
				print("SEM_CAUSA ",c)
				falhas+=1
	print("MALHA_BROA antes=",anterior_broa.distancias.size()," menos=",menos," mais=",mais," agora=",g.distancias.size())
	if OS.get_environment("COSTA_MM40").is_empty():
		# 15/12/2026: Casa das Poedeiras PixelLab (empena, 92x67): a pegada medida por pixels bloqueia 21 celulas (antes 23: dy=-3 dx 0 e 5 nao tem pixel), entao as malhas historicas ganham 2 celulas alcancaveis.
		if menos!=49 or mais!=5 or g.distancias.size()!=5431: falhas+=1
		if s.lay.mundo.destinos.size()!=40: falhas+=1
	var antes_foz:=g
	s=_foz()
	g=G.new()
	g.marcar(s,inicio)
	print("MALHA_MANGUE antes=",antes_foz.distancias.size()," atual=",g.distancias.size())
	if OS.get_environment("COSTA_MM40").is_empty():
		if not g.distancias.has_all(antes_foz.distancias.keys()): falhas+=1
		if g.distancias.size()!=5431+53 or s.lay.mundo.destinos.size()!=42: falhas+=1
		for id in s.lay.mundo.destinos:
			var ponto:Array=s.lay.mundo.destinos[id]
			if not g.distancias.has(Vector2i(ponto[0],ponto[1])): falhas+=1
	var antes_serra:=g
	s=_serra()
	g=G.new()
	g.marcar(s,inicio)
	print("MALHA_SERRA antes=",antes_serra.distancias.size()," atual=",g.distancias.size())
	if OS.get_environment("COSTA_MM40").is_empty():
		for c in antes_serra.distancias:
			if g.distancias.has(c): continue
			if not s.lay.bloqueada(c) and c!=Vector2i(98,9): falhas+=1
		if g.distancias.size()!=5458 or s.lay.mundo.destinos.size()!=45: falhas+=1
	var antes_cura:=g
	s=_encosta()
	g=G.new()
	g.marcar(s,inicio)
	print("MALHA_ENCOSTA antes=",antes_cura.distancias.size()," atual=",g.distancias.size())
	if OS.get_environment("COSTA_MM40").is_empty():
		for c in antes_cura.distancias:
			if not g.distancias.has(c) and not s.lay.bloqueada(c) and c!=Vector2i(109,18): falhas+=1
		if g.distancias.size()!=5458-24-1 or s.lay.mundo.destinos.size()!=48: falhas+=1
		for xy in s.lay.mundo.destinos.values():
			if not g.distancias.has(Vector2i(xy[0],xy[1])): falhas+=1
	var anterior:=g
	s=_mudas()
	g=G.new()
	g.marcar(s,inicio)
	print("MALHA_MUDAS antes=",anterior.distancias.size()," atual=",g.distancias.size())
	if OS.get_environment("COSTA_MM40").is_empty():
		if g.distancias.size()!=5434 or s.lay.mundo.destinos.size()!=50: falhas+=1
		for xy in s.lay.mundo.destinos.values():
			if not g.distancias.has(Vector2i(xy[0],xy[1])): falhas+=1
		for c in anterior.distancias:
			if not g.distancias.has(c) and not s.lay.bloqueada(c) and c!=Vector2i(82,15):
				print("PERDA ",c)
				falhas+=1
	# Restaurar o jogo inteiro antes de medir a ida, a volta e os passos.
	# A porteira aberta do ensaio opcional usa uma malha diferente.
	var mudas: Dictionary = g.distancias
	s=_nova()
	assert(s.celula()==inicio)
	g=G.new()
	g.marcar(s,inicio)
	if OS.get_environment("COSTA_MM40").is_empty():
		Malha.conferir(s,g.distancias)
		assert(s.lay.mundo.destinos.size()==50)
		for xy in s.lay.mundo.destinos.values():
			assert(g.distancias.has(Vector2i(xy[0],xy[1])),str(xy))
	print("MALHA_TRILHAS antes=",mudas.size()," atual=",g.distancias.size()," destinos=",s.lay.mundo.destinos.size())
	var pontos := {"foz_diario": C.PONTOS[1].celula, "entrada_rancho": RANCHO, "entrada_pomar": POMAR}
	var referencia := {"foz_diario":63, "entrada_rancho":72, "entrada_pomar":61, "rancho":73, "foz":62, "pomar":50, "travessia":79, "viveiro":76, "entregas":82, "baixio":105, "banca_mares":115, "mesa_mares":121}
	for id in ["rancho", "foz", "pomar", "travessia", "viveiro", "entregas", "baixio", "banca_mares", "mesa_mares", "casa_redes", "ponta", "mirante", "bosque_ponta", "tinturaria","ponte_fibras","secagem","trancado","juncal","moinho","padaria","mangue","salina","colmeias","cume","apiario","orquideas","cura","terreiro_cura","estufim","entreposto"]:
		var xy: Array = s.lay.mundo.destinos[id]
		pontos[id] = Vector2i(xy[0], xy[1])
	# As referências do viveiro e da feira continuam válidas nas duas
	# plantas. Os quatro marcos novos são testados só na ilha em produção.
	if OS.get_environment("COSTA_MM40").is_empty():
		for id in referencia:
			assert(mudas.get(pontos[id],-1)==referencia[id],id)
	pontos.merge({"gruta":Vector2i(107,4), "cachoeira":Vector2i(112,5),
			"farol":Vector2i(124,62), "pier":Vector2i(123,66)})
	referencia.merge({"gruta":111, "cachoeira":117, "farol":172, "pier":175})
	for id in pontos:
		var fim: Vector2i = pontos[id]
		var volta := G.new()
		volta.marcar(s, fim)
		var passos := int(g.distancias.get(fim, -1))
		var marcha := _caminhar(fim)
		if OS.get_environment("COSTA_MM40").is_empty() and referencia.has(id) and referencia[id] != passos:
			falhas += 1
		if passos < 0 or passos != int(volta.distancias.get(inicio, -1)) or marcha < passos:
			falhas += 1
		print(id, " ", fim, " guia=", passos, " caminhada=", marcha)
	for par in [["rancho", RANCHO], ["pomar", POMAR], ["foz_diario", POMAR], ["entrada_pomar", RANCHO]]:
		var guia := G.new()
		guia.marcar(s, par[1])
		print(par[0], " ate ", par[1], " guia=", guia.distancias.get(pontos[par[0]], -1))
	for entrada in [RANCHO, POMAR]:
		for x in range(entrada.x - 1, entrada.x + 2):
			var borda := Vector2i(x, entrada.y)
			print("margem ", borda, " piso=", s.lay.terreno(borda), " objeto=", s.lay.objeto_em(borda),
				" livre=", g.distancias.has(borda), " agua_ao_sul=", s.lay.terreno(borda + Vector2i.DOWN) == "w")
		var agua_ate_borda := 0
		for y in range(entrada.y + 1, s.lay.h):
			if s.lay.terreno(Vector2i(entrada.x, y)) != "w":
				break
			agua_ate_borda += 1
		print("Sul de ", entrada, " agua_consecutiva=", agua_ate_borda)
	for c in [Vector2i(20, 51), Vector2i(20, 54), Vector2i(27, 51), Vector2i(33, 51), Vector2i(41, 47)]:
		print("referencia ", c, " piso=", s.lay.terreno(c), " objeto=", s.lay.objeto_em(c), " bloqueada=", s.lay.bloqueada(c))
	print("BASE_COSTA_FIM falhas=", falhas)
	quit(falhas)
