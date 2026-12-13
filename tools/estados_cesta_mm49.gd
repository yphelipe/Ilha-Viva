extends "vistas_fazenda_mm49.gd"
## Comparação da arte ativa. Controlamos os pés e o relógio, mas a simulação
## altera a carga e o estoque. A caminhada é medida em rota_feira_mm49.
const POMAR:=Vector2(432,162)
const VILA:=Vector2(816,288)
const R=F.Frutos

func apontar(c:Vector2i):
	s.pos=F._centro(c+Vector2i.DOWN)
	s.facing="cima"
	assert(s._pe_livre(s.pos) and s.alvo()==c)

func fazer(c:Vector2i,acao:String):
	apontar(c)
	assert(s.contexto().tipo==acao and s.contexto().ok,str(s.contexto()))
	assert(s.usar().ok)

func rodar():
	root.content_scale_size=Vector2i(576,324)
	s.day=68
	s.minute=675
	s.clima="sol"
	s.tool_idx=F.Defs.TOOLS.find("mao")
	const ARVORE:=Vector2i(27,3)
	apontar(ARVORE)
	root.add_child(w)
	w.iniciar(s)
	w.clima_view.set_process(false)
	assert(s.fruta_disponivel("pomar1"))
	await foto("01_madura",POMAR)
	fazer(ARVORE,"colher_fruta")
	assert(s.inv.laranja==2 and not s.fruta_disponivel("pomar1"))
	await foto("02_colhida",POMAR)
	fazer(R.TRIAGEM,"frutos_triar")
	apontar(R.CESTA)
	await foto("03_separada",POMAR)
	assert(s.inv.laranja==0 and w.triagem.cesto.is_visible_in_tree())
	for laranja in w.triagem.lote:
		assert(laranja.is_visible_in_tree())
	fazer(R.CESTA,"frutos_levar")
	await foto("04_retirada",POMAR)
	assert(not w.triagem.cesto.visible and w.triagem.carga.is_visible_in_tree())
	apontar(R.BANCA)
	await foto("05_chegada",VILA)
	var inicial:int=s.gold
	fazer(R.BANCA,"frutos_expor")
	for n in [2,1,0]:
		if n<2:
			fazer(R.BANCA,"frutos_vender")
		await foto("06_estoque_%d"%n,VILA)
		assert(w.feira_vila.estandarte.visible==(n>0))
		assert(w.feira_vila.placa_oeste.visible==(n==0))
		assert(not w.triagem.carga.visible and R.estoque(s)==n)
		for i in 2:
			assert(w.feira_vila.laranjas[i].is_visible_in_tree()==(i<n))
	assert(s.gold>inicial and not s.usar().ok)
	print("CICLO_MM49_OK dia=",s.day," minuto=",s.minute," pago=",s.gold-inicial)
	w.queue_free()
	await process_frame
	quit()
