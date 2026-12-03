extends SceneTree
## M17 IV-19: previsão offline determinística (hoje+3), pura, igual à simulação, com onda de frio e conselhos facultativos sem recompensa/penalidade.
const Prev=preload("res://scripts/sim/previsao.gd")
const Climate=preload("res://scripts/sim/climate.gd")
const S=preload("res://scripts/tests/scenarios.gd")
var fails: int=0

func check(ok: bool,msg: String) -> void:
	if not ok:
		fails+=1
		print("FALHA: ",msg)

func _initialize() -> void:
	var world=S.make({"profile":"campaign","seed":4242})
	var state: Dictionary=world.state
	var seed: int=int(state.seed)
	# 1. pura: nada muda no estado, na semente, no relógio
	var h0: int=JSON.stringify(state).hash()
	var f=Prev.forecast(state)
	var f2=Prev.forecast(state)
	Prev.conselhos(state)
	Prev.linha_hud(state)
	check(JSON.stringify(state).hash()==h0,"previsão e conselhos não alteram o estado")
	check(JSON.stringify(f)==JSON.stringify(f2),"previsão determinística")
	check(f.dias.size()==4 and int(f.dias[0].offset)==0 and int(f.dias[3].offset)==3,"hoje + 3 dias")
	# 2. alinhada ao clima realizado DENTRO da incerteza declarada (3 anos, inclui cold_snap); hoje = real; não é futuro perfeito
	var snaps: int=0
	var rains: int=0
	var falhas: Array=[0,0,0,0]
	var total: Array=[0,0,0,0]
	var imperfeito: bool=false
	for d in range(0,365*3,1):
		var ff=Prev.forecast(state,d)
		for e in ff.dias:
			var i: int=int(e.offset)
			var real=Prev.clima_dia(state,int(e.dia))
			if i==0 and (absf(float(e.tempC)-float(real.tempC))>1e-6 or absf(float(e.rainMm)-float(real.rainMm))>1e-6):
				check(false,"hoje difere do clima real no dia %d" % e.dia)
				break
			if absf(float(e.tempC)-float(real.tempC))>Prev.SIGMA_T[i]+1e-6:
				check(false,"D+%d fora da incerteza de temperatura no dia %d" % [i,e.dia])
				break
			if i>0 and (absf(float(e.tempC)-float(real.tempC))>0.05 or absf(float(e.rainMm)-float(real.rainMm))>0.05):
				imperfeito=true
			total[i]+=1
			var cr: String=Prev.categoria(float(real.rainMm),float(real.tempC))
			if (cr=="seco")!=(str(e.cat)=="seco"):
				falhas[i]+=1
			if float(e.cold_snap)<-0.5:
				snaps+=1
			if float(e.rainMm)>0.0:
				rains+=1
	check(imperfeito,"a previsão futura NÃO é perfeita (incerteza determinística)")
	check(int(falhas[0])==0 and int(falhas[1])==0,"hoje e amanhã nunca erram seco/chuva")
	check(float(falhas[3])/float(total[3])<0.2 and float(falhas[3])>0.0,"D+3 erra chuva/seco em fração pequena mas não nula (%d/%d)" % [falhas[3],total[3]])
	check(snaps>0,"a previsão enxerga ondas de frio (%d)" % snaps)
	check(rains>100,"a previsão enxerga chuva (%d)" % rains)
	# 2b. convergência: para o mesmo dia alvo, o erro de temperatura não cresce quando o evento se aproxima
	var conv: int=0
	for alvo in range(10,400):
		var err: Array=[]
		for off in [3,2,1,0]:
			var pr=Prev.clima_previsto(state,alvo,off)
			err.append(absf(float(pr.tempC)-float(Prev.clima_dia(state,alvo).tempC)))
		if err[0]>=err[1]-1e-9 and err[1]>=err[2]-1e-9 and err[2]>=err[3]-1e-9:
			conv+=1
	check(conv==390,"o erro encolhe monotonicamente até zero (%d/390)" % conv)
	# 2c. mesma previsão após salvar/carregar (JSON)
	var rt=JSON.parse_string(JSON.stringify(state))
	check(JSON.stringify(Prev.forecast(rt,int(state.farm.world.day)))==JSON.stringify(Prev.forecast(state,int(state.farm.world.day))),"mesma previsão após save/load")
	# 3. mesma semente => mesma previsão; outra semente => diferente em algum ponto
	var other: Dictionary=state.duplicate(true)
	other.seed=seed+1
	var diff: bool=false
	for d in range(0,60):
		if JSON.stringify(Prev.forecast(state,d))!=JSON.stringify(Prev.forecast(other,d)):
			diff=true
			break
	check(diff,"sementes diferentes dão previsões diferentes")
	# 4. linguagem de possibilidade: sem imperativo/ordem nos conselhos
	var scen: Array=[]
	if state.farm.has("campaign"):
		var st2: Dictionary=state.duplicate(true)
		# força um dia com chuva próxima, horta seca e lenha baixa
		for d in range(0,365):
			var fx=Prev.forecast(st2,d)
			if float(fx.dias[1].rainMm)>=Prev.CHUVA_MM and float(fx.dias[1].tempC)>0.5:
				st2.farm.world.day=d
				break
		var c: Dictionary=st2.farm.campaign
		var cons=Prev.conselhos(st2)
		for k in cons:
			check(str(k.tom)=="possibilidade","conselho em tom de possibilidade: "+str(k.id))
			var t: String=str(k.texto).to_lower()
			check(t.find("deve")<0 or t.find("deve haver")>=0 or t.find("deve se")>=0,"sem ordem: "+t)
			check(t.find("você precisa")<0 and t.find("obrigat")<0 and t.find("recompensa")<0 and t.find("penal")<0,"sem pressão: "+t)
		var h1: int=JSON.stringify(st2).hash()
		Prev.conselhos(st2)
		check(JSON.stringify(st2).hash()==h1,"conselhos não executam nada sozinhos")
	# 5. ocultar previsão; ocultar conselhos NÃO desliga a previsão; conselhos não se repetem; leitura pura não registra nada
	var st3: Dictionary=state.duplicate(true)
	check(Prev.visivel(st3) and Prev.linha_hud(st3)!="","visível por padrão")
	Prev.set_conselhos(st3,false)
	check(Prev.linha_hud(st3)!="" and Prev.conselho_para_hud(st3)=="","conselhos ocultos não desligam a previsão")
	Prev.set_conselhos(st3,true)
	Prev.set_visivel(st3,false)
	check(not Prev.visivel(st3) and Prev.linha_hud(st3)=="","pode ser ocultada")
	Prev.set_visivel(st3,true)
	check(Prev.linha_hud(st3)!="","pode voltar a aparecer")
	var st4: Dictionary=state.duplicate(true)
	var achou: bool=false
	for d in range(0,730):
		st4.farm.world.day=d
		st4.farm.campaign.inv.erase("madeira")
		if not Prev.conselhos(st4).is_empty():
			achou=true
			var h2: int=JSON.stringify(st4).hash()
			Prev.conselhos(st4)
			check(JSON.stringify(st4).hash()==h2,"ler conselhos não registra nada")
			var t1: String=Prev.conselho_para_hud(st4)
			st4.farm.world.day=d+1
			var t2: String=Prev.conselho_para_hud(st4)
			check(t1!="" and (t2=="" or t2!=t1),"o mesmo aviso não se repete no dia seguinte")
			break
	print("conselho exercitado: ",achou)
	print("M17_PREVISAO_OK" if fails==0 else "M17_PREVISAO_FALHAS=%d" % fails)
	quit(0 if fails==0 else 1)
