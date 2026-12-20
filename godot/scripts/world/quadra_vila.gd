extends RefCounted
## Marcenaria exterior. Tudo o que tem volume é filho de um sólido do mapa.
## O ponto de ordenação continua no pé, inclusive quando a câmera passa atrás.
const Art = preload("res://scripts/art.gd")
const MateriaisTerreno = preload("res://scripts/world/materiais_terreno.gd")
const ACESSO_LOJA = [Vector2i(47,17),Vector2i(48,17),Vector2i(48,18),Vector2i(49,17),Vector2i(50,17)]
var veneziana: Sprite2D
var meada: Sprite2D
var vaso: Sprite2D
var sacaria: Sprite2D
var recado: Sprite2D
var cofo: Sprite2D
var rede: Sprite2D
var postigo: Sprite2D
var fornada: Sprite2D
var forno_aceso: Sprite2D
var medida: Sprite2D
var fuba: Sprite2D
var ferramentas: Sprite2D
var bancadas:Array[Sprite2D]=[]
const Pesca=preload("res://scripts/sim/pescadores.gd")
const Broa=preload("res://scripts/sim/broa.gd")
var anteparos: Array[Sprite2D]=[]
var setores := {}
var setor_anterior: Array = []
var jardim: Array[Sprite2D]=[]

# Deslocamentos em pixels nativos a partir da esquerda e do chão da fachada.
static func anexar(base: Sprite2D, nome:String, x:int, y:int, corte:=Rect2()) -> Sprite2D:
	var sp:=Sprite2D.new()
	sp.texture=Art.tex("sprites/"+nome)
	sp.centered=false
	sp.position=Vector2(x,base.texture.get_height()+y)
	if corte.has_area():
		assert(Rect2(Vector2.ZERO,sp.texture.get_size()).encloses(corte),nome)
		sp.region_enabled=true
		sp.region_rect=corte
	base.add_child(sp)
	return sp

# Cobertura em duas águas. Cada metade mantém o beiral externo e a
# inclinação das telhas da oficina. Os pés ocupam a própria pilha.
static func telheiro(base:Sprite2D, largura:int, topo:int):
	for lado in 2:
		var apoio:=anexar(base,"oficina_f1",lado*(largura-4),topo+10,Rect2(5,42,4,-topo-11))
		apoio.flip_h=lado==1
		var beiral:=largura/2+2
		var telha:=anexar(base,"oficina_f1",-2+lado*beiral,topo,Rect2(0,16,beiral,21))
		telha.flip_h=lado==1

static func estrado(chao:Node2D, origem:Vector2i, colunas:int, kit:String, altura:=16):
	if kit=="naval":
		# Base da escada: as tábuas de PixelLab perdem a borda reta e se
		# assentam na terra (desgaste por coordenada, sem pixel novo).
		var fonte:=Art.tex("sprites/teo_int_piso").get_image()
		fonte.convert(Image.FORMAT_RGBA8)
		var im:=Image.create(colunas*16,altura,false,Image.FORMAT_RGBA8)
		var blocos:={}
		for i in colunas:
			im.blit_rect(fonte,Rect2i(16+(i%5)*16,80,16,altura),Vector2i(i*16,0))
			for qx in 2:
				for qy in (altura+7)/8:
					blocos[Vector2i(i*2+qx,qy)]=true
		MateriaisTerreno.desfiar_borda(im,blocos,origem.x/16+origem.y,0.55,false)
		var sp:=Sprite2D.new()
		sp.texture=ImageTexture.create_from_image(im)
		sp.position=origem
		sp.centered=false
		chao.add_child(sp)
		return
	for i in colunas:
		var sp:=Sprite2D.new()
		sp.texture=Art.tex("sprites/kit_"+kit+"_piso"+("A" if i%3!=1 else "B"))
		sp.position=origem+Vector2i(i*16,0)
		sp.centered=false
		sp.region_enabled=true
		sp.region_rect=Rect2(0,0,16,altura)
		chao.add_child(sp)

# Saia de terra sob o estrado da escada do Teo: terra batida de bordas soltas,
# feita só com o solo aprovado (grass_dirt). O estrado deixa de pousar reto
# sobre a grama e sobre a trilha.
static func saia_de_terra(chao:Node2D, area:Rect2i, semente:int):
	var terra:Image=preload("res://scripts/world/piso_rural.gd").new().tile("uuuu",false,0)
	var im:=Image.create(area.size.x,area.size.y,false,Image.FORMAT_RGBA8)
	var blocos:={}
	for y in range(0,area.size.y,12):
		for x in range(0,area.size.x,12):
			im.blit_rect(terra,Rect2i(0,0,12,12),Vector2i(x,y))
	for qx in (area.size.x+7)/8:
		for qy in (area.size.y+7)/8:
			blocos[Vector2i(qx,qy)]=true
	MateriaisTerreno.desfiar_borda(im,blocos,semente,1.5,true)
	var sp:=Sprite2D.new()
	sp.name="SaiaEstrado"
	sp.texture=ImageTexture.create_from_image(im)
	sp.centered=false
	sp.position=area.position
	chao.add_child(sp)

static func corpo(w:Object, id:String) -> Sprite2D:
	return w.objetos_nodes[id].get_child(-1)

# Carga sobre chão batido, sem levar o material de serviço para a via
# pública. Os vãos entre pilhas são parte do corredor, não novos sólidos.
static func carga(w:Object):
	var piso:=preload("res://scripts/world/piso_rural.gd").new()
	var terra:={}
	for chave in w._acabamentos().praca:
		terra[chave]=piso.leito(chave)
	var trilha:=[]
	for y in range(12,19):
		trilha.append(Vector2i(72,y))
		if y%2==1:
			trilha.append_array([Vector2i(73,y), Vector2i(74,y)])
	w._servico._piso(w.terreno,terra,trilha,w.sim.lay).self_modulate.a=0.72
	# A pedra translúcida precisa do mesmo leito de terra da praça.
	w._servico._piso(w.terreno,terra,ACESSO_LOJA,w.sim.lay)
	w._servico._piso(w.terreno,w._acabamentos().praca,
		ACESSO_LOJA,w.sim.lay)

	# Os mesmos vértices das trilhas existentes recortam os patamares.
	# O assentamento ignora água, cultivo, árvore ou célula de colisão.
	w._servico._piso(w.terreno,terra,[Vector2i(81,15),Vector2i(82,15),Vector2i(83,15),Vector2i(82,16),Vector2i(82,17),Vector2i(81,18),Vector2i(82,18),Vector2i(82,19)],w.sim.lay)
	for acesso in [
		["praca", [Vector2i(56,27),Vector2i(57,27),Vector2i(58,27),Vector2i(58,28),Vector2i(59,27)]],
		["servico", [Vector2i(73,7),Vector2i(74,7),Vector2i(75,7),Vector2i(75,8),Vector2i(76,7)]],
		["servico", [Vector2i(59,12),Vector2i(60,12),Vector2i(60,13),Vector2i(61,13)]],
		["praca", [Vector2i(68,19),Vector2i(69,19),Vector2i(70,19),Vector2i(69,20)]],
	]:
		w._servico._piso(w.terreno,terra,acesso[1],w.sim.lay).self_modulate.a=0.81
		w._servico._piso(w.terreno,w._acabamentos()[acesso[0]],acesso[1],w.sim.lay).self_modulate.a=0.72

func montar(w:Object):
	carga(w)
	# A janela de despacho fecha fora do expediente. A vitrine lateral
	# pertence à feira e continua legível mesmo após o fim do turno.
	var loja:=corpo(w,"mercearia")
	estrado(w.terreno,Vector2i(44*16,17*16-3),8,"loja",7)
	# Ilha 1712: a fachada PixelLab ja traz as caixas de produce sob o toldo; a pilha antiga de caixas cobria a porta e foi retirada.
	meada=anexar(loja,"malha_pendente_mm48",16,-35)
	meada.self_modulate=Color(1.5,0.65,0.8)
	vaso=anexar(loja,"oficio_rota_muda",112,-30)
	vaso.visible=false
	# Sacaria encostada a direita da porta, sob a placa (soleira livre).
	sacaria=anexar(loja,"oficio_rua_safra",106,-31)
	veneziana=anexar(loja,"kit_oficina_rosto",15,-33,Rect2(0,0,32,24))
	anexar(veneziana,"kit_oficina_rosto",31,-32,Rect2(0,0,8,24))
	anexar(corpo(w,"vvaral"),"mov_rural_balde",4,-28)
	# O estrado sob o peixe usa as tábuas lavadas. M04 (adendo 2): a casa do Teo foi assentada no chão
	# (soleira no nível do caminho), então o estrado e a saia de terra da escada elevada saíram.
	saia_de_terra(w.terreno,Rect2i(54*16-10,9*16-10,3*16+22,16+10),71)
	estrado(w.terreno,Vector2i(54*16,9*16-6),3,"naval")
	var teo:=corpo(w,"casa_teo")
	# A arte assentada tem 76 px (a anterior, 95): os anexos baixam 19 px de referência e o cesto pousa no chão.
	rede=anexar(teo,"oficio_rua_arrasto",61,-24)
	# O cofo repousa sob o varal, dentro da pegada do alpendre.
	cofo=anexar(teo,"cofo_redes_mm48",55,-26)
	var contato=preload("res://scripts/world/sombra.gd").new(12,3,0.24)
	contato.position=Vector2(14,25)
	cofo.add_child(contato)
	anexar(corpo(w,"vbarco"),"moirao_amarra_mm48",30,-32)
	# Bento tem dois fluxos. Balcão junto à porta e pátio de carga a leste.
	var oficina:=corpo(w,"oficina")
	estrado(w.terreno,Vector2i(64*16+2,18*16-2),7,"oficina",11)
	ferramentas=anexar(oficina,"oficio_rua_ferragens",8,-44)
	anexar(oficina,"oficio_rua_tornos",7,-23)
	# A reserva de toras (antes camada solta sobre a frente da oficina) agora e o objeto condicional v21_reserva_lenha, na lateral oeste.
	bancadas=[teo,oficina,corpo(w,"moinho"),corpo(w,"padaria"),corpo(w,"apiario")]
	for id in ["estufim","entreposto","cura"]:
		if w.objetos_nodes.has(id): bancadas.append(corpo(w,id))
	var padaria:=corpo(w,"padaria")
	# Padaria 1812 tem 7 px transparentes sob a base. A vitrine ocupa
	# x30..63 e o forno de tijolo fica à esquerda do batente (x69..85).
	postigo=anexar(padaria,"oficio_rua_postigo",30,-44,Rect2(7,0,34,23))
	anexar(padaria,"oficio_padaria_pas",19,-51,Rect2(0,0,12,33))
	# Chama da abóbada interna enquadrada na boca do forno, em escala
	# nativa. Ao terminar, o cesto aparece no apoio abaixo da vitrine.
	forno_aceso=anexar(padaria,"oficio_padaria_brasa",12,-29,Rect2(16,7,6,8))
	fornada=anexar(padaria,"oficio_rua_fornada",36,-22)
	var sombra:=preload("res://scripts/world/sombra.gd").new(14,4,0.49)
	sombra.position=Vector2(11,18)
	fornada.add_child(sombra)
	var floreira:=anexar(padaria,"oficio_rua_manjerona",88,-31)
	var apoio_vaso:=preload("res://scripts/world/sombra.gd").new(15,3,0.39)
	apoio_vaso.position=Vector2(15,24)
	floreira.add_child(apoio_vaso)
	anexar(teo,"oficio_rua_cordame",-15,-23)   # vaso no chao, ao lado da parede esquerda (antes sobre a escada elevada)
	var moinho:=corpo(w,"moinho")
	anexar(moinho,"oficio_rua_tina",62,-35)
	anexar(moinho,"oficio_rua_despejo",11,-29)
	# A medida de milho no alto da bica distingue o moinho sob carga.
	medida=anexar(moinho,"oficio_moinho_medida",8,-45)
	fuba=anexar(moinho,"oficio_rua_saca",13,-21)
	var apoio:=preload("res://scripts/world/sombra.gd").new(12,3,0.34)
	apoio.position=Vector2(10,22)
	fuba.add_child(apoio)
	for fila in [12,14,16,18]:
		estrado(w.terreno,Vector2i(73*16,(fila+1)*16-7),2,"oficina",10)
	var paiol:=corpo(w,"vlenha2")
	telheiro(paiol,28,-38)
	anexar(paiol,"oficio_rua_folhas",0,-13)
	corpo(w,"vlenha1").flip_h=true
	anexar(corpo(w,"vbarril3"),"mov_rural_balde",14,-29)
	anexar(corpo(w,"vbanco2"),"mov_oficina_escrivaninha",17,-16,Rect2(7,0,10,9))
	# O painel de madeira aproveita o pé da placa. A folha aparece com o pedido.
	var quadro:=corpo(w,"vquadro")
	anexar(quadro,"kit_oficina_rosto",-1,-29,Rect2(0,0,24,18))
	telheiro(quadro,22,-45)
	anexar(quadro,"mov_oficina_prateleira",-1,-14,Rect2(0,0,24,5))
	anexar(quadro,"mov_loja_escritorio",1,-23,Rect2(8,7,9,9))
	recado=anexar(quadro,"mov_oficina_escrivaninha",11,-24,Rect2(7,0,10,9))
	anexar(corpo(w,"vpoco"),"mov_rural_balde",0,-28)
	anteparos=[quadro,paiol,corpo(w,"vrack"),corpo(w,"vbarco"),corpo(w,"vvaral")]

	# Pequenas espécies do corredor não participam da oclusão das copas.
	for id in ["hibisco_v3","hibisco_v4","hibisco_v5","banana_v1","banana_v2","cafe_v0","cafe_v1","cafe_v2","cafe_v3","varb2"]:
		jardim.append(corpo(w,id))
	# Há edifícios até a Encosta. Manter o retângulo nativo e a regra
	# específica de cada grupo, consultando só o setor dos pés.
	setores.clear()
	setor_anterior = []
	for sp in bancadas+anteparos+jardim:
		var canto:Vector2=sp.position+sp.get_parent().position
		var tamanho:Vector2=sp.texture.get_size()
		var inicio:=Vector2i((canto-Vector2(8,44))/128.0)
		var fim:=Vector2i((canto+tamanho+Vector2(8,8))/128.0)
		for y in range(inicio.y,fim.y+1):
			for x in range(inicio.x,fim.x+1):
				var k:=Vector2i(x,y)
				if not setores.has(k): setores[k]=[[],[],[]]
				setores[k][0 if sp in bancadas else (1 if sp in anteparos else 2)].append(sp)

func atualizar(s:Object):
	if not is_instance_valid(veneziana):
		return
	veneziana.visible=not s.lay.sala_aberta("mercearia",s.minute)
	vaso.visible=s.Natureza.R.vaso(s)
	sacaria.visible=not veneziana.visible
	meada.visible=s.prog.stats.has(s.Oficio.BANHO) and not veneziana.visible
	cofo.visible=not s.vizinhos.em_casal and not s.vizinhos.presente("teo")
	postigo.visible=not s.lay.sala_aberta("padaria",s.minute)
	var forno:=Broa.estado(s,Broa.FORNO)
	var moagem:=Broa.estado(s,Broa.MOAGEM)
	forno_aceso.visible=forno==1
	fornada.visible=forno==2
	medida.visible=moagem==1
	fuba.visible=moagem==2
	ferramentas.visible=s.lay.sala_aberta("oficina",s.minute)
	# A peça do pai só volta ao varal depois da entrega. As redes da
	# casa seguem no varal até a leitura da carta de Teo.
	rede.visible=Pesca.fase(s) in [Pesca.CONVITE,Pesca.FEITO] and s.clima!="chuva"
	recado.visible=not s.pedido_ativo().is_empty()
	var setor:Array=setores.get(Vector2i(s.pos/128.0),[])
	if not is_same(setor,setor_anterior):
		for lista in setor_anterior:
			for sp in lista: sp.modulate.a=1.0
		setor_anterior=setor
	if setor.is_empty():return
	for base:Sprite2D in setor[0]:
		# O PNG pode avançar sobre a soleira só com pixels transparentes.
		# Usar a linha física do prédio para a oclusão, não o fim da imagem.
		var apoio:Vector2=base.get_parent().position
		var d:Vector2=s.pos-base.position-apoio
		var atras:bool=d.y>6 and s.pos.y<apoio.y
		base.modulate.a=0.32 if atras and d.x>=-6 and d.x<=base.texture.get_width()+6 else 1.0
	# A cabeça passa atrás do telheiro antes de os pés saírem da fileira.
	for sp:Sprite2D in setor[1]:
		var pe:Vector2=sp.position+sp.get_parent().position+Vector2(sp.texture.get_width()*0.5,sp.texture.get_height())
		var d:Vector2=pe-s.pos
		var cobre:=d.y>0 and d.y<44 and absf(d.x)<sp.texture.get_width()*0.5+5
		sp.modulate.a=0.38 if cobre else 1.0
	for sp:Sprite2D in setor[2]:
		var pe:Vector2=sp.position+sp.get_parent().position+sp.texture.get_size()*Vector2(0.5,1)
		var d:Vector2=pe-s.pos
		var cobre:=d.y>=0 and d.y<sp.texture.get_height() and absf(d.x)<sp.texture.get_width()*0.5+4
		sp.modulate.a=0.24 if cobre else 1.0
