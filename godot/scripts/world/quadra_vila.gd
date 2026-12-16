extends RefCounted
## Marcenaria exterior. Tudo o que tem volume é filho de um sólido do mapa.
## O ponto de ordenação continua no pé, inclusive quando a câmera passa atrás.
const Art = preload("res://scripts/art.gd")
const MateriaisTerreno = preload("res://scripts/world/materiais_terreno.gd")
const ACESSO_LOJA = [Vector2i(47,17),Vector2i(48,17),Vector2i(48,18),Vector2i(49,17),Vector2i(50,17)]
var veneziana: Sprite2D
var reserva: Sprite2D
var meada: Sprite2D
var vaso: Sprite2D
var sacaria: Sprite2D
var recado: Sprite2D
var cofo: Sprite2D
var rede: Sprite2D
var postigo: Sprite2D
var fornada: Sprite2D
var fuba: Sprite2D
var ferramentas: Sprite2D
var bancadas:Array[Sprite2D]=[]
const Pesca=preload("res://scripts/sim/pescadores.gd")
const Broa=preload("res://scripts/sim/broa.gd")
var anteparos: Array[Sprite2D]=[]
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

# Reutiliza a madeira da própria fachada PixelLab, sem
# alterar o PNG, a escala, o pivô de oclusão ou a célula da porta.
static func fachada_terrea(fonte:Image) -> Image:
	if fonte.get_size()!=Vector2i(108,95):
		push_error("Rever recortes da fachada de Teo")
		return fonte
	var casa:=Image.create(108,95,false,fonte.get_format())
	casa.blit_rect(fonte,Rect2i(0,0,108,77),Vector2i(0,18))
	# Retira o corrimão, recompõe o revestimento e fecha o rodapé.
	casa.blit_rect(fonte,Rect2i(48,45,10,13),Vector2i(19,63))
	casa.blit_rect(fonte,Rect2i(48,58,10,14),Vector2i(19,76))
	casa.blit_rect(fonte,Rect2i(45,63,13,9),Vector2i(6,81))
	casa.blit_rect(fonte,Rect2i(31,72,24,5),Vector2i(5,90))
	casa.blit_rect(fonte,Rect2i(5,46,1,14),Vector2i(5,76))
	return casa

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
	# Lote 21: a fachada PixelLab ja traz as caixas de produce sob o toldo; a pilha antiga de caixas cobria a porta e foi retirada.
	meada=anexar(loja,"malha_pendente_mm48",16,-35)
	meada.self_modulate=Color(1.5,0.65,0.8)
	vaso=anexar(loja,"oficio_rota_muda",112,-30)
	vaso.visible=false
	# Sacaria encostada a direita da porta, sob a placa (soleira livre).
	sacaria=anexar(loja,"oficio_rua_safra",100,-27)
	veneziana=anexar(loja,"kit_oficina_rosto",17,-35,Rect2(0,0,32,24))
	anexar(veneziana,"kit_oficina_rosto",31,-32,Rect2(0,0,8,24))
	# A divisa ocupa só as três células já sólidas do varal da loja.
	var varal:=corpo(w,"vvaral")
	var divisa:=Node2D.new()
	divisa.show_behind_parent=true
	varal.add_child(divisa)
	w._linha_cerca(divisa,Art.tex("sprites/cerca_h"),varal.texture.get_height()-17,48)
	anexar(varal,"mov_rural_balde",4,-28)
	# Tábuas só no secador. A casa assenta diretamente na terra.
	saia_de_terra(w.terreno,Rect2i(54*16-10,9*16-10,3*16+22,16+10),71)
	saia_de_terra(w.terreno,Rect2i(58*16-2,11*16-6,112,14),72)
	estrado(w.terreno,Vector2i(54*16,9*16-6),3,"naval")
	var teo:=corpo(w,"casa_teo")
	teo.texture=ImageTexture.create_from_image(fachada_terrea(teo.texture.get_image()))
	rede=anexar(teo,"oficio_rua_arrasto",61,-28)
	cofo=anexar(corpo(w,"vrack"),"teo_int_cesto",25,-19)
	anexar(corpo(w,"vbarco"),"moirao_amarra_mm48",30,-32)
	# Bento tem dois fluxos. Balcão junto à porta e pátio de carga a leste.
	var oficina:=corpo(w,"oficina")
	estrado(w.terreno,Vector2i(64*16+2,18*16-2),7,"oficina",11)
	ferramentas=anexar(oficina,"oficio_rua_ferragens",10,-35)
	reserva=anexar(corpo(w,"vlenha1"),"lenha_f1",0,-32)
	bancadas=[teo,oficina,corpo(w,"moinho"),corpo(w,"padaria")]
	var padaria:=corpo(w,"padaria")
	postigo=anexar(padaria,"oficio_rua_postigo",12,-31)
	# O balcão da fornada avança cinco pixels a partir do rodapé.
	# A sombra cai sobre a pedra, separada das fatias na vitrine.
	fornada=anexar(padaria,"oficio_rua_fornada",50,-15)
	var sombra:=preload("res://scripts/world/sombra.gd").new(14,4,0.49)
	sombra.position=Vector2(11,18)
	fornada.add_child(sombra)
	anexar(padaria,"oficio_rua_manjerona",0,-24)
	var moinho:=corpo(w,"moinho")
	anexar(moinho,"oficio_rua_tina",75,-32)
	anexar(moinho,"oficio_rua_despejo",10,-28)
	fuba=anexar(moinho,"oficio_rua_saca",13,-18)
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

func atualizar(s:Object):
	if not is_instance_valid(veneziana):
		return
	veneziana.visible=not s.lay.sala_aberta("mercearia",s.minute)
	vaso.visible=s.Natureza.R.vaso(s)
	sacaria.visible=not veneziana.visible
	meada.visible=s.prog.stats.has(s.Oficio.BANHO) and not veneziana.visible
	reserva.visible=int(s.entregas.get("ampliacao",0))==0
	cofo.visible=not s.vizinhos.em_casal and not s.vizinhos.presente("teo")
	postigo.visible=not s.lay.sala_aberta("padaria",s.minute)
	fornada.visible=Broa.estado(s,Broa.FORNO)==2
	fuba.visible=Broa.estado(s,Broa.MOAGEM)==2
	ferramentas.visible=s.lay.sala_aberta("oficina",s.minute)
	# A peça do pai só volta ao varal depois da entrega. As redes da
	# casa seguem no varal até a leitura da carta de Teo.
	rede.visible=Pesca.fase(s) in [Pesca.CONVITE,Pesca.FEITO] and s.clima!="chuva"
	for base in bancadas:
		var d:Vector2=s.pos-base.position-base.get_parent().position
		var atras:=d.y>6 and d.y<base.texture.get_height()
		base.modulate.a=0.32 if atras and d.x>=-6 and d.x<=base.texture.get_width()+6 else 1.0
	recado.visible=not s.pedido_ativo().is_empty()
	# A cabeça passa atrás do telheiro antes de os pés saírem da fileira.
	for sp in anteparos:
		var pe:Vector2=sp.position+sp.get_parent().position+Vector2(sp.texture.get_width()*0.5,sp.texture.get_height())
		var d:Vector2=pe-s.pos
		var cobre:=d.y>0 and d.y<44 and absf(d.x)<sp.texture.get_width()*0.5+5
		sp.modulate.a=0.38 if cobre else 1.0
	for sp in jardim:
		var pe:Vector2=sp.position+sp.get_parent().position+sp.texture.get_size()*Vector2(0.5,1)
		var d:Vector2=pe-s.pos
		var cobre:=d.y>=0 and d.y<sp.texture.get_height() and absf(d.x)<sp.texture.get_width()*0.5+4
		sp.modulate.a=0.24 if cobre else 1.0
