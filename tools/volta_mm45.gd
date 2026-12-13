extends "partida_mm40.gd"
## Amplia a partida inteira da MM43, sem teletransporte nem resolver a pesca por fora.
## Mesmo relógio de 20 quadros por segundo em headless e na gravação com HUD.
const Pesca = preload("res://scripts/ui/pesca_view.gd")

func botao_a(pressionado:bool, dedo:=1) -> void:
	m.touch._layout()
	var e:=InputEventScreenTouch.new()
	e.position=m.touch.rect_a.get_center()
	e.index=dedo
	e.pressed=pressionado
	m.touch._input(e)

func tocar(c:Vector2i, ajuste:=Vector2.ZERO) -> void:
	await super.tocar(c,ajuste)
	if c!=Vector2i(27,15):
		return
	var pe:Vector2=s.pos
	assert(s.alvo()==c and s.water==s.capacidade_agua())
	var energia:int=s.energy
	var estoque:Dictionary=s.inv.duplicate()
	var agua:Dictionary=s._lagoa().duplicate()
	var lancamentos:int=s.pescas
	# O segundo toque no regador cheio não abre a pesca.
	await super.tocar(c)
	assert(s.water==s.capacidade_agua() and s.energy==energia and s.pos==pe)
	assert(m.pesca==null and s.pescas==lancamentos and s.inv==estoque)
	m._selecionar_ferramenta(F.Defs.TOOLS.find("mao"))
	await quadros(8)
	assert(s.contexto().tipo=="pescar" and s.contexto().habitat=="lagoa")
	var custo:int=s.custo_pesca()
	botao_a(true)
	# Dois dedos quase simultâneos devem produzir uma só linha.
	botao_a(true,2)
	botao_a(false,2)
	botao_a(false)
	assert(m.pesca!=null and s.pescas==lancamentos+1 and s.energy==energia-custo)
	var linha:Pesca=m.pesca
	linha.set_process(false)
	var peixe:String=s.peixe_da_linha()
	for i in 620:
		if m.pesca==null:
			break
		var puxar:=false
		if linha.fase==Pesca.Fase.MORDIDA and linha.t>=0.15:
			puxar=true
		elif linha.fase==Pesca.Fase.DUELO:
			var d:=linha.duelo
			# Seguir a posição visível, antecipando a inércia da vara.
			puxar=d.peixe>d.centro_zona()+d.zona_vel*0.14
		if puxar!=m.touch.segurando_a:
			botao_a(puxar)
		await quadros(1)
		linha._process(0.05)
	assert(m.pesca==null and not m.touch.segurando_a and s.pos==pe)
	assert(s.energy==energia-custo and s.water==s.capacidade_agua() and s.pescas==lancamentos+1)
	estoque[peixe]=estoque.get(peixe,0)+1
	agua[peixe]-=1
	assert(s.inv==estoque and s._lagoa()==agua)
	print("PESCA_MM45_OK ",s.avatar," peixe=",peixe," agua=",s.water," quadro=",n)
