extends SceneTree
const F=preload("res://scripts/sim/farm_sim.gd")
const S=preload("res://scripts/sim/previsao_safra.gd")
const M=preload("res://scripts/sim/manejo_solo.gd")
const UI=preload("res://scripts/ui/menu_jogo.gd")
var checks: int=0
var falhas: int=0
func check(ok: bool,msg: String) -> void:
	checks+=1
	if not ok:
		falhas+=1
		push_error(msg)
func _init() -> void:
	call_deferred("rodar")
func planta(id: String,idade: int,agua: bool=false,adubo: bool=false) -> Dictionary:
	return {"lavrado":true,"molhado":agua,"cultura":id,"idade":idade,"adubado":adubo,"saude_solo":50,"ultima_cultura":"","reserva_umidade":1 if agua else 0}
func celulas(s: Object) -> Array[Vector2i]:
	var r: Array[Vector2i]=[]
	for y in range(s.lay.h):
		for x in range(s.lay.w):
			var c:=Vector2i(x,y)
			if s.lay.terreno(c)=="f" and s.lay.objeto_em(c)=="" and not s.lay.bloqueada(c):
				r.append(c)
				if r.size()==3:
					return r
	return r
func nova() -> Object:
	var s=F.new()
	s.clima_forcado="sol"
	s.clima="sol"
	s.soil.clear()
	return s
func rodar() -> void:
	root.content_scale_size=Vector2i(480,270)
	root.size=Vector2i(480,270)
	var s: Object=nova()
	var cs: Array[Vector2i]=celulas(s)
	check(cs.size()==3,"três canteiros reais")
	if cs.size()!=3:
		quit(1)
		return
	s.soil[cs[0]]=planta("nabo",3)
	s.soil[cs[1]]=planta("milho",4,true,true)
	s.soil[cs[2]]=planta("mandioca",6)
	var antes: Dictionary=s.para_dict().duplicate(true)
	var p: Dictionary=S.consultar(s)
	check(p.dias.size()==8 and p.regar==1 and p.plantadas==3,"horizonte e regas")
	check(p.dias[0].manual.prontas=={"mandioca":1},"maduros aparecem hoje uma vez")
	check(p.dias[1].manual.prontas=={"nabo":1,"milho":1},"rega e adubo existentes")
	check(p.dias[1].auto.prontas=={"milho":1},"sem rega manual")
	check(p.pendentes_manual==0 and p.pendentes_auto==1,"saldo de imaturos")
	check(s.para_dict()==antes and S.consultar(s)==p,"consulta pura e determinística")
	for dia in range(1,8):
		s.dormir(false)
		var pr: Dictionary=p.dias[dia].auto.prontas
		if dia==1:
			check(int(s.soil[cs[1]].idade)==6 and pr.get("milho",0)==1,"projeção contra simulação")
		else:
			check(pr.is_empty() and int(s.soil[cs[0]].idade)==3,"não duplica colheitas nem rega sozinha")
	var v: Object=nova()
	v.day=56
	v.soil[cs[0]]=planta("milho",5,true)
	v.soil[cs[1]]=planta("nabo",3,true)
	var r: Dictionary=S.consultar(v)
	check(r.dias[1].manual.perdidas=={"milho":1} and r.dias[1].auto.perdidas=={"milho":1},"perda na estação mesmo se amadurece à noite")
	check(r.dias[1].manual.prontas=={"nabo":1},"nabo sobrevive à virada")
	v.dormir(false)
	check(v.soil[cs[0]].cultura=="" and v.soil[cs[1]].idade==4,"confere amanhecer real")
	var chuva: Object=nova()
	chuva.clima_forcado="chuva"
	chuva.soil[cs[0]]=planta("nabo",3)
	var ch: Dictionary=S.consultar(chuva)
	check(ch.dias[1].auto.prontas.is_empty() and ch.dias[2].auto.prontas=={"nabo":1},"chuva no amanhecer não retroage")
	chuva.dormir(false)
	chuva.dormir(false)
	check(chuva.soil[cs[0]].idade==4,"chuva real")
	var irr: Object=nova()
	irr.prog.melhorias["irrigacao"]=1
	irr.irrigacao={"centro":[cs[0].x,cs[0].y],"agua":1,"regadas":0}
	irr.soil[cs[0]]=planta("nabo",3)
	var ir: Dictionary=S.consultar(irr)
	check(ir.dias[2].auto.prontas=={"nabo":1} and irr.irrigacao.agua==1,"irrigação finita sem débito na consulta")
	irr.dormir(false)
	irr.dormir(false)
	check(irr.soil[cs[0]].idade==4 and irr.irrigacao.agua==0,"irrigação real")
	var q: Object=nova()
	q.estufa=[{"c":"tomate","pronto":q.day+2},{"c":"nabo","pronto":q.day}]
	q.chocando=[2,2,4]
	q.beneficio=[{"r":"farinha","qtd":2,"pronto":q.day+2},{"r":"queijo_fresco","qtd":1,"pronto":q.day}]
	var d: Dictionary=S.consultar(q)
	check(d.dias[0].vasos=={"nabo":1} and d.dias[2].vasos=={"tomate":1},"vasos atuais e futuros")
	check(d.dias[2].nascimentos==2 and d.dias[4].nascimentos==1,"incubações por data")
	check(d.dias[2].produtos=={"farinha":2} and d.dias[0].produtos=={"queijo_fresco":1},"saídas prontas e futuras")
	var ui=UI.new()
	root.add_child(ui)
	ui.abrir(q,ThemeDB.fallback_font,{})
	ui._ir("planejar")
	await process_frame
	var b: Button=ui.find_child("abrir_safra",true,false)
	check(b!=null,"previsão acessível")
	if b!=null:
		b.pressed.emit()
		var dia: Button=ui.find_child("safra_dia_2",true,false)
		check(dia!=null,"dia selecionável")
		if dia!=null:
			dia.pressed.emit()
			check(ui.safra_dia==2 and ui.aba=="safra","detalhe atualiza")
		var detalhe: Label=ui.find_child("safra_detalhe_vasos",true,false)
		check(detalhe!=null and detalhe.text.contains("Tomate"),"detalhe mostra previsão de vaso")
		var out: String=OS.get_environment("MM33_SAFRA_OUT")
		if out!="" and DisplayServer.get_name()!="headless":
			await process_frame
			await RenderingServer.frame_post_draw
			check(root.get_texture().get_image().save_png(out+"/safra.png")==OK,"captura real")
	ui.queue_free()
	await process_frame
	print("PREVISAO_SAFRA checks=",checks," falhas=",falhas)
	if falhas==0:
		print("PREVISAO_SAFRA_OK")
	quit(int(falhas>0))
