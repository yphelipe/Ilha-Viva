extends RefCounted
## Marcenaria exterior. Tudo o que tem volume é filho de um sólido do mapa.
## O ponto de ordenação continua no pé, inclusive quando a câmera passa atrás.
const Art = preload("res://scripts/art.gd")
const ACESSO_LOJA = [Vector2i(47,17),Vector2i(48,17),Vector2i(48,18),Vector2i(49,17),Vector2i(50,17)]
var veneziana: Sprite2D
var reserva: Sprite2D
var meada: Sprite2D
var sacaria: Sprite2D
var recado: Sprite2D
var cofo: Sprite2D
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
	for i in colunas:
		var sp:=Sprite2D.new()
		sp.texture=Art.tex("sprites/teo_int_piso") if kit=="naval" else Art.tex("sprites/kit_"+kit+"_piso"+("A" if i%3!=1 else "B"))
		sp.position=origem+Vector2i(i*16,0)
		sp.centered=false
		sp.region_enabled=true
		sp.region_rect=Rect2(16+(i%5)*16,80,16,altura) if kit=="naval" else Rect2(0,0,16,altura)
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

func montar(w:Object):
	carga(w)
	# A janela de despacho fecha fora do expediente. A vitrine lateral
	# pertence à feira e continua legível mesmo após o fim do turno.
	var loja:=corpo(w,"mercearia")
	estrado(w.terreno,Vector2i(44*16,17*16-3),8,"loja",7)
	anexar(loja,"mov_loja_caixas",65,-31,Rect2(0,16,14,31))
	meada=anexar(loja,"malha_pendente_mm48",16,-35)
	meada.self_modulate=Color(1.5,0.65,0.8)
	sacaria=anexar(loja,"oficio_rua_safra",53,-27)
	veneziana=anexar(loja,"kit_oficina_rosto",17,-35,Rect2(0,0,32,24))
	anexar(veneziana,"kit_oficina_rosto",31,-32,Rect2(0,0,8,24))
	anexar(corpo(w,"vvaral"),"mov_rural_balde",4,-28)
	# O estrado sob o peixe e a pequena varanda usam as mesmas tábuas lavadas.
	estrado(w.terreno,Vector2i(54*16,9*16-6),3,"naval")
	estrado(w.terreno,Vector2i(58*16+4,11*16-2),6,"naval")
	var teo:=corpo(w,"casa_teo")
	anexar(teo,"casa_teo_v2",20,-1,Rect2(20,88,30,5))
	anexar(teo,"malha_pendente_mm48",64,-34)
	cofo=anexar(teo,"teo_int_cesto",57,-17)
	anexar(corpo(w,"vbarco"),"moirao_amarra_mm48",30,-32)
	# Bento tem dois fluxos. Balcão junto à porta e pátio de carga a leste.
	var oficina:=corpo(w,"oficina")
	estrado(w.terreno,Vector2i(64*16+2,18*16-2),7,"oficina",11)
	anexar(oficina,"oficina_f1",80,-1,Rect2(80,84,28,5))
	anexar(oficina,"mov_oficina_painel_serra",7,-47)
	anexar(oficina,"mov_oficina_janela",54,-47,Rect2(0,0,29,37)).self_modulate=Color(0.82,0.72,0.61)
	anexar(oficina,"mov_oficina_bancada",8,-25)
	reserva=anexar(oficina,"lenha_f1",53,-24)
	for fila in [12,14,16,18]:
		estrado(w.terreno,Vector2i(73*16,(fila+1)*16-7),2,"oficina",10)
	var paiol:=corpo(w,"vlenha2")
	telheiro(paiol,28,-38)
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
	sacaria.visible=not veneziana.visible
	meada.visible=s.prog.stats.has(s.Oficio.BANHO) and not veneziana.visible
	reserva.visible=int(s.entregas.get("ampliacao",0))==0
	cofo.visible=not s.vizinhos.em_casal and not s.vizinhos.presente("teo")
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
