extends "legado_moinho19.gd"
## Prepara a fase madura de duas carreiras da M11. Modo econômico acelerado,
## sem editar campos do save. FarmSim executa as ações e dorme entre dias.
var trajetos:Dictionary={}
func campo(fim: Vector2i):
	assert(s.loc=="fazenda")
	if not trajetos.has(fim):
		var g:=Guia.new()
		g.marcar(s,fim)
		trajetos[fim]=g.distancias
	var mapa:Dictionary=trajetos[fim]
	for i in 70:
		var c:=s.celula()
		if c==fim:return
		assert(mapa.has(c),str([c,fim]))
		for r:Vector2i in Guia.RUMOS:
			if mapa.get(c+r,-1)==mapa[c]-1:
				var d:=Farm._centro(c+r)-s.pos
				s.mover(d.normalized(),d.length()/70.0)
				for t in 20:
					if s.celula()==c+r:break
					s.tick_mundo(0.20)
					s.mover(Vector2(r),0.07)
				assert(s.celula()==c+r and s.loc=="fazenda",str([c,r,s.pos,fim]))
				break
	assert(false,"rota")

func usar(tipo:String,dir:=Vector2.UP,util:="mao"):
	for i in Farm.Defs.TOOLS.size():
		if s.tool_name()==util:break
		s.next_tool()
	s.mover(dir,0.001)
	var r:=s.usar()
	assert(r.ok and r.tipo==tipo,str([s.day,s.celula(),tipo,r,s.contexto()]))

func pomar():
	for tronco in POMAR:
		campo(tronco+Vector2i.DOWN)
		usar("colher_fruta")
	campo(Vector2i(4,11))
	s.mover(Vector2.UP,0.001)
	assert(s.configurar_remessa({"laranja":s.inv.laranja}).ok)
	for i in s.prazo_pomar():s.dormir(false)

func rodar():
	s=Farm.new()
	assert(s.carregar(diretorio.path_join("ovo.json"))=="")
	assert(s.galinhas==2 and s.day==82 and s.inv.ovo==9 and s.avatar==avatar)
	if not s.lay.porteira_aberta:usar("porteira",Vector2.RIGHT)
	campo(Vector2i(18,10))
	while s.day<141:s.dormir(false)
	for ano in 5:
		while s.estacao(s.day) not in [1,2]:s.dormir(false)
		for safra in 35:
			if s.estacao() not in [1,2] or s.gold>=21000:break
			pomar()
		print("SAFRA ",s.day," ouro=",s.gold)
		if s.gold>=21000:break
	assert(s.gold>=21000)
	while s.dia_da_estacao(s.day)!=1 or s.estacao(s.day)!=0:s.dormir(false)
	for i in 14:assert(s.comprar("semente_nabo").ok)
	for i in 18:assert(s.comprar("racao").ok)
	s.dormir(false)
	# Oito raízes por vez. Intercalar dias de rega e de chuva, dois verões
	# não são intercambiáveis com uma injeção de moedas ou XP.
	for d in 51:
		if d<50:
			for x in range(7,15):
				var alvo:=Vector2i(x,12)
				campo(alvo+Vector2i.UP)
				if d%5==0:
					if not s.soil.get(alvo,{}).get("lavrado",false):usar("lavrar",Vector2.DOWN,"enxada")
					usar("plantar",Vector2.DOWN,"sementes")
				if d%5==4:usar("colher",Vector2.DOWN)
				elif not s.soil[alvo].molhado:usar("regar",Vector2.DOWN,"regador")
		campo(Vector2i(20,8))
		if d<48:usar("alimentar")
		campo(Vector2i(18,8))
		if s.ovos_prontos>0:usar("ovos")
		s.dormir(false)
	assert(s.nivel("agricultura")>=6 and s.inv.ovo>=92,str([s.inv,s.xp]))
	campo(Vector2i(7,8))
	s.mover(Vector2.UP,0.22)
	assert(s.loc=="casa")
	for i in 44:assert(s.cozinhar("omelete").ok)
	assert(s.nivel("culinaria")==5 and s.gold>=17400)
	print("PREPARO_OK ",s.day," ouro=",s.gold," ",s.inv," ",s.xp)
	assert(s.salvar(OS.get_environment("M12_BASE")))
	quit()
