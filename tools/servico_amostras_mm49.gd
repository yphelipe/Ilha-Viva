extends "vistas_fazenda_mm49.gd"
## A mesma folha serve a duas visitas mutuamente exclusivas. Carregamento
## externo, sem redimensionar nem inserir no pacote até a aprovação.
const R=F.Frutos
const FOCO=Vector2(816,288)
func agir(c:Vector2i,tipo:String):
	s.pos=F._centro(c+Vector2i.DOWN)
	s.facing="cima"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	assert(s.contexto().tipo=="frutos_"+tipo and s.usar().ok)

func rodar():
	root.content_scale_size=Vector2i(576,324)
	var folha:=Image.load_from_file(OS.get_environment("PILOTO49"))
	assert(folha.get_size()==Vector2i(46,15))
	assert(not folha.get_region(Rect2i(20,0,3,15)).get_used_rect().has_area())
	for entrega in [true,false]:
		var nome:="servico_cafe_mm49" if entrega else "servico_cafe_mm49_bilhete"
		s=F.new()
		s.day=67
		s.inv.laranja=2
		agir(R.TRIAGEM,"triar")
		agir(R.CESTA,"levar")
		agir(R.BANCA,"expor")
		if entrega:
			agir(R.PEDIDO,"entregar")
		else:
			agir(R.BANCA,"vender")
			agir(R.BANCA,"vender")
		s.dormir(false)
		s.loc="fazenda"
		s.minute=675
		s.clima="sol"
		s.energy-=20
		s.inv.ovo=2
		s.pos=F._centro(Vector2i(53,20))
		s.facing="cima"
		if not entrega:
			w=W.new()
		root.add_child(w)
		w.iniciar(s)
		w.clima_view.set_process(false)
		var p:=Sprite2D.new()
		p.texture=ImageTexture.create_from_image(folha)
		p.centered=false
		p.region_enabled=true
		p.region_rect=Rect2i(0,0,20,15) if entrega else Rect2i(23,0,23,15)
		p.position=Vector2(886,305)
		p.offset=Vector2(-floori(p.region_rect.size.x/2),-31)
		w.mundo.add_child(p)
		assert(R.cafe_aberto(s))
		await foto(nome,FOCO)
		s.pos=F._centro(R.PEDIDO+Vector2i.DOWN)
		await foto(nome+"_perto",FOCO)
		var saldo:int=s.gold
		var energia:int=s.energy
		if entrega:
			agir(R.PEDIDO,"geleia")
			assert(s.energy==energia+18 and s.gold==saldo)
		else:
			agir(R.PEDIDO,"bilhete")
			assert(s.inv.ovo==2 and s.gold==saldo)
			agir(R.PEDIDO,"ovos")
			assert(s.inv.ovo==0 and s.gold==saldo+32)
		p.visible=R.cafe_aberto(s)
		assert(not p.visible and not s.usar().ok)
		await foto(nome+"_servido",FOCO)
		w.queue_free()
		await process_frame
	print("FOLHA_CAFE_MM49_OK")
	quit()
