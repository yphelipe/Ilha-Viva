extends SceneTree
const W=preload("res://scripts/world/world_view.gd")
const F=preload("res://scripts/sim/farm_sim.gd")
const R=preload("res://scripts/sim/casa_redes.gd")
const V=preload("res://scripts/sim/frutos_vila.gd")
var erros:=0

func _init():
	call_deferred("rodar")

func exigir(ok:bool,msg:String):
	if not ok:
		erros+=1
		push_error(msg)

func desvios(brisa:Object)->Array:
	var a:=[]
	for p in brisa.partes:
		a.append(p.position.x-p.region_rect.position.x)
	return a

func conferir(brisa:Object,rede:bool):
	var p:Sprite2D=brisa.partes[0].get_parent()
	var apoio:=p.global_position
	var tex:=p.texture.get_image()
	if tex.is_compressed():
		tex.decompress()
	# Cada pixel opaco da malha e do tecido pertence a uma única peça.
	var mapa:={}
	var pecas:=[p]+p.get_children()
	for no in pecas:
		exigir(no.scale==Vector2.ONE and no.texture==p.texture,"PNG e escala")
		var area:=Rect2i(no.region_rect)
		for y in range(area.position.y,area.end.y):
			for x in range(area.position.x,area.end.x):
				var c:=Vector2i(x,y)
				exigir(not mapa.has(c),"Sobreposição na origem")
				mapa[c]=no
	for y in tex.get_height():
		for x in tex.get_width():
			if tex.get_pixel(x,y).a<=0:
				continue
			var parte:Sprite2D=mapa.get(Vector2i(x,y))
			exigir(parte!=null,"Pixel original preservado")
			if (rede and y<12) or (not rede and (y<6 or x>=18)):
				exigir(not brisa.partes.has(parte),"Amarra, suporte e haste imóveis")
	var quadros:={}
	for clima in ["sol","chuva","neve","nublado"]:
		for k in 90:
			brisa.avancar(1.0/30,clima)
			var dx:=desvios(brisa)
			quadros[str(dx)]=true
			exigir(p.global_position==apoio,"Âncora fixa")
			for i in dx.size():
				var ligado:=0 if i==0 else (1 if rede and i>2 and i<6 else (0 if rede else i-1))
				exigir(absi(dx[i])<=(1 if rede else 2) and dx[i]==roundf(dx[i]),"Amplitude nativa")
				exigir(absf(dx[i]-dx[ligado])<=1,"Continuidade da amarra")
	exigir(quadros.size()>4,"Movimento variável")
	var ref:=[]
	for taxa in [30,60,120]:
		brisa.fase=0
		for i in taxa:
			brisa.avancar(1.0/taxa,"sol")
		ref.append(desvios(brisa))
	exigir(ref[0]==ref[1] and ref[0]==ref[2],"Tempo independente de FPS")
	var sol:float=brisa.fase
	brisa.fase=0
	brisa.avancar(1.0,"chuva")
	exigir(brisa.fase>sol,"Ritmo da chuva")

func rodar():
	var w:=W.new()
	var s:=F.new()
	var st:Dictionary=s.prog.stats
	s.day=15
	s.pos=F._centro(Vector2i(88,63))
	root.add_child(w)
	w.iniciar(s)
	var redes:=w.redes_view
	var feira:=w.feira_vila
	w.atualizar(0.1)
	exigir(redes.brisa.partes.is_empty(),"Terreno sem rede")
	st[R.OBRA]=s.day
	w.atualizar(0.1)
	exigir(redes.brisa.partes.is_empty(),"Obra sem rede")
	st[R.OBRA]=s.day-1
	w.atualizar(0.1)
	exigir(redes.brisa.fase>0 and redes.brisa.partes.size()==7,"Rede aberta e integrada")
	conferir(redes.brisa,true)
	var antes:float=redes.brisa.fase
	redes.atualizar(s,false,0.3)
	exigir(redes.brisa.fase==antes,"Interior sem vento")
	st[R.MELHORIA]=s.day-1
	w.atualizar(0.1)
	exigir(redes.brisa.partes.size()==7 and redes.brisa.partes[0].is_inside_tree(),"Ampliação sem peças antigas")
	s.pos=F._centro(Vector2i(45,23))
	w.atualizar(0.1)
	exigir(not feira.estandarte.visible and feira.brisa.fase==0,"Sem exposição")
	antes=redes.brisa.fase
	st[V.FASE]=V.Etapa.DUAS
	st[V.INICIO]=s.day
	w.atualizar(0.12)
	exigir(redes.brisa.fase==antes,"Cais distante")
	exigir(feira.brisa.fase>0 and feira.estandarte.is_visible_in_tree(),"Feira aberta e integrada")
	exigir(feira.estandarte.global_position+Vector2(19,34)==Vector2(744,384),"Pé do poste")
	exigir(feira.estandarte.modulate.a<0.5 and s._pe_livre(s.pos),"Passagem por trás")
	conferir(feira.brisa,false)
	antes=feira.brisa.fase
	st.erase(V.FASE)
	w.atualizar(0.1)
	exigir(feira.placa_oeste.visible and not feira.estandarte.visible and feira.brisa.fase==antes,"Retorno da placa")
	w.queue_free()
	await process_frame
	print("BRISA_OK" if erros==0 else "BRISA_ERROS %d"%erros)
	quit(1 if erros else 0)
